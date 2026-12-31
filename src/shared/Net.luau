--!strict
-- Every remote in the game: direction, payload shape, rate limit.
-- Docs: docs/03-Teknis/Jaringan.md. Change both together.
-- Each remote carries exactly one table. Field types use typeof() names; a trailing "?" means optional.

export type Place = "Lobby" | "Hospital"
export type RemoteDef = {
	place: Place | "Both",
	from: "Client" | "Server",
	fields: { [string]: string },
	rate: number?, -- refill per second, client -> server only
	burst: number?, -- bucket size
	unreliable: boolean?,
}
export type Bucket = { tokens: number, at: number }

local MAX_STRING = 64

local Net = {}

Net.remotes = {
	-- Both places, client -> server
	ClientReady = { place = "Both", from = "Client", rate = 0.2, burst = 2, fields = {} },
	Emote = { place = "Both", from = "Client", rate = 0.5, burst = 2, fields = { emoteId = "string" } },
	SetSetting = { place = "Both", from = "Client", rate = 2, burst = 10, fields = { key = "string", value = "any" } },

	-- Both places, server -> client
	ProfileChanged = { place = "Both", from = "Server", fields = { data = "table" } },
	Notice = { place = "Both", from = "Server", fields = { key = "string", tone = "string", args = "table?" } },

	-- Lobby, client -> server
	SelectLevel = { place = "Lobby", from = "Client", rate = 3, burst = 5, fields = { levelId = "string" } },
	SetIntern = { place = "Lobby", from = "Client", rate = 1, burst = 3, fields = { enabled = "boolean" } },
	SetFriendsOnly = { place = "Lobby", from = "Client", rate = 1, burst = 3, fields = { enabled = "boolean" } },
	SetReady = { place = "Lobby", from = "Client", rate = 1, burst = 3, fields = { ready = "boolean" } },
	StartParty = { place = "Lobby", from = "Client", rate = 0.5, burst = 2, fields = {} },
	CancelStart = { place = "Lobby", from = "Client", rate = 0.5, burst = 2, fields = {} },
	LeaveParty = { place = "Lobby", from = "Client", rate = 1, burst = 2, fields = {} },
	KickMember = { place = "Lobby", from = "Client", rate = 1, burst = 2, fields = { userId = "number" } },
	PlaySolo = { place = "Lobby", from = "Client", rate = 0.2, burst = 1, fields = {} },
	PartyAgain = { place = "Lobby", from = "Client", rate = 0.5, burst = 2, fields = {} },
	Equip = { place = "Lobby", from = "Client", rate = 2, burst = 5, fields = { slot = "string", itemId = "string" } },

	-- Lobby, server -> client
	PartyChanged = { place = "Lobby", from = "Server", fields = { party = "table?" } },

	-- Hospital, client -> server
	Act = { place = "Hospital", from = "Client", rate = 6, burst = 8, fields = { facing = "Vector3", targetId = "string?" } },
	Throw = { place = "Hospital", from = "Client", rate = 4, burst = 4, fields = { facing = "Vector3" } },
	HighFive = { place = "Hospital", from = "Client", rate = 1, burst = 2, fields = {} },
	Ping = { place = "Hospital", from = "Client", rate = 1, burst = 3, fields = { kind = "string", targetId = "string?" } },
	TaskStep = {
		place = "Hospital",
		from = "Client",
		rate = 10,
		burst = 15,
		fields = { sessionId = "number", kind = "string", value = "number?" },
	},
	TaskFinish = {
		place = "Hospital",
		from = "Client",
		rate = 2,
		burst = 3,
		fields = { sessionId = "number", answer = "table" },
	},
	TaskCancel = { place = "Hospital", from = "Client", rate = 3, burst = 5, fields = { sessionId = "number" } },
	ResultsVote = { place = "Hospital", from = "Client", rate = 1, burst = 3, fields = { choice = "string" } },

	-- Hospital, server -> client
	TaskOpened = {
		place = "Hospital",
		from = "Server",
		fields = {
			sessionId = "number",
			taskId = "string",
			machineId = "string",
			patientId = "string?",
			params = "table",
		},
	},
	TaskClosed = { place = "Hospital", from = "Server", fields = { sessionId = "number", reason = "string" } },
	Knocked = {
		place = "Hospital",
		from = "Server",
		fields = { cause = "string", seconds = "number", velocity = "Vector3" },
	},
	Pinged = {
		place = "Hospital",
		from = "Server",
		fields = { userId = "number", kind = "string", position = "Vector3", targetId = "string?" },
	},
	EventChanged = {
		place = "Hospital",
		from = "Server",
		fields = { eventId = "string", phase = "string", endsAt = "number?", data = "table?" },
	},
	RoundEnded = { place = "Hospital", from = "Server", fields = { result = "table" } },
	Effect = {
		place = "Hospital",
		from = "Server",
		unreliable = true,
		fields = { name = "string", position = "Vector3", value = "any" },
	},
} :: { [string]: RemoteDef }

-- True when `payload` has every field with the right type. Rejects NaN, infinity and long strings.
-- Extra fields are ignored. Range and permission checks stay in the handler.
function Net.matches(fields: { [string]: string }, payload: unknown): boolean
	if type(payload) ~= "table" then
		return false
	end
	for name, expected in fields do
		local value = (payload :: any)[name]
		local optional = expected:sub(-1) == "?"
		if value == nil then
			if not optional and expected ~= "any" then
				return false
			end
			continue
		end
		local want = if optional then expected:sub(1, -2) else expected
		if want ~= "any" and typeof(value) ~= want then
			return false
		end
		if type(value) == "string" and #value > MAX_STRING then
			return false
		end
		if type(value) == "number" and (value ~= value or math.abs(value) == math.huge) then
			return false
		end
		if typeof(value) == "Vector3" and not (value.Magnitude < math.huge) then
			return false
		end
	end
	return true
end

-- Token bucket. Returns false when the call must be dropped.
function Net.take(bucket: Bucket, rate: number, burst: number, now: number): boolean
	bucket.tokens = math.min(burst, bucket.tokens + (now - bucket.at) * rate)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

-- Server: create this place's remotes. Call once, before any handler.
function Net.start(place: Place)
	local folder = Instance.new("Folder")
	folder.Name = "Remotes"
	for name, def in Net.remotes do
		if def.place == place or def.place == "Both" then
			local remote = Instance.new(if def.unreliable then "UnreliableRemoteEvent" else "RemoteEvent")
			remote.Name = name
			remote.Parent = folder
		end
	end
	folder.Parent = game:GetService("ReplicatedStorage")
end

-- UnreliableRemoteEvent has the same methods; typed as RemoteEvent to keep call sites simple.
function Net.get(name: string): RemoteEvent
	assert(Net.remotes[name], `unknown remote {name}`)
	return game:GetService("ReplicatedStorage"):WaitForChild("Remotes"):WaitForChild(name) :: RemoteEvent
end

-- Server: listen with the shape check and the rate limit already applied.
function Net.onServer(name: string, handler: (player: Player, payload: any) -> ())
	local def = Net.remotes[name]
	assert(def and def.from == "Client" and def.rate and def.burst, `{name} is not a client remote`)
	local rate, burst = def.rate :: number, def.burst :: number
	local buckets: { [Player]: Bucket } = {}
	game:GetService("Players").PlayerRemoving:Connect(function(player)
		buckets[player] = nil
	end)
	Net.get(name).OnServerEvent:Connect(function(player: Player, payload: unknown)
		local bucket = buckets[player]
		if not bucket then
			bucket = { tokens = burst, at = os.clock() }
			buckets[player] = bucket
		end
		if Net.take(bucket, rate, burst, os.clock()) and Net.matches(def.fields, payload) then
			handler(player, payload)
		end
	end)
end

return Net

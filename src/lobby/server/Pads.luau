--!strict
-- The four party pads: who stands where, the requests of the party panel, and what everyone sees.
-- The rules are in PartyRules. Docs: docs/01-Desain/Lobby.md §3.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Departure = require(script.Parent.Departure)
local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Net = require(ReplicatedStorage.Shared.Net)
local PartyRules = require(script.Parent.PartyRules)
local PlayerData = require(ServerScriptService.SharedServer.PlayerData)
local TeleportContract = require(ReplicatedStorage.Shared.TeleportContract)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Types = require(ReplicatedStorage.Shared.Types)

type Pad = {
	model: Model,
	center: Vector3,
	radius: number,
	party: PartyRules.Party,
	loaded: { [number]: boolean }, -- userId -> saved data is here
}

local STEP_SECONDS = 0.1
local EDGE = 0.5 -- extra room before a member counts as gone, so standing on the rim does not flicker
local OUTSIDE = 2 -- distance from the rim after being moved off
local FRIEND_RETRY_SECONDS = 10
local HEIGHT = 12 -- jumping on the pad does not leave the party

local Pads = {}

local pads: { Pad } = {}
local padOf: { [Player]: Pad } = {}
local waiting: { [Player]: { pad: Pad, since: number } } = {}
local friends: { [Player]: { [number]: boolean | "asking" } } = {} -- answers from Roblox, per leader

local function clock(): number
	return workspace:GetServerTimeNow() -- the same clock clients use for the countdown
end

local function starsOf(userId: number): LevelCatalog.StarsByLevel
	local player = Players:GetPlayerByUserId(userId)
	return if player then PlayerData.getProgress(player) else {}
end

local function notice(player: Player, key: string, tone: string, args: { [string]: any }?)
	Net.get("Notice"):FireClient(player, { key = key, tone = tone, args = args })
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	return character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function isOn(pad: Pad, position: Vector3, extra: number): boolean
	local offset = position - pad.center
	return math.abs(offset.Y) < HEIGHT and Vector2.new(offset.X, offset.Z).Magnitude <= pad.radius + extra
end

-- Everyone sees the attributes (sign, crown). Members also get the whole party.
local function publish(pad: Pad)
	local party = pad.party
	local leader = PartyRules.leader(party)
	pad.model:SetAttribute("State", party.state)
	pad.model:SetAttribute("LevelId", if leader then party.levelId else nil)
	pad.model:SetAttribute("LeaderId", leader)
	pad.model:SetAttribute("Count", #party.members)
	pad.model:SetAttribute("EndsAt", party.endsAt)
	if not leader then
		return
	end

	local members = {}
	for index, member in party.members do
		local player = Players:GetPlayerByUserId(member.userId)
		members[index] = {
			userId = member.userId,
			name = if player then player.DisplayName else "",
			ready = member.ready,
			loaded = pad.loaded[member.userId] == true,
		}
	end
	local view = {
		state = party.state,
		levelId = party.levelId,
		endsAt = party.endsAt,
		friendsOnly = party.friendsOnly,
		intern = PartyRules.hasIntern(party),
		members = members, -- the first one is the leader
		leaderStars = starsOf(leader),
	}
	for player, other in padOf do
		if other == pad then
			Net.get("PartyChanged"):FireClient(player, { party = view })
		end
	end
end

local function moveOff(player: Player, pad: Pad)
	local root = rootOf(player)
	local character = player.Character
	if root and character then
		local offset = (root.Position - pad.center) * Vector3.new(1, 0, 1)
		local direction = if offset.Magnitude > 0.1 then offset.Unit else Vector3.zAxis
		local target = pad.center + direction * (pad.radius + OUTSIDE)
		character:PivotTo(character:GetPivot() + (target - root.Position) * Vector3.new(1, 0, 1))
	end
end

-- Call after the player is gone from the party itself.
local function forget(player: Player, pad: Pad)
	padOf[player] = nil
	pad.loaded[player.UserId] = nil
	if player.Parent then
		Net.get("PartyChanged"):FireClient(player, {})
	end
	publish(pad)
end

local function leave(player: Player, pad: Pad)
	PartyRules.leave(pad.party, player.UserId, clock(), starsOf)
	forget(player, pad)
end

-- nil while Roblox has not answered yet.
local function isFriend(player: Player, leaderId: number): boolean?
	local known = friends[player]
	if not known then
		known = {}
		friends[player] = known
	end
	local answer = known[leaderId]
	if answer == nil then
		known[leaderId] = "asking"
		task.spawn(function()
			local ok, result = pcall(player.IsFriendsWithAsync, player, leaderId)
			known[leaderId] = ok and result
			if not ok then
				task.wait(FRIEND_RETRY_SECONDS)
				known[leaderId] = nil
			end
		end)
	end
	return if type(answer) == "boolean" then answer else nil
end

local function tryJoin(player: Player, pad: Pad)
	local party = pad.party
	local leader = PartyRules.leader(party)
	local friend: boolean? = true
	if party.friendsOnly and leader then
		friend = isFriend(player, leader)
		if friend == nil then
			return -- still standing there on the next step
		end
	end
	waiting[player] = nil
	local refusal = PartyRules.refusal(party, player.UserId, clock(), friend == true)
	if refusal then
		notice(player, refusal, "Info")
		moveOff(player, pad)
		return
	end
	pad.loaded[player.UserId] = PlayerData.read(player) ~= nil
	PartyRules.join(party, player.UserId, clock(), starsOf)
	padOf[player] = pad
	publish(pad)
end

local function watchPlayer(player: Player)
	if Departure.isAway(player) and not padOf[player] then
		return -- playing solo, already leaving
	end
	local root = rootOf(player)
	local current = padOf[player]
	if current then
		local locked = current.party.state == "Teleporting"
		if not locked and not (root and isOn(current, root.Position, EDGE)) then
			leave(player, current)
		end
		return
	end
	local under: Pad? = nil
	for _, pad in pads do
		if root and isOn(pad, root.Position, 0) then
			under = pad
		end
	end
	local wait = waiting[player]
	if not under then
		waiting[player] = nil
	elseif not wait or wait.pad ~= under then
		waiting[player] = { pad = under, since = clock() }
	elseif clock() - wait.since >= Tuning.Party.joinSeconds then
		tryJoin(player, under)
	end
end

local function send(pad: Pad)
	publish(pad)
	local party = pad.party
	local players: { Player } = {}
	local ids: { number } = {}
	for _, member in party.members do
		local player = Players:GetPlayerByUserId(member.userId)
		if player then
			table.insert(players, player)
			table.insert(ids, member.userId)
		end
	end
	local data = TeleportContract.build(party.levelId :: Types.LevelId, ids[1], ids, PartyRules.hasIntern(party))
	task.spawn(function()
		local ok, problem = pcall(Departure.send, players, data)
		if not ok then
			warn(`[Pads] {problem}`)
			problem = "party.start_failed"
		end
		if problem then
			PartyRules.failed(party, clock(), starsOf)
			publish(pad)
			for _, player in players do
				if padOf[player] == pad then
					notice(player, problem, "Info")
				end
			end
		end
	end)
end

local function stepPad(pad: Pad)
	local party = pad.party
	local changed = false
	for _, member in party.members do
		local player = Players:GetPlayerByUserId(member.userId)
		local loaded = player ~= nil and PlayerData.read(player) ~= nil
		if pad.loaded[member.userId] ~= loaded then
			pad.loaded[member.userId] = loaded
			changed = true
		end
	end
	if changed then
		if party.state == "Choosing" then
			PartyRules.fixLevel(party, starsOf)
		end
		publish(pad)
	end

	local event = PartyRules.step(party, clock())
	if event == "Depart" then
		send(pad)
	elseif event then
		local leader = Players:GetPlayerByUserId(PartyRules.leader(party) :: number)
		if leader and event == "Warn" then
			notice(leader, "party.idle.warn", "Info")
		elseif leader then
			leave(leader, pad)
			moveOff(leader, pad)
			notice(leader, "party.idle.moved", "Info")
		end
	end
end

-- A request from the party panel. `rule` returns false when it is not allowed.
local function onRequest(name: string, rule: (party: PartyRules.Party, userId: number, payload: any) -> boolean)
	Net.onServer(name, function(player, payload)
		local pad = padOf[player]
		if pad and rule(pad.party, player.UserId, payload) then
			publish(pad)
		end
	end)
end

function Pads.isOnPad(player: Player): boolean
	return padOf[player] ~= nil
end

-- Puts these players together on an empty pad; the first one leads. False when every pad is taken.
function Pads.gather(players: { Player }): boolean
	for _, pad in pads do
		if pad.party.state == "Empty" then
			for index, player in players do
				local character = player.Character
				if character and rootOf(player) then
					local seat = (pad.model :: any)[`Seat{index}`] :: BasePart
					character:PivotTo(CFrame.new(seat.Position + Vector3.new(0, 3, 0)))
					tryJoin(player, pad)
				end
			end
			return true
		end
	end
	return false
end

-- Once per server, after Net.start and PlayerData.start.
function Pads.start()
	local folder = workspace.Lobby.Pads
	for index = 1, #folder:GetChildren() do
		local model = folder[`Pad{index}`] :: Model
		local rim = (model :: any).Rim :: BasePart
		pads[index] = {
			model = model,
			center = rim.Position,
			radius = rim.Size.Z / 2, -- a cylinder lies along X
			party = PartyRules.new(),
			loaded = {},
		}
		publish(pads[index])
	end

	onRequest("SelectLevel", function(party, userId, payload)
		return PartyRules.select(party, userId, payload.levelId, clock(), starsOf)
	end)
	onRequest("SetFriendsOnly", function(party, userId, payload)
		return PartyRules.setFriendsOnly(party, userId, payload.enabled, clock())
	end)
	onRequest("SetIntern", function(party, userId, payload)
		return PartyRules.setIntern(party, userId, payload.enabled, clock())
	end)
	onRequest("SetReady", function(party, userId, payload)
		return PartyRules.setReady(party, userId, payload.ready, clock())
	end)
	onRequest("CancelStart", function(party, userId)
		return PartyRules.cancel(party, userId, clock())
	end)
	Net.onServer("StartParty", function(player)
		local pad = padOf[player]
		if not pad or PartyRules.leader(pad.party) ~= player.UserId then
			return
		end
		for _, member in pad.party.members do
			if not pad.loaded[member.userId] then
				notice(player, "party.wait_data", "Info")
				return
			end
		end
		if PartyRules.start(pad.party, player.UserId, clock()) then
			publish(pad)
		end
	end)
	Net.onServer("LeaveParty", function(player)
		local pad = padOf[player]
		if Departure.isAway(player) then
			Departure.giveUp(player) -- "Back to pad" on the waiting screen
		elseif pad and pad.party.state ~= "Teleporting" then
			leave(player, pad)
			moveOff(player, pad)
		end
	end)
	Net.onServer("KickMember", function(player, payload)
		local pad = padOf[player]
		local target = Players:GetPlayerByUserId(payload.userId)
		if pad and target and PartyRules.remove(pad.party, player.UserId, target.UserId, clock(), starsOf) then
			forget(target, pad)
			moveOff(target, pad)
			notice(target, "party.removed", "Info")
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		local pad = padOf[player]
		if pad then
			leave(player, pad)
		end
		waiting[player] = nil
		friends[player] = nil
	end)
	task.spawn(function()
		while true do
			for _, player in Players:GetPlayers() do
				watchPlayer(player)
			end
			for _, pad in pads do
				stepPad(pad)
			end
			task.wait(STEP_SECONDS)
		end
	end)
end

return Pads

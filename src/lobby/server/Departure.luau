--!strict
-- Sends players to their own Hospital server, tries again when that fails, and says so.
-- Docs: docs/01-Desain/Lobby.md §5 and docs/03-Teknis/Jaringan.md §8.
-- Clients see two attributes on the Player: Departing (level id) and DepartingAt (server time).

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TeleportService = game:GetService("TeleportService")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerData = require(ServerScriptService.SharedServer.PlayerData)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Types = require(ReplicatedStorage.Shared.Types)

local STEP_SECONDS = 0.1
local COLLECT_SECONDS = 1 -- one bad ride fails for everyone at nearly the same time

local Departure = {}

-- Players on their way, and how their last try failed. Pads keeps a whole party locked until its
-- ride ends, so nobody is ever on two rides.
local away: { [Player]: { result: Enum.TeleportResult? } } = {}

-- Tests replace this one.
function Departure.teleport(placeId: number, players: { Player }, options: TeleportOptions)
	TeleportService:TeleportAsync(placeId, players, options)
end

-- Seconds before try number `try` + 1, or nil to stop. Someone left behind by a party that already
-- arrived gets one more try only, because the round does not wait for them.
function Departure.retryDelay(result: Enum.TeleportResult, try: number, othersLeft: boolean): number?
	local delays = Tuning.Travel.retrySeconds
	if try > (if othersLeft then 1 else #delays) then
		return nil
	elseif result == Enum.TeleportResult.Flooded then
		return Tuning.Travel.floodedSeconds
	elseif result == Enum.TeleportResult.Failure then
		return delays[try]
	end
	return nil
end

function Departure.isAway(player: Player): boolean
	return away[player] ~= nil
end

local function release(player: Player)
	away[player] = nil
	player:SetAttribute("Departing", nil)
	player:SetAttribute("DepartingAt", nil)
	PlayerData.cancelTeleport(player)
end

-- The player does not want to wait any longer.
function Departure.giveUp(player: Player)
	local since = player:GetAttribute("DepartingAt") :: number?
	if since and workspace:GetServerTimeNow() - since >= Tuning.Travel.backSeconds then
		release(player)
	end
end

-- Those who are still here and still want to go.
local function stillHere(players: { Player }): { Player }
	local here = {}
	for _, player in players do
		if player.Parent and away[player] then
			table.insert(here, player)
		end
	end
	return here
end

local function saveAll(players: { Player }): boolean
	local open, allSaved = #players, true
	for _, player in players do
		task.spawn(function()
			-- Data that never loaded has nothing to save: that player chose to play L01 anyway.
			local ok, saved = pcall(function()
				return PlayerData.read(player) == nil or PlayerData.beginTeleport(player)
			end)
			-- Someone who left while saving does not stop the others.
			allSaved = allSaved and ((ok and saved) or player.Parent == nil)
			open -= 1
		end)
	end
	while open > 0 do
		task.wait()
	end
	return allSaved
end

-- Waits until everyone left. Returns the players whose ride failed and why, or nothing when
-- there is nobody left to wait for.
local function watch(players: { Player }, deadline: number): ({ Player }, Enum.TeleportResult?)
	while #stillHere(players) > 0 and os.clock() < deadline do
		for _, player in stillHere(players) do
			if away[player].result then
				task.wait(COLLECT_SECONDS)
				local failed = {}
				local result = Enum.TeleportResult.Failure
				for _, other in stillHere(players) do
					if away[other].result then
						result = away[other].result :: Enum.TeleportResult
						table.insert(failed, other)
					end
				end
				return failed, result
			end
		end
		task.wait(STEP_SECONDS)
	end
	return {}, nil
end

local function ride(placeId: number, players: { Player }, options: TeleportOptions)
	local deadline = os.clock() + Tuning.Travel.giveUpSeconds
	local going = players
	local try = 0
	while #stillHere(players) > 0 do
		try += 1
		for _, player in going do
			away[player].result = nil
		end
		local ok, problem = true, nil
		if #going > 0 then
			ok, problem = pcall(Departure.teleport, placeId, going, options)
		end
		local failed: { Player }, result: Enum.TeleportResult? = going, Enum.TeleportResult.Failure
		if ok then
			failed, result = watch(players, deadline)
		else
			warn(`[Departure] {problem}`)
		end
		if not result then
			return
		end
		local othersLeft = #failed < #players and #stillHere(players) < #players
		local delay = Departure.retryDelay(result, try, othersLeft)
		if not delay or os.clock() + delay > deadline then
			warn(`[Departure] stopped after {try} tries: {result}`)
			return
		end
		for _, player in failed do
			Net.get("Notice"):FireClient(player, { key = if othersLeft then "travel.catching_up" else "travel.retry", tone = "Info" })
		end
		task.wait(delay)
		going = stillHere(failed)
	end
end

-- Yields until everyone is gone (returns nil) or somebody is still here (returns a text key for them).
-- The leader is the first player. Data that is not loaded counts as no stars, so only L01 works.
function Departure.send(players: { Player }, data: Types.TeleportData): string?
	local places = Assets.places[game.GameId]
	if not places then
		return "party.not_open"
	end
	local leader = players[1]
	if not leader or leader.UserId ~= data.leaderUserId or not PlayerData.canPlay(leader, data.levelId) then
		return "party.start_failed"
	end

	for _, player in players do
		away[player] = {}
		player:SetAttribute("DepartingAt", workspace:GetServerTimeNow())
		player:SetAttribute("Departing", data.levelId)
	end
	if saveAll(players) and leader.Parent then
		local options = Instance.new("TeleportOptions")
		options.ReservedServerId = HttpService:GenerateGUID(false) -- every try goes to the same server
		options:SetTeleportData(data)
		ride(places.Hospital, stillHere(players), options)
	end

	local left, stayed = 0, 0
	for _, player in players do
		if player.Parent then
			stayed += 1
			if away[player] then
				release(player)
			end
		else
			left += 1
			away[player] = nil
		end
	end
	if stayed == 0 then
		return nil
	end
	return if left > 0 then "travel.left_behind" else "party.start_failed"
end

function Departure.onFailed(player: Player, result: Enum.TeleportResult)
	local trip = away[player]
	if trip and result ~= Enum.TeleportResult.IsTeleporting then
		trip.result = result
	end
end

function Departure.start()
	TeleportService.TeleportInitFailed:Connect(Departure.onFailed)
end

return Departure

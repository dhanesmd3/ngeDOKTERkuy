--!strict
-- The only door to saved player data, in the Lobby and the Hospital.
-- Docs: docs/03-Teknis/Data-Pemain.md. Studio keeps data in memory unless the Workspace
-- attribute DevRealData is true.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Net = require(ReplicatedStorage.Shared.Net)
local ProfileRules = require(script.Parent.ProfileRules)
local ProfileStore = require(script.Parent.Vendor.ProfileStore)
local Types = require(ReplicatedStorage.Shared.Types)

type Session = {
	profile: ProfileStore.Profile<ProfileRules.Saved>?, -- nil until loaded, and after the lock is lost
	teleporting: boolean, -- data is frozen, and losing the lock is expected
	committing: boolean,
	loading: boolean,
}

local STORE_NAME = "PlayerData"
local LOAD_RETRY_SECONDS = 5
local COMMIT_SECONDS = 30
local SAVE_RETRY_SECONDS = 10

-- Kick screens belong to Roblox and cannot use our text keys.
local KICK_NEWER = "The game was just updated. Please join again!"
local KICK_ELSEWHERE = "Your progress was opened on another server. Please join again!"

local PlayerData = {}

local store: any
local sessions: { [Player]: Session } = {}

local function activeProfile(session: Session?): ProfileStore.Profile<ProfileRules.Saved>?
	local profile = session and session.profile
	return if profile and profile:IsActive() then profile else nil
end

local function notify(player: Player, data: ProfileRules.Saved)
	if player.Parent then
		Net.get("ProfileChanged"):FireClient(player, { data = ProfileRules.publicView(data) })
	end
end

-- Runs `fn` without letting it yield: half a change must never be saved.
local function change(fn: (data: any) -> (), data: any)
	local thread = coroutine.create(fn)
	local ok, message = coroutine.resume(thread, data)
	assert(ok, message)
	assert(coroutine.status(thread) == "dead", "a data change must not yield")
end

-- Keeps trying until the data is here or the player left.
local function tryLoad(player: Player, session: Session)
	local function left(): boolean
		return sessions[player] ~= session
	end
	while not left() and not ProfileStore.IsClosing do
		local ok, result = pcall(function()
			return store:StartSessionAsync(`Player_{player.UserId}`, { Cancel = left })
		end)
		local profile = if ok then result else nil
		if not profile then
			if not ok then
				warn(`[PlayerData] {player.Name}: {result}`)
			end
			task.wait(LOAD_RETRY_SECONDS)
			continue
		end
		if left() then
			profile:EndSession()
			return
		end
		if not ProfileRules.migrate(profile.Data) then
			profile:EndSession() -- writes the untouched data back and frees the lock
			player:Kick(KICK_NEWER)
			return
		end
		profile:Reconcile()
		profile:AddUserId(player.UserId)
		profile.OnSessionEnd:Connect(function()
			session.profile = nil
			if not left() and not session.teleporting then
				player:Kick(KICK_ELSEWHERE)
			end
		end)
		session.profile = profile
		notify(player, profile.Data)
		return
	end
end

local function load(player: Player, session: Session)
	if not session.loading then
		session.loading = true
		tryLoad(player, session)
		session.loading = false
	end
end

local function add(player: Player)
	if sessions[player] then
		return
	end
	local session: Session = { teleporting = false, committing = false, loading = false }
	sessions[player] = session
	load(player, session)
end

local function remove(player: Player)
	local profile = activeProfile(sessions[player])
	sessions[player] = nil
	if profile then
		profile:EndSession()
	end
end

-- Once per server, after Net.start.
function PlayerData.start()
	assert(not store, "PlayerData.start was already called")
	store = ProfileStore.New(STORE_NAME, ProfileRules.template)
	if RunService:IsStudio() and workspace:GetAttribute("DevRealData") ~= true then
		store = store.Mock
	end
	Players.PlayerAdded:Connect(add)
	Players.PlayerRemoving:Connect(remove)
	for _, player in Players:GetPlayers() do
		task.spawn(add, player)
	end
end

-- True once the data is loaded. False after `timeout` seconds or when the player left.
function PlayerData.waitFor(player: Player, timeout: number): boolean
	local deadline = os.clock() + timeout
	while not activeProfile(sessions[player]) do
		if os.clock() >= deadline or not player.Parent then
			return false
		end
		task.wait(0.1)
	end
	return true
end

-- Read-only. nil while the data is not loaded.
function PlayerData.read(player: Player): Types.PlayerProfile?
	local profile = activeProfile(sessions[player])
	return profile and profile.Data
end

-- Level id -> stars. Empty while the data is not loaded, so only L01 can be played.
function PlayerData.getProgress(player: Player): { [string]: number }
	local data = PlayerData.read(player)
	return if data then ProfileRules.stars(data) else {}
end

function PlayerData.canPlay(player: Player, levelId: string): boolean
	return LevelCatalog.canPlay(PlayerData.getProgress(player), levelId)
end

-- Changes the data in memory; the next save writes it. False when nothing was changed:
-- not loaded, or the player is being teleported.
function PlayerData.update(player: Player, fn: (data: Types.PlayerProfile) -> ()): boolean
	local session = sessions[player]
	local profile = activeProfile(session)
	if not session or not profile or session.teleporting then
		return false
	end
	change(fn, profile.Data)
	notify(player, profile.Data)
	return true
end

-- Changes the data and waits until the DataStore has it. For purchases.
-- False means "not confirmed": the change stays in memory and may still be saved,
-- so `fn` must be safe to run again for the same purchase.
function PlayerData.commit(player: Player, fn: (data: Types.PlayerProfile) -> ()): boolean
	local deadline = os.clock() + COMMIT_SECONDS
	PlayerData.waitFor(player, COMMIT_SECONDS)
	local session = sessions[player]
	while session and session.committing do
		task.wait()
	end
	local profile = activeProfile(session)
	if not session or not profile then
		return false
	end

	session.committing = true
	local data = profile.Data
	local ok, message = pcall(change, fn, data)
	if not ok then
		session.committing = false
		error(message, 0)
	end
	ProfileRules.trimPurchases(data.purchaseHistory, os.time())
	data.saveMark += 1
	local mark = data.saveMark
	notify(player, data)

	local nextSave = 0
	while profile.LastSavedData.saveMark < mark and os.clock() < deadline do
		-- Not active: the player left, and the final save of that session carries the change.
		if os.clock() >= nextSave and profile:IsActive() then
			nextSave = os.clock() + SAVE_RETRY_SECONDS
			profile:Save()
		end
		task.wait()
	end
	session.committing = false
	return profile.LastSavedData.saveMark >= mark
end

-- After a round, for players who earned the reward. nil when the data is not loaded:
-- the player must be told that nothing was saved.
function PlayerData.recordResult(player: Player, result: Types.RoundResult): ProfileRules.Reward?
	local reward: ProfileRules.Reward? = nil
	local today = os.date("!%Y-%m-%d") :: string
	local changed = PlayerData.update(player, function(data)
		reward = ProfileRules.applyResult(data, result, today)
	end)
	local profile = activeProfile(sessions[player])
	if changed and profile then
		profile:Save()
	end
	return reward
end

-- Before a teleport: freezes the data and saves it. False = not saved, nothing is frozen, do not teleport.
-- The lock itself is freed when the player leaves, because a teleport can still fail.
function PlayerData.beginTeleport(player: Player): boolean
	local session = sessions[player]
	if not session then
		return false
	end
	session.teleporting = true
	local saved = PlayerData.commit(player, function() end)
	if not saved then
		PlayerData.cancelTeleport(player)
	end
	return saved
end

-- The teleport failed: everything works again.
function PlayerData.cancelTeleport(player: Player)
	local session = sessions[player]
	if session and session.teleporting then
		session.teleporting = false
		if not activeProfile(session) then
			task.spawn(load, player, session) -- the other server took the lock already
		end
	end
end

return PlayerData

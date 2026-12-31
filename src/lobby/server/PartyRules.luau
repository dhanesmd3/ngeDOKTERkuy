--!strict
-- What may happen on one party pad. Pure logic: time, stars and friendship are passed in.
-- Docs: docs/01-Desain/Lobby.md §3. Functions that return a boolean changed nothing when it is false.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local TeleportContract = require(ReplicatedStorage.Shared.TeleportContract)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

export type State = "Empty" | "Choosing" | "Countdown" | "Teleporting"
export type Member = { userId: number, ready: boolean }
export type Party = {
	state: State,
	members: { Member }, -- in the order they joined; the first one is the leader
	levelId: string,
	picked: boolean, -- the leader chose this level, so nothing else may change it
	friendsOnly: boolean,
	internWanted: boolean,
	endsAt: number?, -- set during Countdown
	activeAt: number, -- last time the leader did something
	warned: boolean,
	removed: { [number]: number }, -- userId -> may come back at
}
export type StarsOf = (userId: number) -> LevelCatalog.StarsByLevel

local PartyRules = {}

function PartyRules.new(): Party
	return {
		state = "Empty",
		members = {},
		levelId = LevelCatalog.firstLevelId,
		picked = false,
		friendsOnly = false,
		internWanted = true,
		endsAt = nil,
		activeAt = 0,
		warned = false,
		removed = {},
	}
end

-- The furthest level this player can start.
function PartyRules.bestLevel(stars: LevelCatalog.StarsByLevel): string
	for order = #LevelCatalog.levels, 1, -1 do
		local levelId = LevelCatalog.levels[order].id
		if LevelCatalog.canPlay(stars, levelId) then
			return levelId
		end
	end
	return LevelCatalog.firstLevelId
end

function PartyRules.leader(party: Party): number?
	return if party.members[1] then party.members[1].userId else nil
end

function PartyRules.indexOf(party: Party, userId: number): number?
	for index, member in party.members do
		if member.userId == userId then
			return index
		end
	end
	return nil
end

-- The Intern only comes along with a single player.
function PartyRules.hasIntern(party: Party): boolean
	return party.internWanted and #party.members == 1
end

local function backToChoosing(party: Party, now: number)
	party.state = "Choosing"
	party.endsAt = nil
	party.activeAt = now
	party.warned = false
	for _, member in party.members do
		member.ready = false
	end
end

-- Gives the leader a level they can start. Also call it when their saved data arrives.
function PartyRules.fixLevel(party: Party, starsOf: StarsOf)
	local leader = PartyRules.leader(party)
	if leader and not (party.picked and LevelCatalog.canPlay(starsOf(leader), party.levelId)) then
		party.levelId = PartyRules.bestLevel(starsOf(leader))
		party.picked = false
	end
end

local function hurry(party: Party, now: number)
	for _, member in party.members do
		if not member.ready then
			return
		end
	end
	if party.endsAt then
		party.endsAt = math.min(party.endsAt, now + Tuning.Party.readySeconds)
	end
end

-- Why this player cannot join right now, as a text key. nil = welcome.
function PartyRules.refusal(party: Party, userId: number, now: number, isFriend: boolean): string?
	if party.state == "Teleporting" or (party.endsAt and party.endsAt - now <= Tuning.Party.readySeconds) then
		return "party.refused.leaving"
	elseif (party.removed[userId] or 0) > now then
		return "party.refused.removed"
	elseif #party.members >= TeleportContract.maxParty then
		return "party.refused.full"
	elseif party.friendsOnly and not isFriend then
		return "party.refused.friends"
	end
	return nil
end

-- Check PartyRules.refusal first.
function PartyRules.join(party: Party, userId: number, now: number, starsOf: StarsOf)
	table.insert(party.members, { userId = userId, ready = false })
	if #party.members == 1 then
		backToChoosing(party, now)
		PartyRules.fixLevel(party, starsOf)
	end
end

function PartyRules.leave(party: Party, userId: number, now: number, starsOf: StarsOf)
	local index = PartyRules.indexOf(party, userId)
	if not index then
		return
	end
	table.remove(party.members, index)
	if #party.members == 0 then
		local removed = party.removed
		for key, value in PartyRules.new() :: any do
			(party :: any)[key] = value
		end
		party.endsAt = nil
		party.removed = removed
	elseif party.state == "Teleporting" then
		return -- the ride is already on its way; PartyRules.failed cleans up if it does not work
	elseif index == 1 then
		backToChoosing(party, now)
		-- The new leader keeps this level only if they can start it themselves.
		party.picked = true
		PartyRules.fixLevel(party, starsOf)
	else
		hurry(party, now)
	end
end

local function leads(party: Party, userId: number, now: number, state: State): boolean
	if PartyRules.leader(party) ~= userId or party.state ~= state then
		return false
	end
	party.activeAt = now
	party.warned = false
	return true
end

function PartyRules.select(party: Party, userId: number, levelId: string, now: number, starsOf: StarsOf): boolean
	if not leads(party, userId, now, "Choosing") or not LevelCatalog.canPlay(starsOf(userId), levelId) then
		return false
	end
	party.levelId = levelId
	party.picked = true
	return true
end

function PartyRules.setFriendsOnly(party: Party, userId: number, enabled: boolean, now: number): boolean
	if not leads(party, userId, now, "Choosing") then
		return false
	end
	party.friendsOnly = enabled
	return true
end

function PartyRules.setIntern(party: Party, userId: number, enabled: boolean, now: number): boolean
	if #party.members ~= 1 or not leads(party, userId, now, "Choosing") then
		return false
	end
	party.internWanted = enabled
	return true
end

function PartyRules.start(party: Party, userId: number, now: number): boolean
	if not leads(party, userId, now, "Choosing") then
		return false
	end
	party.state = "Countdown"
	party.endsAt = now + Tuning.Party.countdownSeconds
	hurry(party, now)
	return true
end

function PartyRules.cancel(party: Party, userId: number, now: number): boolean
	if not leads(party, userId, now, "Countdown") then
		return false
	end
	backToChoosing(party, now)
	return true
end

function PartyRules.setReady(party: Party, userId: number, ready: boolean, now: number): boolean
	local index = PartyRules.indexOf(party, userId)
	if not index or party.state == "Teleporting" then
		return false
	end
	if index == 1 then
		party.activeAt = now
		party.warned = false
	end
	party.members[index].ready = ready
	hurry(party, now)
	return true
end

function PartyRules.remove(party: Party, userId: number, targetId: number, now: number, starsOf: StarsOf): boolean
	if targetId == userId or not PartyRules.indexOf(party, targetId) then
		return false
	end
	if not (leads(party, userId, now, "Choosing") or leads(party, userId, now, "Countdown")) then
		return false
	end
	party.removed[targetId] = now + Tuning.Party.removedSeconds
	PartyRules.leave(party, targetId, now, starsOf)
	return true
end

-- Call often. "Warn": tell the leader to do something. "Idle": move the leader off the pad.
-- "Depart": the countdown is over and the party is locked.
function PartyRules.step(party: Party, now: number): ("Warn" | "Idle" | "Depart")?
	if party.state == "Countdown" and now >= party.endsAt :: number then
		party.state = "Teleporting"
		party.endsAt = nil
		return "Depart"
	elseif party.state == "Choosing" then
		local idle = now - party.activeAt
		if idle >= Tuning.Party.idleSeconds then
			return "Idle"
		elseif idle >= Tuning.Party.idleWarnSeconds and not party.warned then
			party.warned = true
			return "Warn"
		end
	end
	return nil
end

-- The teleport did not work: the same people can try again.
function PartyRules.failed(party: Party, now: number, starsOf: StarsOf)
	if party.state == "Teleporting" then
		backToChoosing(party, now)
		PartyRules.fixLevel(party, starsOf)
	end
end

return PartyRules

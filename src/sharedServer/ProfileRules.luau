--!strict
-- What a saved profile looks like and how it may change. Pure logic: no Roblox services.
-- Docs: docs/03-Teknis/Data-Pemain.md. Reward numbers: docs/05-Bisnis/Monetisasi.md §3.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Types = require(ReplicatedStorage.Shared.Types)

-- `saveMark` goes up with every PlayerData.commit, so a finished save can be recognized.
export type Saved = Types.PlayerProfile & { saveMark: number }
export type Migration = (data: any) -> ()
export type Reward = { round: number, newStars: number, daily: number }

-- migrations[1] turns version 1 into 2, and so on. Never change one after it shipped.
-- A new field with a default needs no migration, only a line in `template`.
local MIGRATIONS: { Migration } = {}

local ROUND_BASE = 30
local ROUND_PER_STAR = 25
local CHAPTER_MULTIPLIER = { 1, 1.2, 1.4 }
local NEW_STAR = 75
local DAILY_BONUS = 100

local PURCHASE_KEEP_SECONDS = 60 * 24 * 60 * 60
local PURCHASE_KEEP_COUNT = 200

local ProfileRules = {}

ProfileRules.template = {
	version = #MIGRATIONS + 1,
	saveMark = 0,
	coins = 0,
	levels = {},
	owned = {},
	equipped = {},
	skills = {},
	activeSkills = {},
	lessonTickets = 0,
	teamTokens = 0,
	vipClaims = {},
	lastDailyBonus = "",
	purchaseHistory = {},
	settings = {},
	seen = {},
} :: Saved

-- Brings `data` up to the newest version in place. False when it was written by a newer server:
-- then it must not be used or changed.
function ProfileRules.migrate(data: any, migrations: { Migration }?): boolean
	local steps = migrations or MIGRATIONS
	local newest = #steps + 1
	if data.version > newest then
		return false
	end
	for version = data.version, newest - 1 do
		steps[version](data)
		data.version = version + 1
	end
	return true
end

-- Writes one finished round into `data`. Call it only for players who earned the reward.
-- Stars and best scores never go down. `today` is the UTC date, "2027-03-14".
function ProfileRules.applyResult(data: Types.PlayerProfile, result: Types.RoundResult, today: string): Reward
	local entry = LevelCatalog.get(result.levelId)
	assert(entry, `unknown level {result.levelId}`)
	assert(result.stars >= 0 and result.stars <= 3, "stars must be 0 to 3")
	assert(result.playerCount >= 1 and result.playerCount <= 4, "playerCount must be 1 to 4")

	local progress = data.levels[entry.id]
	if not progress then
		progress = { stars = 0, bestCoins = { 0, 0, 0, 0 }, plays = 0 }
		data.levels[entry.id] = progress
	end
	local starsBefore = progress.stars
	progress.stars = math.max(starsBefore, result.stars)
	progress.bestCoins[result.playerCount] = math.max(progress.bestCoins[result.playerCount], result.roundCoins)
	progress.plays += 1
	if entry.isExam and starsBefore == 0 and progress.stars > 0 then
		data.lessonTickets += 1
	end

	local reward = {
		round = math.round((ROUND_BASE + ROUND_PER_STAR * result.stars) * CHAPTER_MULTIPLIER[entry.chapter]),
		newStars = NEW_STAR * (progress.stars - starsBefore),
		daily = if data.lastDailyBonus < today then DAILY_BONUS else 0,
	}
	if reward.daily > 0 then
		data.lastDailyBonus = today
	end
	data.coins += reward.round + reward.newStars + reward.daily
	return reward
end

function ProfileRules.stars(data: Types.PlayerProfile): { [string]: number }
	local stars: { [string]: number } = {}
	for levelId, progress in data.levels do
		stars[levelId] = progress.stars
	end
	return stars
end

-- Forgets receipts older than 60 days, but always keeps the newest 200.
function ProfileRules.trimPurchases(history: { [string]: number }, now: number)
	local ids: { string } = {}
	for id in history do
		table.insert(ids, id)
	end
	table.sort(ids, function(a, b)
		return history[a] > history[b]
	end)
	for index = PURCHASE_KEEP_COUNT + 1, #ids do
		if now - history[ids[index]] > PURCHASE_KEEP_SECONDS then
			history[ids[index]] = nil
		end
	end
end

-- The part a client may see.
function ProfileRules.publicView(data: Saved): { [string]: any }
	local view: { [string]: any } = table.clone(data) :: any
	view.purchaseHistory = nil
	view.saveMark = nil
	return view
end

return ProfileRules

--!strict
-- Level list and unlock rules, shared by the Lobby level board and the Hospital join check.
-- Pure logic: no Roblox services, so it also runs outside Studio.

local Types = require("./Types")

export type Entry = {
	id: Types.LevelId,
	order: number,
	chapter: number,
	name: string,
	isExam: boolean,
}
export type Chapter = { id: number, name: string, starsRequired: number }
export type StarsByLevel = { [string]: number }

local LevelCatalog = {}

LevelCatalog.chapters = {
	{ id = 1, name = "Clinic", starsRequired = 0 },
	{ id = 2, name = "City Hospital", starsRequired = 8 },
	{ id = 3, name = "Hospital Ship", starsRequired = 18 },
} :: { Chapter }

LevelCatalog.levels = {
	{ id = "L01", order = 1, chapter = 1, name = "First Day", isExam = false },
	{ id = "L02", order = 2, chapter = 1, name = "Doctor's Orders", isExam = false },
	{ id = "L03", order = 3, chapter = 1, name = "Achoo!", isExam = false },
	{ id = "L04", order = 4, chapter = 1, name = "Noodle Arms", isExam = false },
	{ id = "L05", order = 5, chapter = 1, name = "Market Day", isExam = true },
	{ id = "L06", order = 6, chapter = 2, name = "See-Through", isExam = false },
	{ id = "L07", order = 7, chapter = 2, name = "Say Goodnight", isExam = false },
	{ id = "L08", order = 8, chapter = 2, name = "Wash Your Hands", isExam = false },
	{ id = "L09", order = 9, chapter = 2, name = "Clear!", isExam = false },
	{ id = "L10", order = 10, chapter = 2, name = "Night Shift", isExam = true },
	{ id = "L11", order = 11, chapter = 3, name = "Heart to Heart", isExam = false },
	{ id = "L12", order = 12, chapter = 3, name = "Sleepwalkers", isExam = false },
	{ id = "L13", order = 13, chapter = 3, name = "Shake It Up", isExam = false },
	{ id = "L14", order = 14, chapter = 3, name = "Attraction", isExam = false },
	{ id = "L15", order = 15, chapter = 3, name = "Outbreak at Sea", isExam = true },
} :: { Entry }

LevelCatalog.firstLevelId = "L01" :: Types.LevelId

-- Highest order open to players. Raise it when a level ships. DevLevelId in Studio ignores it.
LevelCatalog.releasedThrough = 3

local byId: { [string]: Entry } = {}
for _, entry in LevelCatalog.levels do
	byId[entry.id] = entry
end

function LevelCatalog.get(levelId: string): Entry?
	return byId[levelId]
end

-- Unlocked = every earlier level has at least 1 star, and the stars earned BEFORE a chapter
-- reach that chapter's gate. Rules and examples: docs/01-Desain/Skor-dan-Progresi.md §6.
function LevelCatalog.isUnlocked(stars: StarsByLevel, levelId: string): boolean
	local target = byId[levelId]
	if not target then
		return false
	end
	local sum = 0
	for order = 1, target.order do
		local entry = LevelCatalog.levels[order]
		if sum < LevelCatalog.chapters[entry.chapter].starsRequired then
			return false
		end
		if order < target.order then
			local earned = stars[entry.id] or 0
			if earned < 1 then
				return false
			end
			sum += earned
		end
	end
	return true
end

-- What the Lobby and the Hospital ask before starting a level.
function LevelCatalog.canPlay(stars: StarsByLevel, levelId: string): boolean
	local entry = byId[levelId]
	return entry ~= nil and entry.order <= LevelCatalog.releasedThrough and LevelCatalog.isUnlocked(stars, levelId)
end

return LevelCatalog

--!strict
-- What the level board shows for one level. Pure logic. Only for display: the server checks
-- LevelCatalog.canPlay again. Docs: docs/01-Desain/Lobby.md §4.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)

-- New: open, no star yet. Saved: locked, but has stars from playing along with a friend.
export type Kind = "New" | "Stars" | "Locked" | "Saved" | "Soon"
export type LevelState = {
	kind: Kind,
	stars: number,
	needLevelId: string?, -- locked until this level has a star
	needStars: number?, -- or: locked until the chapters before have this many
	haveStars: number?,
}

local BoardRules = {}

-- Stars earned before this chapter, and how many it asks for.
function BoardRules.chapterStars(stars: LevelCatalog.StarsByLevel, chapterId: number): (number, number)
	local have = 0
	for _, level in LevelCatalog.levels do
		if level.chapter < chapterId then
			have += stars[level.id] or 0
		end
	end
	return have, LevelCatalog.chapters[chapterId].starsRequired
end

function BoardRules.stateOf(stars: LevelCatalog.StarsByLevel, levelId: string): LevelState
	local level = LevelCatalog.get(levelId) :: LevelCatalog.Entry
	local earned = stars[levelId] or 0
	if level.order > LevelCatalog.releasedThrough then
		return { kind = "Soon", stars = earned }
	elseif LevelCatalog.isUnlocked(stars, levelId) then
		return { kind = if earned > 0 then "Stars" else "New", stars = earned }
	end
	local kind: Kind = if earned > 0 then "Saved" else "Locked"
	-- The first thing to do comes first: a missing star, then the gate of a chapter.
	for order = 1, level.order do
		local entry = LevelCatalog.levels[order]
		local have, need = BoardRules.chapterStars(stars, entry.chapter)
		if have < need then
			return { kind = kind, stars = earned, needStars = need, haveStars = have }
		elseif order < level.order and (stars[entry.id] or 0) < 1 then
			return { kind = kind, stars = earned, needLevelId = entry.id }
		end
	end
	error(`{levelId} is locked without a reason`)
end

return BoardRules

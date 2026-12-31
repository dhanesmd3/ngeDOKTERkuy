--!strict
-- What the level board shows. Same rules as SharedSpec: modules are passed in.

return function(BoardRules: any, LevelCatalog: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end
	local function starsFrom(...: number): { [string]: number }
		local stars = {}
		for order, count in { ... } do
			stars[LevelCatalog.levels[order].id] = count
		end
		return stars
	end

	-- Chapters 2 and 3 are not released yet; the rules must already be right.
	local released = LevelCatalog.releasedThrough
	check(BoardRules.stateOf({}, LevelCatalog.levels[released + 1].id).kind == "Soon", "unreleased levels say soon")
	LevelCatalog.releasedThrough = #LevelCatalog.levels
	local ok, problem = pcall(function()
		check(BoardRules.stateOf({}, "L01").kind == "New", "L01 is new for everyone")
		local state = BoardRules.stateOf({}, "L03")
		check(state.kind == "Locked" and state.needLevelId == "L01", "the first missing star is named")
		state = BoardRules.stateOf(starsFrom(2), "L01")
		check(state.kind == "Stars" and state.stars == 2, "earned stars")
		check(BoardRules.stateOf(starsFrom(1), "L02").kind == "New", "one star opens the next level")
		state = BoardRules.stateOf(starsFrom(1, 0, 3), "L03")
		check(state.kind == "Saved" and state.stars == 3 and state.needLevelId == "L02", "stars from a friend are saved")
		state = BoardRules.stateOf(starsFrom(1, 1, 1, 1, 2), "L06")
		check(state.kind == "Locked" and state.needStars == 8 and state.haveStars == 6, "chapter 2 shows 6 of 8")
		check(BoardRules.stateOf(starsFrom(2, 2, 2, 1, 1), "L06").kind == "New", "8 stars open chapter 2")
		state = BoardRules.stateOf(starsFrom(2, 2, 2, 1, 1), "L11")
		check(state.needLevelId == "L06", "chapter 3 first asks for the levels in between")
		local have, need = BoardRules.chapterStars(starsFrom(2, 2, 2, 1, 1, 3), 2)
		check(have == 8 and need == 8, "a gate counts only the chapters before it")

		-- The board and the server must agree on every level, whatever the stars are.
		local random = Random.new(6)
		for _ = 1, 200 do
			local stars = {}
			for _, level in LevelCatalog.levels do
				stars[level.id] = math.max(0, random:NextInteger(-1, 3))
			end
			for _, level in LevelCatalog.levels do
				local kind = BoardRules.stateOf(stars, level.id).kind
				local open = kind == "New" or kind == "Stars"
				assert(open == LevelCatalog.canPlay(stars, level.id), `board and server disagree on {level.id}`)
			end
		end
		passed += 1
	end)
	LevelCatalog.releasedThrough = released
	assert(ok, problem)

	return passed
end

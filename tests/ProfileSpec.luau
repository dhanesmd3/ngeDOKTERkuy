--!strict
-- Rules for saved data. Same rules as SharedSpec: modules are passed in.

return function(ProfileRules: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end
	local function new(): any
		local data = table.clone(ProfileRules.template)
		data.levels, data.purchaseHistory = {}, {}
		return data
	end
	local function result(levelId: string, stars: number, coins: number, players: number?): any
		return { levelId = levelId, stars = stars, roundCoins = coins, playerCount = players or 1 }
	end

	-- First round: 2 stars in L01 on day one gives 330 Coins (docs/05-Bisnis/Skill-dan-Perk.md §3).
	local data = new()
	local reward = ProfileRules.applyResult(data, result("L01", 2, 210), "2027-03-14")
	check(reward.round == 80 and reward.newStars == 150 and reward.daily == 100, "first round reward")
	check(data.coins == 330 and data.levels.L01.stars == 2 and data.levels.L01.plays == 1, "first round is written")
	check(data.levels.L01.bestCoins[1] == 210 and data.levels.L01.bestCoins[2] == 0, "best score per player count")

	-- A worse replay on the same day.
	reward = ProfileRules.applyResult(data, result("L01", 0, 40), "2027-03-14")
	check(data.levels.L01.stars == 2 and data.levels.L01.bestCoins[1] == 210, "a worse replay lowers nothing")
	check(reward.round == 30 and reward.newStars == 0 and reward.daily == 0, "a replay pays only the round")
	check(data.coins == 360 and data.levels.L01.plays == 2, "a replay is counted")

	reward = ProfileRules.applyResult(data, result("L01", 3, 300, 4), "2027-03-15")
	check(reward.newStars == 75 and reward.daily == 100, "only the new star pays, and the next day has a bonus")
	check(data.levels.L01.bestCoins[4] == 300 and data.levels.L01.bestCoins[1] == 210, "scores do not mix")
	ProfileRules.applyResult(data, result("L01", 3, 300), "2027-03-14")
	check(data.lastDailyBonus == "2027-03-15", "a clock that runs back gives no second bonus")

	-- Round pay table in docs/05-Bisnis/Monetisasi.md §3.
	for chapter, pay in { { 30, 55, 80, 105 }, { 36, 66, 96, 126 }, { 42, 77, 112, 147 } } do
		for stars = 0, 3 do
			local levelId = string.format("L%02d", chapter * 5 - 4)
			local paid = ProfileRules.applyResult(new(), result(levelId, stars, 0), "2027-03-14").round
			check(paid == pay[stars + 1], `chapter {chapter} with {stars} stars pays {pay[stars + 1]}`)
		end
	end

	data = new()
	ProfileRules.applyResult(data, result("L05", 0, 0), "2027-03-14")
	check(data.lessonTickets == 0, "no ticket without a star")
	ProfileRules.applyResult(data, result("L05", 1, 0), "2027-03-14")
	ProfileRules.applyResult(data, result("L05", 3, 0), "2027-03-14")
	check(data.lessonTickets == 1, "one ticket per exam")
	check(ProfileRules.stars(data).L05 == 3, "stars by level")
	check(not pcall(ProfileRules.applyResult, data, result("L99", 1, 0), "2027-03-14"), "unknown level is an error")
	check(not pcall(ProfileRules.applyResult, data, result("L01", 4, 0), "2027-03-14"), "4 stars is an error")

	-- Migrations. No real one exists yet, so the order is checked with made-up steps.
	local steps = {
		function(old: any)
			old.coins = old.money
			old.money = nil
		end,
		function(old: any)
			old.coins *= 10
		end,
	}
	local old: any = { version = 1, money = 5 }
	check(ProfileRules.migrate(old, steps) and old.version == 3 and old.coins == 50, "steps run in order")
	check(ProfileRules.migrate(old, steps) and old.coins == 50, "running again changes nothing")
	local newer = { version = 4, coins = 7 }
	check(not ProfileRules.migrate(newer, steps) and newer.version == 4, "newer data is refused and untouched")
	data = new()
	check(ProfileRules.migrate(data) and data.version == ProfileRules.template.version, "new data is current")

	-- Receipts
	local day = 24 * 60 * 60
	local now = 1000 * day
	local history: { [string]: number } = {}
	for index = 1, 250 do
		history[`old{index}`] = now - 61 * day - index
	end
	ProfileRules.trimPurchases(history, now)
	check(history.old200 and not history.old201, "keeps the newest 200")
	for index = 1, 250 do
		history[`new{index}`] = now - day
	end
	ProfileRules.trimPurchases(history, now)
	check(history.new1 and history.new250 and not history.old1, "keeps everything younger than 60 days")

	data = new()
	data.purchaseHistory.receipt = 1
	local view = ProfileRules.publicView(data)
	check(view.purchaseHistory == nil and view.saveMark == nil and view.coins == 0, "clients never see receipts")
	check(data.purchaseHistory.receipt == 1, "the view is a copy")

	return passed
end

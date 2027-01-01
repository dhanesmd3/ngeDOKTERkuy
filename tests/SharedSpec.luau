--!strict
-- Pure logic checks. Modules are passed in, so the same file runs in Studio (Run.server.luau)
-- and later from a Lune script that requires them by path.

return function(LevelCatalog: any, TeleportContract: any, Tuning: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end

	-- LevelCatalog
	check(#LevelCatalog.levels == 15, "15 levels")
	for index, entry in LevelCatalog.levels do
		check(entry.order == index, `{entry.id} order matches its position`)
		check(entry.id == string.format("L%02d", index), `{entry.id} id matches its order`)
		check(entry.chapter == math.ceil(index / 5), `{entry.id} chapter`)
		check(entry.isExam == (index % 5 == 0), `{entry.id} exam flag`)
	end
	-- The 12 examples in docs/01-Desain/Skor-dan-Progresi.md §6.
	local function stars(...: number): { [string]: number }
		local byLevel = {}
		for order, earned in { ... } do
			byLevel[string.format("L%02d", order)] = earned
		end
		return byLevel
	end
	local unlockCases: { { any } } = {
		{ stars(), "L01", true },
		{ stars(0), "L02", false },
		{ stars(1), "L02", true },
		{ { L01 = 1, L09 = 3 }, "L10", false },
		{ { L01 = 1, L03 = 2 }, "L04", false },
		{ stars(1, 1, 2), "L04", true },
		{ stars(1, 1, 1, 1, 1), "L06", false },
		{ stars(2, 2, 2, 1, 1), "L06", true },
		{ stars(1, 1, 1, 1, 1, 3, 3, 3), "L06", false },
		{ stars(3, 2, 1, 1, 1, 3, 3, 3), "L09", true },
		{ stars(2, 2, 2, 2, 2, 2, 2, 1, 1, 1), "L11", false },
		{ stars(2, 2, 2, 1, 1, 2, 2, 2, 2, 2), "L11", true },
	}
	for index, case in unlockCases do
		check(LevelCatalog.isUnlocked(case[1], case[2]) == case[3], `unlock example {index}`)
	end
	check(not LevelCatalog.isUnlocked({}, "L99"), "unknown level stays locked")
	check(LevelCatalog.canPlay({}, "L01"), "a new player can play L01")
	local nextOrder = LevelCatalog.releasedThrough + 1
	if nextOrder <= #LevelCatalog.levels then
		local all = stars(3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3)
		check(not LevelCatalog.canPlay(all, LevelCatalog.levels[nextOrder].id), "unreleased levels stay locked")
	end

	-- TeleportContract
	local data = TeleportContract.build("L02", 11, { 11, 22 }, true)
	check(data.version == 1 and data.levelId == "L02" and #data.partyUserIds == 2, "build keeps its input")
	check(not pcall(TeleportContract.build, "L02", 11, { 22 }, true), "build rejects a leader outside the party")
	local function rejects(change: { [string]: any }, label: string)
		local raw: { [string]: any } =
			{ version = 1, levelId = "L02", leaderUserId = 11, partyUserIds = { 11, 22 }, botEnabled = true }
		for key, value in change do
			raw[key] = value
		end
		check(TeleportContract.validate(raw) == nil, `rejects {label}`)
	end
	check(TeleportContract.validate(nil) == nil, "rejects missing data")
	check(TeleportContract.validate("L02") == nil, "rejects a non-table")
	rejects({ version = 2 }, "another version")
	rejects({ levelId = "L16" }, "an unknown level")
	rejects({ levelId = 2 }, "a level id that is not a string")
	rejects({ leaderUserId = 1.5 }, "a fractional user id")
	rejects({ leaderUserId = 0 / 0 }, "NaN as user id")
	rejects({ leaderUserId = 33 }, "a leader outside the party")
	rejects({ partyUserIds = { 11, 11 } }, "duplicate members")
	rejects({ partyUserIds = { 11, 2, 3, 4, 5 } }, "five members")
	rejects({ partyUserIds = {} }, "an empty party")
	rejects({ botEnabled = "yes" }, "botEnabled that is not a boolean")

	local function resolves(expected: string, raw: any, sender: number, stars: any, label: string)
		check(TeleportContract.resolveLevel(raw, sender, stars) == expected, label)
	end
	resolves("L02", data, 11, { L01 = 1 }, "leader with progress gets the level")
	resolves("L01", data, 11, {}, "locked level falls back to L01")
	resolves("L01", data, 22, { L01 = 3 }, "a member's copy does not count")
	resolves("L01", nil, 11, { L01 = 3 }, "no data falls back to L01")

	-- Tuning
	check(Tuning.crewPower(1, true) == 1.6, "the Intern counts 0.6")
	check(Tuning.waveTime(20, 2) == 20, "waves are written for 2 players")
	check(Tuning.waveTime(20, 1) == 30, "patients come slower without the Intern")
	check(Tuning.waveTime(20, 3) == 15, "patients come faster for 3 players")
	for taskId, numbers in Tuning.Tasks do
		check(numbers.min < numbers.target, `{taskId}: minimum is below target`)
	end
	for eventId, numbers in Tuning.Events do
		check(numbers.heat <= Tuning.Chaos.heatLimit[1], `{eventId} can start in a solo round`)
	end
	local throw = Tuning.Throw
	for _, kind in { throw.item, throw.patient } do
		local t = kind.toMachineSeconds
		local height = throw.releaseHeight + kind.lift * t - throw.gravity * t * t / 2
		check(height > 0 and height < throw.catchHeight, "an assisted throw arrives between floor and head")
	end
	for name, style in throw.styles do
		check(style.range > throw.minRange and style.range <= throw.maxRange, `{name} without a target stays in range`)
		check(style.minSeconds < style.maxSeconds, `{name}: flight times`)
	end
	for _, key in { "heatLimit", "majorAtOnce", "gapSeconds", "budgetMultiplier" } do
		check(#Tuning.Chaos[key] == 4, `Chaos.{key} covers 1 to 4 players`)
	end

	return passed
end

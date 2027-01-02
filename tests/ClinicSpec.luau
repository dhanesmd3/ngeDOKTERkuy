--!strict
-- The rules of the clinic try-out. Same shape as SharedSpec: modules are passed in.

return function(Rules: any, Layout: any, Ward: any, ThrowRules: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end

	-- docs/02-Level/L01-First-Day.md: patients without the first one; without the Intern a single doctor gets 6.
	for players, expected in { 5, 8, 11, 15 } do
		check(#Rules.arrivals(players) == expected, `{players} players: {expected} more patients`)
	end
	-- docs/01-Desain/Skor-dan-Progresi.md §2
	check(Rules.pay(100, 1) == 46 and Rules.pay(75, 2) == 46 and Rules.pay(0, 1) == 30, "pay follows the patience left")
	check(Rules.pay(125, 6) == 75 and Rules.pay(999, 99) == 75, "and has a limit")
	check(Rules.stars(109, 2) == 0 and Rules.stars(110, 2) == 1 and Rules.stars(180, 2) == 2 and Rules.stars(330, 2) == 3, "stars for two")

	for bed = 1, #Layout.beds do
		for _, isLeaving in { false, true } do
			local seconds = Ward.walkSeconds(bed, isLeaving)
			local before, after = Ward.walk(bed, isLeaving, seconds - 0.01), Ward.walk(bed, isLeaving, seconds + 0.01)
			check(before ~= nil and after == nil, `bed {bed}: the walk takes as long as it says`)
		end
		local lying = Ward.lying(bed)
		local last = Ward.walk(bed, false, Ward.walkSeconds(bed, false) - 0.001) :: CFrame
		check((last.Position - lying.Position).Magnitude < 0.2, `bed {bed}: and ends on the pillow`)
		check(lying.UpVector.X < -0.99 and lying.LookVector.Y > 0.99, `bed {bed}: on the back, head to the wall`)
	end
	-- L01 §"Lemparan andalan": over the counter yes, straight from the cabinet no. The reach counts to the edge of the bed.
	local bed = { { position = Ward.lying(1).Position, isFriend = false, key = workspace, edge = 4 } }
	check(ThrowRules.pick(Vector3.new(-1, 3.6, -16), -Vector3.xAxis, bed) ~= nil, "a throw over the counter reaches the bed")
	check(ThrowRules.pick(Vector3.new(12, 3.6, -16), -Vector3.xAxis, bed) == nil, "a throw from the cabinet does not")
	check(Ward.onExit(Layout.exit.middle) and not Ward.onExit(Layout.start), "the exit is the green mat")
	return passed
end

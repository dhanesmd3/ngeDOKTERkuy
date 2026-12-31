--!strict
-- Throw arcs, aim help and doctor outfits. Same rules as SharedSpec: modules are passed in.

return function(ThrowRules: any, Outfits: any, Tuning: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end
	local from = Vector3.new(0, 3.5, 0)
	local ahead = Vector3.zAxis
	local function at(degrees: number, distance: number, isFriend: boolean): any
		local angle = math.rad(degrees)
		return { position = Vector3.new(math.sin(angle), 0, math.cos(angle)) * distance, isFriend = isFriend, key = nil }
	end
	local function picks(targets: { any }): any
		return ThrowRules.pick(from, ahead, targets)
	end

	local bed, wide = at(10, 12, false), at(23, 12, false)
	check(picks({ wide, bed }) == bed, "the smallest angle wins")
	check(picks({ at(25, 12, false) }) == nil, "nothing outside the aim help")
	check(picks({ at(0, 4, false), at(0, 29, false) }) == nil, "nothing too close or too far")
	local friend = at(-13, 12, true)
	check(picks({ bed, friend }) == friend, "a friend wins within 4 degrees")
	check(picks({ bed, at(-15, 12, true) }) == bed, "but not beyond")

	local to = Vector3.new(4, 2, 15)
	local velocity = ThrowRules.aim(from, to, 0.6)
	check((ThrowRules.position(from, velocity, 0.6) - to).Magnitude < 0.01, "an aimed throw arrives")
	check(ThrowRules.position(from, velocity, 0.3).Y > from.Y, "and flies in an arc")
	local free = ThrowRules.straight(ahead, "item")
	local seconds = ThrowRules.landSeconds(from, free, 0.5)
	check(math.abs(ThrowRules.position(from, free, seconds).Y - 0.5) < 0.01, "a free throw ends on the floor")
	local far = ThrowRules.lead(from, Vector3.new(100, 0, 0), 0.55)
	check(math.abs(far.X - Tuning.Throw.maxLead) < 0.01, "the lead has a limit")
	local near = ThrowRules.lead(from, Vector3.new(10, 50, 0), 0.5)
	check((near - from - Vector3.new(5, 0, 0)).Magnitude < 0.01, "and ignores jumping")
	check(ThrowRules.flat(Vector3.yAxis) == nil, "looking straight up is no direction")

	local patterns = {}
	for _, suit in Outfits.suits do
		patterns[suit.pattern] = true
	end
	check(#Outfits.suits == 4 and patterns.Plain and patterns.Stripe and patterns.Dots and patterns.Cross, "4 suits, 4 patterns")
	check(#Outfits.hats == 3, "3 hats")
	local start = Outfits.default(-3)
	check(Outfits.isValid("Suit", start.Suit) and Outfits.isValid("Hat", start.Hat), "the default outfit exists")
	check(not Outfits.isValid("Suit", "ScrubCap") and not Outfits.isValid("Shoes", "Blue"), "wrong slots are refused")
	return passed
end

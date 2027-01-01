--!strict
-- Throw arcs, aim help, falls and doctor outfits. Same rules as SharedSpec: modules are passed in.

return function(ThrowRules: any, Tumble: any, Outfits: any, Tuning: any): number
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
	for _, style in ThrowRules.styles do
		local numbers = Tuning.Throw.styles[style]
		check(ThrowRules.secondsTo(style, 0) == numbers.minSeconds, `{style}: a short throw still flies`)
		check(ThrowRules.secondsTo(style, 100) == numbers.maxSeconds, `{style}: a long throw does not hang`)
		local turns = ThrowRules.spin(ahead, style, 0.5, true, Vector3.one).Magnitude * 0.5 / (2 * math.pi)
		check(math.abs(turns - math.round(turns)) < 0.001, `{style}: a friend gets whole turns`)
	end

	local low, high = Vector3.new(-40, 0, -40), Vector3.new(40, 0, 40)
	local bedBox = { name = "Bed", cframe = CFrame.new(0, 1, 0), size = Vector3.new(4, 2, 6), soft = true }
	local function fall(velocity: Vector3, spin: Vector3, boxes: { any }): any
		local start = { cframe = CFrame.new(0, 5, 0), velocity = velocity, spin = spin }
		return Tumble.run(start, { floor = 0, low = low, high = high, boxes = boxes })
	end
	for index, spin in { Vector3.zero, Vector3.new(-11, 1, 2), Vector3.new(6, -3, 1), Vector3.new(0, 2, 9) } do
		local speed = Vector3.new(0, 4, -8 * index)
		local path = fall(speed, spin, {})
		local rest = path.frames[#path.frames].Position
		check(path.seconds < Tuning.Throw.fall.maxSeconds, `fall {index} comes to rest`)
		check(rest.Y > 0.2 and rest.Y < 1.3, `fall {index} ends on the floor`)
		check(math.abs(rest.X) < 40 and math.abs(rest.Z) < 40, `fall {index} stays inside`)
		check(#path.hits >= 2 and path.hits[1].on == "Floor", `fall {index} bounces`)
		check((fall(speed, spin, {}).frames[#path.frames].Position - rest).Magnitude == 0, `fall {index} is repeatable`)
	end
	local walled = fall(Vector3.new(0, 4, -70), Vector3.zero, {})
	check(walled.frames[#walled.frames].Position.Z > -40, "the border stops a fast throw")
	check(fall(Vector3.new(3, 2, 2), Vector3.new(-5, 0, 0), { bedBox }).on == "Bed", "a mattress keeps what lands on it")
	local far = ThrowRules.lead(from, Vector3.new(100, 0, 0), 0.55)
	check(math.abs(far.X - Tuning.Throw.maxLead) < 0.01, "the lead has a limit")
	local near = ThrowRules.lead(from, Vector3.new(10, 50, 0), 0.5)
	check((near - from - Vector3.new(5, 0, 0)).Magnitude < 0.01, "and ignores jumping")
	check(ThrowRules.flat(Vector3.yAxis) == nil, "looking straight up is no direction")

	local patterns = {}
	for _, suit in Outfits.suits do
		patterns[suit.pattern] = true
	end
	check(#Outfits.suits == 4 and patterns.Plain and patterns.Stripe and patterns.Dots and patterns.Ring, "4 suits, 4 patterns")
	check(#Outfits.hats == 3, "3 hats")
	local start = Outfits.default(-3)
	check(Outfits.isValid("Suit", start.Suit) and Outfits.isValid("Hat", start.Hat), "the default outfit exists")
	check(not Outfits.isValid("Suit", "ScrubCap") and not Outfits.isValid("Shoes", "Blue"), "wrong slots are refused")
	return passed
end

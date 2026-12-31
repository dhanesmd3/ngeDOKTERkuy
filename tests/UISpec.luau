--!strict
-- Pure parts of the UI kit. Same rules as SharedSpec: modules are passed in.

return function(Scale: any, Text: any, Meter: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end

	-- The four test screens in docs/04-Seni/UI.md §3.
	check(Scale.metrics(375).factor == 0.7 and Scale.metrics(375).isPhone, "667 x 375 is a phone at the smallest scale")
	check(Scale.metrics(390).isPhone, "844 x 390 is a phone")
	check(not Scale.metrics(768).isPhone, "1024 x 768 is not a phone")
	check(Scale.metrics(720).factor == 1, "panels are drawn for 720 high")
	check(Scale.metrics(1080).factor == 1.3, "panels stop growing at 1.3")
	check(Scale.textPoints("Body", true, 1) == 16 and Scale.textPoints("Body", false, 1) == 18, "body text sizes")
	check(Scale.textPoints("Small", true, 1.4) == 18, "Text size 140% makes text bigger")

	check(Scale.atLeast(48, 768 / 720) == 45 and Scale.atLeast(48, 0.7) == 69, "touch sizes round up")

	check(Text.fill("Shift score", {}) == "Shift score", "text without parameters")
	check(
		Text.fill("{Points:int} more for {Stars:int} stars", { Points = 37, Stars = 3 }) == "37 more for 3 stars",
		"typed parameters"
	)
	check(Text.fill("Hi {Name}", { Name = "100%1" }) == "Hi 100%1", "values are inserted as they are")
	check(not pcall(Text.fill, "Hi {Name}", {}), "a missing parameter is an error")

	local bands = { { upTo = 0.2, icon = "alert" }, { upTo = 0.5, icon = "clock" }, { upTo = 1, icon = "check" } }
	for _, case in { { 0, "alert" }, { 0.2, "alert" }, { 0.21, "clock" }, { 0.5, "clock" }, { 1, "check" } } :: { { any } } do
		check(Meter.bandFor(bands, case[1]).icon == case[2], `meter band at {case[1]}`)
	end

	return passed
end

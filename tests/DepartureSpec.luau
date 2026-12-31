--!strict
-- When a failed teleport is tried again. Same rules as SharedSpec: modules are passed in.

return function(Departure: any, Tuning: any): number
	local passed = 0
	local function check(condition: any, message: string)
		assert(condition, message)
		passed += 1
	end
	local Result = Enum.TeleportResult
	for try, seconds in Tuning.Travel.retrySeconds do
		check(Departure.retryDelay(Result.Failure, try, false) == seconds, `try {try} waits {seconds} seconds`)
	end
	check(Departure.retryDelay(Result.Failure, 4, false) == nil, "a party gets three new tries")
	check(Departure.retryDelay(Result.Failure, 1, true) == 1, "someone left behind gets one new try")
	check(Departure.retryDelay(Result.Failure, 2, true) == nil, "and only one")
	check(Departure.retryDelay(Result.Flooded, 1, false) == Tuning.Travel.floodedSeconds, "flooded waits longer")
	check(Departure.retryDelay(Result.Unauthorized, 1, false) == nil, "no permission does not get better by waiting")
	return passed
end

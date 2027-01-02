--!strict
-- How a throw flies and who it goes to. Pure math, the same on the server and on every client.
-- Docs: docs/01-Desain/Gameplay-Inti.md §3. Numbers: Tuning.Throw.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tuning = require(ReplicatedStorage.Shared.Tuning)

export type Style = "Under" | "Over"
export type Target = {
	position: Vector3, -- where the thing must arrive, already led for moving targets
	isFriend: boolean,
	key: Instance, -- the friend's Player, or the bed or machine
	edge: number?, -- from `position` to the edge of a big target; the reach counts to there
}

local FLAT = Vector3.new(1, 0, 1)

local ThrowRules = {}

ThrowRules.styles = { "Under", "Over" } :: { Style }

function ThrowRules.flat(direction: Vector3): Vector3?
	local flat = direction * FLAT
	return if flat.Magnitude > 0.01 then flat.Unit else nil
end

-- The target closest to `facing`. A friend wins when the difference is small.
function ThrowRules.pick(from: Vector3, facing: Vector3, targets: { Target }): Target?
	local numbers = Tuning.Throw
	local best: Target? = nil
	local bestScore = math.huge
	for _, target in targets do
		local offset = (target.position - from) * FLAT
		local distance = offset.Magnitude - (target.edge or 0)
		if distance >= numbers.minRange and distance <= numbers.maxRange then
			local angle = math.deg(math.acos(math.clamp(offset.Unit:Dot(facing), -1, 1)))
			local score = angle - (if target.isFriend then numbers.friendBiasDegrees else 0)
			if angle <= numbers.aimAssistDegrees and score < bestScore then
				best, bestScore = target, score
			end
		end
	end
	return best
end

-- Flight time of an item over `distance`.
function ThrowRules.secondsTo(style: Style, distance: number): number
	local numbers = Tuning.Throw.styles[style]
	return math.clamp(distance / numbers.speed, numbers.minSeconds, numbers.maxSeconds)
end

-- Where someone who keeps running will be when the throw arrives.
function ThrowRules.lead(position: Vector3, velocity: Vector3, seconds: number): Vector3
	local step = velocity * FLAT * seconds
	return position + (if step.Magnitude > Tuning.Throw.maxLead then step.Unit * Tuning.Throw.maxLead else step)
end

-- Start velocity that arrives at `to` after `seconds`.
function ThrowRules.aim(from: Vector3, to: Vector3, seconds: number): Vector3
	return (to - from) / seconds + Vector3.new(0, Tuning.Throw.gravity * seconds / 2, 0)
end

function ThrowRules.position(from: Vector3, velocity: Vector3, seconds: number): Vector3
	return from + velocity * seconds - Vector3.new(0, Tuning.Throw.gravity * seconds * seconds / 2, 0)
end

-- How the thing turns on its way (world axis, radians per second). A friend gets whole turns, so it arrives
-- upright; anything else gets a bit of chance (`luck`, three numbers from -1 to 1), so no fall is the same.
function ThrowRules.spin(facing: Vector3, style: Style, seconds: number, isFriend: boolean, luck: Vector3): Vector3
	local numbers = Tuning.Throw.styles[style]
	local side = facing:Cross(Vector3.yAxis)
	if isFriend then
		return side * (numbers.flips * 2 * math.pi / seconds)
	end
	return side * (numbers.spin * (1 + luck.X * 0.35)) + Vector3.yAxis * (luck.Y * 3) + facing * (luck.Z * 3)
end

return ThrowRules

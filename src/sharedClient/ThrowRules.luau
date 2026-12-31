--!strict
-- How a throw flies and who it goes to. Pure math, the same on the server and on every client.
-- Docs: docs/01-Desain/Gameplay-Inti.md §3. Numbers: Tuning.Throw.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tuning = require(ReplicatedStorage.Shared.Tuning)

export type Kind = "item" | "patient"
export type Target = {
	position: Vector3, -- where the thing must arrive, already led for moving targets
	isFriend: boolean,
	key: Instance, -- the friend's Player, or the bed or machine
}

local FLAT = Vector3.new(1, 0, 1)

local ThrowRules = {}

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
		local distance = offset.Magnitude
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

function ThrowRules.secondsTo(kind: Kind, isFriend: boolean): number
	local numbers = Tuning.Throw[kind]
	return if isFriend then numbers.toFriendSeconds else numbers.toMachineSeconds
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

-- Start velocity without a target.
function ThrowRules.straight(facing: Vector3, kind: Kind): Vector3
	local numbers = Tuning.Throw[kind]
	return facing * numbers.speed + Vector3.new(0, numbers.lift, 0)
end

function ThrowRules.position(from: Vector3, velocity: Vector3, seconds: number): Vector3
	return from + velocity * seconds - Vector3.new(0, Tuning.Throw.gravity * seconds * seconds / 2, 0)
end

-- Seconds until the thing comes down to height `floor`.
function ThrowRules.landSeconds(from: Vector3, velocity: Vector3, floor: number): number
	local gravity, up = Tuning.Throw.gravity, velocity.Y
	return (up + math.sqrt(math.max(0, up * up + 2 * gravity * (from.Y - floor)))) / gravity
end

return ThrowRules

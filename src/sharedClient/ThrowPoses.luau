--!strict
-- What the doctor's body does while carrying, throwing and catching. Pure data and math; DoctorMotion puts it
-- on the character. Docs: docs/01-Desain/Kontrol-dan-Kamera.md §5.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

-- Degrees: X swings forward, Y turns. `drop` lowers the hips in studs. `weight` 1 replaces the walk animation.
export type Joint = { x: number, y: number, drop: number, weight: number }
export type Pose = { [string]: Joint }
type Key = { at: number, pose: Pose, ease: "In" | "Out" | "Both" }

local function joint(x: number, y: number?, drop: number?): Joint
	return { x = x, y = y or 0, drop = drop or 0, weight = 1 }
end

-- Both arms do the same, mirrored.
local function arms(shoulder: number, inward: number, elbow: number): Pose
	return {
		RightShoulder = joint(shoulder, inward),
		LeftShoulder = joint(shoulder, -inward),
		RightElbow = joint(elbow),
		LeftElbow = joint(elbow),
	}
end

local function body(pose: Pose, waist: number, neck: number, drop: number, right: { number }, left: { number }): Pose
	pose.Waist, pose.Neck, pose.Root = joint(waist), joint(neck), joint(0, 0, drop)
	pose.RightHip, pose.RightKnee = joint(right[1]), joint(right[2])
	pose.LeftHip, pose.LeftKnee = joint(left[1]), joint(left[2])
	return pose
end

local ThrowPoses = {}

ThrowPoses.none = {} :: Pose
ThrowPoses.carry = arms(72, 14, 24)
ThrowPoses.reach = arms(96, 18, 6)
ThrowPoses.reach.Waist, ThrowPoses.reach.Neck = joint(-6), joint(8)
local absorb = body(arms(52, 10, 62), 18, -6, 0.35, { 30, -56 }, { 30, -56 })

local KEYS: { [ThrowRules.Style]: { Key } } = {
	Under = {
		{ at = 0, pose = ThrowPoses.carry, ease = "Both" },
		{ at = 0.19, pose = body(arms(14, 12, 8), -30, 18, 0.45, { 38, -68 }, { 38, -68 }), ease = "Out" },
		{ at = 0.3, pose = body(arms(112, 8, 4), 10, 4, -0.1, { -4, 0 }, { 4, 0 }), ease = "In" },
		{ at = 0.44, pose = body(arms(158, 2, 18), 16, 10, 0, { 0, 0 }, { 0, 0 }), ease = "Out" },
	},
	Over = {
		{ at = 0, pose = ThrowPoses.carry, ease = "Both" },
		{ at = 0.18, pose = body(arms(192, 6, 52), 30, -12, 0.08, { -18, -22 }, { 26, -16 }), ease = "Out" },
		{ at = 0.27, pose = body(arms(128, 8, 6), -14, 6, 0.12, { -24, -14 }, { 34, -34 }), ease = "In" },
		{ at = 0.37, pose = body(arms(34, 6, 10), -42, 24, 0.2, { -34, -18 }, { 42, -48 }), ease = "Out" },
	},
}
local CATCH: { Key } = {
	{ at = 0, pose = ThrowPoses.reach, ease = "Both" },
	{ at = 0.1, pose = absorb, ease = "Out" },
	{ at = 0.5, pose = ThrowPoses.carry, ease = "Both" },
}
ThrowPoses.catchSeconds = 0.5

local function eased(ease: string, share: number): number
	if ease == "In" then
		return share * share
	elseif ease == "Out" then
		return 1 - (1 - share) ^ 3
	end
	return share * share * (3 - 2 * share)
end

-- A joint that only one of the two poses moves fades in or out.
function ThrowPoses.mix(from: Pose, to: Pose, share: number): Pose
	local mixed: Pose = {}
	local function add(name: string)
		local a, b = from[name] or to[name], to[name] or from[name]
		local weightA, weightB = if from[name] then a.weight else 0, if to[name] then b.weight else 0
		mixed[name] = {
			x = a.x + (b.x - a.x) * share,
			y = a.y + (b.y - a.y) * share,
			drop = a.drop + (b.drop - a.drop) * share,
			weight = weightA + (weightB - weightA) * share,
		}
	end
	for name in from do
		add(name)
	end
	for name in to do
		if not mixed[name] then
			add(name)
		end
	end
	return mixed
end

local function sample(keys: { Key }, seconds: number): Pose
	for index = 2, #keys do
		local from, to = keys[index - 1], keys[index]
		if seconds <= to.at then
			local share = math.clamp((seconds - from.at) / (to.at - from.at), 0, 1)
			return ThrowPoses.mix(from.pose, to.pose, eased(to.ease, share))
		end
	end
	return keys[#keys].pose
end

function ThrowPoses.swing(style: ThrowRules.Style, seconds: number): Pose
	return sample(KEYS[style], seconds)
end

function ThrowPoses.caught(seconds: number): Pose
	return sample(CATCH, seconds)
end

-- From the button until the body is its own again.
function ThrowPoses.swingSeconds(style: ThrowRules.Style): number
	local numbers = Tuning.Throw.styles[style]
	return numbers.windup + numbers.recover
end

return ThrowPoses

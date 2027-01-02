--!strict
-- Puts a pose from ThrowPoses on a doctor, on top of the walking animation. Runs on every screen for every
-- doctor; nothing is sent over the network. Call step() in PreSimulation: the animations have been played by
-- then. Avatars without these joints (R6) keep their normal animation.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ThrowPoses = require(ReplicatedStorage.SharedClient.ThrowPoses)

local JOINTS = {
	"Root", "Waist", "Neck", "RightShoulder", "LeftShoulder", "RightElbow", "LeftElbow",
	"RightHip", "LeftHip", "RightKnee", "LeftKnee",
}
local LEGS = { Root = true, RightHip = true, LeftHip = true, RightKnee = true, LeftKnee = true }
local WALK_SPEED = 7 -- from here on the legs only walk

type Moved = {
	joint: any, -- Motor6D or AnimationConstraint, whichever this avatar has
	now: ThrowPoses.Joint,
	base: CFrame, -- from the animation
	set: CFrame?, -- what we wrote last
}

local DoctorMotion = {}

local bodies: { [Model]: { [string]: Moved } } = {}

local function jointsOf(character: Model): { [string]: Moved }
	local found: { [string]: Moved } = {}
	for _, thing in character:GetDescendants() do
		if (thing:IsA("Motor6D") or thing:IsA("AnimationConstraint")) and table.find(JOINTS, thing.Name) then
			found[thing.Name] = {
				joint = thing,
				now = { x = 0, y = 0, drop = 0, weight = 0 },
				base = CFrame.identity,
				set = nil,
			}
		end
	end
	return found
end

local function bodyOf(character: Model): { [string]: Moved }
	local body = bodies[character]
	local waist = body and body.Waist
	if not body or (waist and not waist.joint:IsDescendantOf(character)) or not next(body) then
		if not body then
			character.Destroying:Once(function()
				bodies[character] = nil
			end)
		end
		body = jointsOf(character)
		bodies[character] = body
	end
	return body
end

-- `quick`: how fast the body follows the pose, per second.
function DoctorMotion.step(character: Model, root: BasePart, wanted: ThrowPoses.Pose, quick: number, dt: number)
	local share = 1 - math.exp(-dt * quick)
	local walking = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude / WALK_SPEED
	local standing = 1 - math.clamp(walking, 0, 1)
	for name, moved in bodyOf(character) do
		local now, goal = moved.now, wanted[name]
		if goal then
			if now.weight < 0.03 then
				now.x, now.y, now.drop = goal.x, goal.y, goal.drop
			end
			now.x += (goal.x - now.x) * share
			now.y += (goal.y - now.y) * share
			now.drop += (goal.drop - now.drop) * share
			now.weight += (goal.weight - now.weight) * share
		else
			now.weight -= now.weight * share
		end
		-- The animation writes Transform every frame; if it did not, ours is still there.
		if moved.joint.Transform ~= moved.set then
			moved.base = moved.joint.Transform
		end
		if now.weight > 0.002 then
			local weight = now.weight * (if LEGS[name] then standing else 1)
			local turn = CFrame.fromEulerAnglesYXZ(math.rad(now.x), math.rad(now.y), 0)
			moved.joint.Transform = if name == "Root"
				then CFrame.new(0, -now.drop * weight, 0) * moved.base
				else moved.base:Lerp(turn, weight)
			moved.set = moved.joint.Transform
		elseif moved.set then
			moved.joint.Transform = moved.base
			moved.set = nil
		end
	end
end

return DoctorMotion

--!strict
-- The clinic as the server and every client see it: who stands where, what can be thrown at, and how patients walk.
-- Same shape as the Lobby's PracticeField, so ThrowAim and ThrownView work here too.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(script.Parent.Layout)
local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
local Tumble = require(ReplicatedStorage.SharedClient.Tumble)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

export type Plan = {
	from: Vector3,
	place: Vector3,
	seconds: number,
	velocity: Vector3,
	target: ThrowRules.Target?,
}

local FLAT = Vector3.new(1, 0, 1)
local CATCH_HEIGHT = 3
local REST_HEIGHT = 0.9 -- a throw without a target aims this far above the floor
local STAND_HEIGHT = 1.7 -- from the floor to the middle of a standing patient
local AISLE_X = -21.5 -- patients walk along the foot ends of the beds
local WALK_SPEED, LEAVE_SPEED = 11, 9
local BED_EDGE = 4 -- from the patient to the near edge of the bed
local HOP_SECONDS = 0.5 -- from the floor onto the mattress

local Ward = {}

Ward.patientScale = 1.8 -- of a practice doll

function Ward.room(): any
	return workspace:WaitForChild("Clinic")
end

function Ward.things(): { any }
	return Ward.room().Things:GetChildren()
end

function Ward.floorY(): number
	return 0
end

function Ward.isBed(name: string): boolean
	return name:match("^Bed%d") ~= nil
end

function Ward.clamp(position: Vector3): Vector3
	local x, z = Layout.width / 2 - 1, Layout.depth / 2 - 1
	return Vector3.new(math.clamp(position.X, -x, x), position.Y, math.clamp(position.Z, -z, z))
end

function Ward.rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	return if root and humanoid and humanoid.Health > 0 then root else nil
end

function Ward.onExit(position: Vector3): boolean
	local low, high = Layout.exit.low, Layout.exit.high
	return position.X > low.X and position.X < high.X and position.Z > low.Z and position.Z < high.Z and position.Y < 7
end

-- On the back, head on the pillow at the wall.
function Ward.lying(bed: number): CFrame
	local at = Layout.beds[bed]
	return CFrame.fromMatrix(Vector3.new(at.X + 0.1, 3.25, at.Z), Vector3.zAxis, -Vector3.xAxis, -Vector3.yAxis)
end

local function between(from: Vector3, to: Vector3, share: number): CFrame
	local flat = (to - from) * FLAT
	local at = from:Lerp(to, share)
	return CFrame.lookAlong(at, if flat.Magnitude > 0.01 then flat.Unit else Vector3.zAxis)
end

-- Where a patient is, `time` seconds after starting to walk from the door to the bed or back. Nil when there.
function Ward.walk(bed: number, isLeaving: boolean, time: number): CFrame?
	local up = Vector3.new(0, STAND_HEIGHT, 0)
	local door, bedside = Layout.door + up, Vector3.new(AISLE_X, STAND_HEIGHT, Layout.beds[bed].Z)
	local corner = Vector3.new(AISLE_X, STAND_HEIGHT, door.Z)
	local first, second = (corner - door).Magnitude, (bedside - corner).Magnitude
	local speed = if isLeaving then LEAVE_SPEED else WALK_SPEED
	local total = (first + second) / speed + HOP_SECONDS
	if time >= total then
		return nil
	end
	local along = (if isLeaving then total - time else time) * speed
	if along > first + second then
		local share = (along - first - second) / speed / HOP_SECONDS
		local standing = CFrame.lookAlong(bedside, -Vector3.xAxis)
		return standing:Lerp(Ward.lying(bed), share) + Vector3.new(0, math.sin(share * math.pi) * 2, 0)
	end
	local at = if along < first
		then between(door, corner, along / first)
		else between(corner, bedside, (along - first) / math.max(second, 0.01))
	if isLeaving then
		at *= CFrame.Angles(0, math.pi, 0)
	end
	local step = math.sin(along * 1.5)
	return at * CFrame.new(0, math.abs(step) * 0.35, 0) * CFrame.Angles(0, 0, step * 0.16) -- a waddle
end

function Ward.walkSeconds(bed: number, isLeaving: boolean): number
	local way = math.abs(Layout.door.X - AISLE_X) + math.abs(Layout.door.Z - Layout.beds[bed].Z)
	return way / (if isLeaving then LEAVE_SPEED else WALK_SPEED) + HOP_SECONDS
end

function Ward.releasePoint(root: BasePart, facing: Vector3, style: ThrowRules.Style): Vector3
	local numbers = Tuning.Throw.styles[style]
	return Ward.clamp(Vector3.new(root.Position.X, numbers.height, root.Position.Z) + facing * numbers.ahead)
end

local function targets(thrower: Player, style: ThrowRules.Style, from: Vector3): { ThrowRules.Target }
	local found: { ThrowRules.Target } = {}
	if thrower:GetAttribute("HoldKind") == "Patient" then
		table.insert(found, { position = Layout.exit.middle + Vector3.new(0, 1.5, 0), isFriend = false, key = Ward.room() })
	else
		for _, thing in Ward.things() do
			local bed, stage = thing:GetAttribute("Bed"), thing:GetAttribute("Stage")
			if bed and (stage == "New" or stage == "Needs") then
				table.insert(found, { position = Ward.lying(bed).Position, isFriend = false, key = thing, edge = BED_EDGE })
			end
		end
	end
	for _, player in Players:GetPlayers() do
		local root = player ~= thrower and not player:GetAttribute("Holding") and Ward.rootOf(player)
		if root then
			local position = root.Position
			for _ = 1, 2 do
				local seconds = ThrowRules.secondsTo(style, ((position - from) * FLAT).Magnitude)
				position = ThrowRules.lead(root.Position, root.AssemblyLinearVelocity, seconds)
			end
			table.insert(found, { position = Vector3.new(position.X, CATCH_HEIGHT, position.Z), isFriend = true, key = player })
		end
	end
	return found
end

-- The throw that would leave the hands now. The server and the preview both ask this. Nothing here moves by the
-- clock, so the time that PracticeField needs is not used.
function Ward.plan(thrower: Player, root: BasePart, facing: Vector3, style: ThrowRules.Style, _serverTime: number): Plan
	local from = Ward.releasePoint(root, facing, style)
	local target = ThrowRules.pick(from, facing, targets(thrower, style, from))
	local place: Vector3
	if target then
		place = target.position
	else
		local ahead = Ward.clamp(from + facing * Tuning.Throw.styles[style].range)
		place = Vector3.new(ahead.X, REST_HEIGHT, ahead.Z)
	end
	local seconds = ThrowRules.secondsTo(style, ((place - from) * FLAT).Magnitude)
	return { from = from, place = place, seconds = seconds, velocity = ThrowRules.aim(from, place, seconds), target = target }
end

local boxes: { Tumble.Box } = {}
for _, block in Layout.blocks do
	table.insert(boxes, { name = block.name, cframe = CFrame.new(block.at), size = block.size, soft = block.soft })
end
local half = Vector3.new(Layout.width / 2, 0, Layout.depth / 2)
local world: Tumble.World = { floor = 0, low = -half, high = half, boxes = boxes }

function Ward.world(_startedAt: number): Tumble.World
	return world
end

return Ward

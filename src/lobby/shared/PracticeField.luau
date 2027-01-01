--!strict
-- The throwing corner as the server and every client see it: its borders, the moving bed and who can
-- be aimed at. Docs: docs/01-Desain/Lobby.md §6.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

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

local CATCH_HEIGHT = 3 -- where a thrown doll arrives, above the floor
local BED_HEIGHT = 0.8 -- aims this far above a mattress, so the feet clear its edge
local DOLL_RADIUS = 0.7
local RACK_HEIGHT = 2.2 -- its collision box is taller than the cots, to keep players off
local FLAT = Vector3.new(1, 0, 1)

local PracticeField = {}

local function parts(): any
	return workspace:WaitForChild("Lobby"):WaitForChild("Practice")
end

function PracticeField.floorY(): number
	local floor = parts().Floor :: BasePart
	return floor.Position.Y + floor.Size.Y / 2
end

function PracticeField.contains(position: Vector3): boolean
	local floor = parts().Floor :: BasePart
	local offset = position - floor.Position
	return math.abs(offset.X) <= floor.Size.X / 2 and math.abs(offset.Z) <= floor.Size.Z / 2 and math.abs(offset.Y) < 20
end

-- Nearest point inside the low fence.
function PracticeField.clamp(position: Vector3): Vector3
	local floor = parts().Floor :: BasePart
	local half = floor.Size / 2 - Vector3.new(1, 0, 1)
	local offset = position - floor.Position
	return Vector3.new(
		floor.Position.X + math.clamp(offset.X, -half.X, half.X),
		position.Y,
		floor.Position.Z + math.clamp(offset.Z, -half.Z, half.Z)
	)
end

-- The bed only moves on the clients; everybody computes it from the shared clock.
function PracticeField.bedOffset(serverTime: number): Vector3
	local numbers = Tuning.Practice
	return Vector3.new(0, 0, math.sin(serverTime / numbers.bedSeconds * 2 * math.pi) * numbers.bedTravel)
end

-- The character's root part while the player is in the corner and alive.
function PracticeField.rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root and humanoid and humanoid.Health > 0 and PracticeField.contains(root.Position) then
		return root
	end
	return nil
end

function PracticeField.people(): { Player }
	return Players:GetPlayers()
end

function PracticeField.releasePoint(root: BasePart, facing: Vector3, style: ThrowRules.Style): Vector3
	local numbers = Tuning.Throw.styles[style]
	local middle = Vector3.new(root.Position.X, PracticeField.floorY() + numbers.height, root.Position.Z)
	return PracticeField.clamp(middle + facing * numbers.ahead)
end

-- Everything `thrower` can hit with a throw that leaves the hands at `serverTime`. Players with a doll have
-- full hands.
local function targets(thrower: Player, style: ThrowRules.Style, from: Vector3, serverTime: number): { ThrowRules.Target }
	local practice = parts()
	local found: { ThrowRules.Target } = {}
	-- Where it will be depends on the flight time, and the flight time on where it will be.
	local function add(key: Instance, isFriend: boolean, place: (seconds: number) -> Vector3)
		local position = place(0)
		for _ = 1, 2 do
			position = place(ThrowRules.secondsTo(style, ((position - from) * FLAT).Magnitude))
		end
		table.insert(found, { position = position, isFriend = isFriend, key = key })
	end
	local still = practice.TargetBed :: BasePart
	add(still, false, function()
		return still.Position + Vector3.new(0, still.Size.Y / 2 + BED_HEIGHT, 0)
	end)
	local moving = practice.MovingBed.Base :: BasePart
	add(practice.MovingBed, false, function(seconds)
		return practice.MovingBed:GetAttribute("Home")
			+ PracticeField.bedOffset(serverTime + seconds)
			+ Vector3.new(0, moving.Size.Y / 2 + BED_HEIGHT, 0)
	end)
	for _, player in PracticeField.people() do
		local root = player ~= thrower and not player:GetAttribute("Holding") and PracticeField.rootOf(player)
		if root then
			add(player, true, function(seconds)
				local ahead = ThrowRules.lead(root.Position, root.AssemblyLinearVelocity, seconds)
				return Vector3.new(ahead.X, PracticeField.floorY() + CATCH_HEIGHT, ahead.Z)
			end)
		end
	end
	return found
end

-- The throw that would leave the hands at `serverTime`. The server and the preview both ask this.
function PracticeField.plan(thrower: Player, root: BasePart, facing: Vector3, style: ThrowRules.Style, serverTime: number): Plan
	local from = PracticeField.releasePoint(root, facing, style)
	local target = ThrowRules.pick(from, facing, targets(thrower, style, from, serverTime))
	local place: Vector3
	if target then
		place = target.position
	else
		local ahead = PracticeField.clamp(from + facing * Tuning.Throw.styles[style].range)
		place = Vector3.new(ahead.X, PracticeField.floorY() + DOLL_RADIUS, ahead.Z)
	end
	local seconds = ThrowRules.secondsTo(style, ((place - from) * FLAT).Magnitude)
	return { from = from, place = place, seconds = seconds, velocity = ThrowRules.aim(from, place, seconds), target = target }
end

-- What a doll can bump into, for a throw that starts at `startedAt`.
function PracticeField.world(startedAt: number): Tumble.World
	local practice = parts()
	local floor = practice.Floor :: BasePart
	local boxes: { Tumble.Box } = {}
	local rack = practice.DollRack :: BasePart
	table.insert(boxes, {
		name = "DollRack",
		cframe = CFrame.new(rack.Position.X, PracticeField.floorY() + RACK_HEIGHT / 2, rack.Position.Z),
		size = Vector3.new(rack.Size.X, RACK_HEIGHT, rack.Size.Z),
		soft = false,
	})
	for _, name in { "BlockNorth", "BlockSouth", "BlockEast", "TargetBed" } do
		local part = practice[name] :: BasePart
		table.insert(boxes, { name = name, cframe = part.CFrame, size = part.Size, soft = name == "TargetBed" })
	end
	local base = practice.MovingBed.Base :: BasePart
	table.insert(boxes, {
		name = "MovingBed",
		cframe = base.CFrame.Rotation + practice.MovingBed:GetAttribute("Home"),
		size = base.Size,
		soft = true,
		offset = function(seconds)
			return PracticeField.bedOffset(startedAt + seconds)
		end,
	})
	local half = floor.Size / 2
	return { floor = PracticeField.floorY(), low = floor.Position - half, high = floor.Position + half, boxes = boxes }
end

function PracticeField.isBed(name: string): boolean
	return name == "TargetBed" or name == "MovingBed"
end

return PracticeField

--!strict
-- The throwing corner as the server and every client see it: its borders, the moving bed and who can
-- be aimed at. Docs: docs/01-Desain/Lobby.md §6.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

local CATCH_HEIGHT = 3 -- where a thrown doll arrives, above the floor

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

function PracticeField.releasePoint(root: BasePart, facing: Vector3): Vector3
	return Vector3.new(root.Position.X, PracticeField.floorY() + Tuning.Throw.releaseHeight, root.Position.Z) + facing
end

-- Everything `thrower` can hit when throwing at `serverTime`. Players with a doll have full hands.
function PracticeField.targets(thrower: Player, serverTime: number): { ThrowRules.Target }
	local practice = parts()
	local toBed = ThrowRules.secondsTo("item", false)
	local still = practice.TargetBed :: BasePart
	local moving = practice.MovingBed.Base :: BasePart
	local found: { ThrowRules.Target } = {
		{ position = still.Position + Vector3.new(0, still.Size.Y / 2 + 0.5, 0), isFriend = false, key = still },
		{
			position = practice.MovingBed:GetAttribute("Home")
				+ PracticeField.bedOffset(serverTime + toBed)
				+ Vector3.new(0, moving.Size.Y / 2 + 0.5, 0),
			isFriend = false,
			key = practice.MovingBed,
		},
	}
	local toFriend = ThrowRules.secondsTo("item", true)
	for _, player in Players:GetPlayers() do
		local root = player ~= thrower and not player:GetAttribute("Holding") and PracticeField.rootOf(player)
		if root then
			local ahead = ThrowRules.lead(root.Position, root.AssemblyLinearVelocity, toFriend)
			table.insert(found, {
				position = Vector3.new(ahead.X, PracticeField.floorY() + CATCH_HEIGHT, ahead.Z),
				isFriend = true,
				key = player,
			})
		end
	end
	return found
end

return PracticeField

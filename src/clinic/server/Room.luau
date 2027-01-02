--!strict
-- What the server knows of the room: floor, walls and blocks that stop doctors. The models are put in by RoomView on
-- every client; until they are there, these plain blocks show where everything is.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Layout = require(ReplicatedStorage.Clinic.Layout)

local WALL_HEIGHT = 16

local Room = {}

local function part(name: string, at: Vector3, size: Vector3, color: Color3, parent: Instance): Part
	local made = Instance.new("Part")
	made.Name = name
	made.Anchored = true
	made.Position, made.Size, made.Color = at, size, color
	made.Material = Enum.Material.SmoothPlastic
	made.TopSurface = Enum.SurfaceType.Smooth
	made.Parent = parent
	return made
end

function Room.build(): Folder
	local room = Instance.new("Folder")
	room.Name = "Clinic"
	local blocks = Instance.new("Folder")
	blocks.Name = "Blocks"
	blocks.Parent = room
	local things = Instance.new("Folder")
	things.Name = "Things"
	things.Parent = room

	for _, block in Layout.blocks do
		part(block.name, block.at, block.size, block.color, blocks)
	end
	part("Floor", Vector3.new(0, -0.5, 0), Vector3.new(Layout.width, 1, Layout.depth), Color3.fromRGB(255, 244, 220), blocks)
	part("Garden", Vector3.new(0, -1.1, 0), Vector3.new(400, 1, 400), Color3.fromRGB(150, 205, 145), room)
	local x, z = Layout.width / 2 + 0.5, Layout.depth / 2 + 0.5
	for _, side in {
		{ at = Vector3.new(-x, 0, 0), size = Vector3.new(1, 0, Layout.depth + 2) },
		{ at = Vector3.new(x, 0, 0), size = Vector3.new(1, 0, Layout.depth + 2) },
		{ at = Vector3.new(0, 0, -z), size = Vector3.new(Layout.width + 2, 0, 1) },
		{ at = Vector3.new(0, 0, z), size = Vector3.new(Layout.width + 2, 0, 1) },
	} do
		local up = Vector3.new(0, WALL_HEIGHT, 0)
		part("Border", side.at + up / 2, side.size + up, Color3.new(1, 1, 1), room).Transparency = 1
	end
	local start = Instance.new("SpawnLocation")
	start.Name = "Start"
	start.Anchored, start.Neutral, start.CanCollide, start.Transparency = true, true, false, 1
	start.Duration = 0
	start.Size = Vector3.new(8, 1, 8)
	start.Position = Layout.start - Vector3.new(0, 0.5, 0)
	start.Parent = room
	room.Parent = workspace
	return room
end

return Room

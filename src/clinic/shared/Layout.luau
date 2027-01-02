--!strict
-- The clinic of level 1, put together from the room set: which model stands where, and what blocks the way.
-- x and z are studs from the middle of the room, as in docs/02-Level/L01-First-Day.md. yaw 0 = front to the camera.

export type Piece = { mesh: string, x: number, z: number, yaw: number, stretch: number }
export type Block = { name: string, at: Vector3, size: Vector3, soft: boolean, color: Color3 }

local MINT = Color3.fromRGB(191, 230, 223)
local TEAL = Color3.fromRGB(53, 160, 143)
local CREAM = Color3.fromRGB(255, 244, 220)
local GREEN = Color3.fromRGB(47, 174, 102)

local Layout = {}

Layout.width, Layout.depth = 64, 40
Layout.beds = { Vector3.new(-28, 0, -18), Vector3.new(-28, 0, -10), Vector3.new(-28, 0, -2), Vector3.new(-28, 0, 6) }
Layout.shelves = { -- where a doctor stands
	Blue = Vector3.new(14, 0, -15.2),
	Yellow = Vector3.new(17, 0, -15.2),
	Pink = Vector3.new(20, 0, -15.2),
}
Layout.door = Vector3.new(-31, 0, 14) -- patients come in here
Layout.exit = { middle = Vector3.new(27.6, 0, 2), low = Vector3.new(25.4, 0, -2.6), high = Vector3.new(31, 0, 6.6) } -- the green mat
Layout.start = Vector3.new(6, 0, 8)

local pieces: { Piece } = {}
local blocks: { Block } = {}

local function put(mesh: string, x: number, z: number, yaw: number?, stretch: number?)
	table.insert(pieces, { mesh = mesh, x = x, z = z, yaw = yaw or 0, stretch = stretch or 1 })
end

local function block(name: string, at: Vector3, size: Vector3, color: Color3, soft: boolean?)
	table.insert(blocks, { name = name, at = at, size = size, soft = soft == true, color = color })
end

local function widthOf(piece: string): number
	return if piece:match("Half$") or piece == "Door" then 4 else 8
end

-- Back wall from left to right, side walls from back to front.
local function walls(back: { string }, left: { string }, right: { string })
	put("Map_ClinicFloor", 0, 0)
	local x = -32
	for _, piece in back do
		put("Map_Clinic" .. piece, x + widthOf(piece) / 2, -20)
		x += widthOf(piece)
	end
	for _, side in { { x = -32, yaw = 90, pieces = left }, { x = 32, yaw = -90, pieces = right } } do
		local z = -20
		for _, piece in side.pieces do
			local middle = z + widthOf(piece) / 2
			put("Map_Clinic" .. piece, side.x, middle, side.yaw)
			if piece == "Door" then
				put("Map_ClinicDoor_LeafL", side.x, middle, side.yaw)
				put("Map_ClinicDoor_LeafR", side.x, middle, side.yaw)
			end
			z += widthOf(piece)
		end
	end
	for index = 0, 7 do
		put("Map_ClinicCurb", -28 + 8 * index, 20, 180)
	end
	for _, side in { -1, 1 } do
		put("Map_ClinicPost", side * 32.5, -20.5)
		put("Map_ClinicPostLow", side * 32.5, 20.5)
	end
end

-- A counter from back to front along Z. The end at the wall needs no cap.
local function counter(name: string, x: number, from: number, to: number, isAtWall: boolean)
	local first, last = if isAtWall then from else from + 1, to - 1
	local count = math.round((last - first) / 4)
	local step = (last - first) / count
	for index = 1, count do
		put("Map_ClinicCounter", x, first + step * (index - 0.5), -90, step / 4)
	end
	if not isAtWall then
		put("Map_ClinicCounterEnd", x, from + 1, 90)
	end
	put("Map_ClinicCounterEnd", x, to - 1, -90)
	block(name, Vector3.new(x, 1.43, (from + to) / 2), Vector3.new(4, 2.86, to - from), CREAM)
end

walls(
	{ "Wall", "WallWindow", "Wall", "Wall", "WallWindow", "Wall", "Wall", "WallWindow" },
	{ "SideWindow", "Side", "Side", "Side", "Door", "SideHalf" },
	{ "Side", "SideWindow", "Side", "Side", "Side" }
)
counter("CounterBack", -4, -20, -4, true)
counter("CounterFront", -4, 4, 16, false)
for index, bed in Layout.beds do
	put("Bed", bed.X, bed.Z)
	block(`Bed{index}`, Vector3.new(bed.X, 1.07, bed.Z), Vector3.new(8.6, 2.15, 4.2), MINT, true)
end
put("PotionCabinet", 17, -18)
block("Cabinet", Vector3.new(17, 1.2, -18), Vector3.new(9.8, 2.4, 3.6), TEAL)
block("CabinetBack", Vector3.new(17, 2.4, -19.5), Vector3.new(10, 4.8, 0.9), TEAL)
for _, mesh in { "ExitDoor", "ExitDoor_LeafL", "ExitDoor_LeafR" } do
	put(mesh, 30, 2, -90)
end
block("ExitDoor", Vector3.new(30.9, 3, 2), Vector3.new(1.8, 6, 9), GREEN)

put("Prop_ClinicPosters", -28, -20)
put("Prop_ClinicBoard", -12, -20)
put("Prop_ClinicClock", -4, -20)
put("Prop_ClinicGiraffe", 10, -20)
put("Prop_ClinicFan", 22.9, -20)
put("Prop_ClinicFan_Blades", 22.9, -20)
put("Prop_ClinicPlant", 29.2, -17.4)
put("Prop_ClinicPlant", 29.4, 17.4)
put("Prop_ClinicFlowers", 30.9, -8, -90)
block("PlantBack", Vector3.new(29.2, 1.5, -17.4), Vector3.new(2.4, 3, 2.4), GREEN)
block("PlantFront", Vector3.new(29.4, 1.5, 17.4), Vector3.new(2.4, 3, 2.4), GREEN)
block("Flowers", Vector3.new(30.9, 0.7, -8), Vector3.new(1.2, 1.4, 3.1), GREEN)

Layout.pieces, Layout.blocks = pieces, blocks

return Layout

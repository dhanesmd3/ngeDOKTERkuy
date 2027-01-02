--!strict
-- What a doctor wears: a color for the scrubs and a hat, put over the player's own avatar.
-- Used in the Lobby and the Hospital. Ids are saved in PlayerProfile.equipped, so never rename one.
-- Docs: docs/01-Desain/Lobby.md §7. Colors: docs/04-Seni/Art-Bible.md §3.
-- The clothes are Blender models. Until Meshes has loaded them, the same clothes are drawn with parts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Meshes = require(script.Parent.Meshes)

export type Suit = { id: string, color: Color3, cap: Color3, pattern: "Plain" | "Stripe" | "Dots" | "Ring" }

type Piece = { shape: "Box" | "Rod" | "Egg", paint: string, at: Vector3, size: Vector3, turn: CFrame, to: Vector3? }

-- "suit" and "cap" are the player's own two colors.
local PAINT: { [string]: Color3 } = {
	cream = Color3.fromHex("#FFF4DC"),
	white = Color3.fromHex("#FFFFFF"),
	steel = Color3.fromHex("#C9DDE2"),
	glass = Color3.fromHex("#BFE6FF"),
	ink = Color3.fromHex("#143B36"),
	yellow = Color3.fromHex("#FFD23F"),
}

local v = Vector3.new

-- Middle, size and turn in degrees.
local function box(paint: string, at: Vector3, size: Vector3, turn: Vector3?): Piece
	local angles = (turn or Vector3.zero) * math.rad(1)
	return { shape = "Box", paint = paint, at = at, size = size, turn = CFrame.Angles(angles.X, angles.Y, angles.Z) }
end

-- A stretched ball.
local function egg(paint: string, at: Vector3, size: Vector3, turn: Vector3?): Piece
	local piece = box(paint, at, size, turn)
	piece.shape = "Egg"
	return piece
end

-- A cylinder from one point to another. Never let it point straight to -X.
local function rod(paint: string, from: Vector3, to: Vector3, width: number): Piece
	return { shape = "Rod", paint = paint, at = from, size = Vector3.one * width, turn = CFrame.identity, to = to }
end

-- The clothes, drawn on body parts of the sizes in BODY_SIZE and stretched to the real ones. Front is -Z, the
-- wearer's right is +X. At most 60 parts for a whole outfit: 52 here and 8 for the hat with its pattern.
-- A preview script reads the tables below as text: keep one piece per line.
local BODY_SIZE: { [string]: Vector3 } = {
	Chest = v(2, 1.6, 1),
	Waist = v(2, 0.4, 1),
	Sleeve = v(1, 1.17, 1),
	Thigh = v(1, 1.22, 1),
	Shin = v(1, 1.19, 1),
	Shoe = v(1, 0.3, 1),
}
local BODY: { [string]: { Piece } } = {
	Chest = {
		box("suit", v(0, 0, 0), v(2.14, 1.74, 1.14)),
		-- V-neck with the undershirt
		box("white", v(0, 0.645, -0.57), v(0.66, 0.44, 0.08)),
		box("cap", v(0.26, 0.52, -0.59), v(0.26, 0.7, 0.14), v(0, 0, -38)),
		box("cap", v(-0.26, 0.52, -0.59), v(0.26, 0.7, 0.14), v(0, 0, 38)),
		-- chest pocket with a pen and a heart
		box("cap", v(-0.62, -0.02, -0.58), v(0.6, 0.52, 0.12)),
		rod("yellow", v(-0.82, 0.1, -0.61), v(-0.82, 0.42, -0.61), 0.13),
		rod("white", v(-0.655, 0.03, -0.62), v(-0.655, 0.03, -0.68), 0.22),
		rod("white", v(-0.485, 0.03, -0.62), v(-0.485, 0.03, -0.68), 0.22),
		box("white", v(-0.57, -0.045, -0.65), v(0.24, 0.24, 0.06), v(0, 0, 45)),
		-- name badge on a lanyard
		box("yellow", v(0, 0.16, -0.59), v(0.12, 0.3, 0.08)),
		box("white", v(0, -0.12, -0.6), v(0.36, 0.44, 0.1)),
		box("cap", v(0, -0.2, -0.62), v(0.24, 0.1, 0.1)),
		-- lower pockets
		box("cap", v(0.62, -0.6, -0.56), v(0.62, 0.36, 0.1)),
		box("cap", v(-0.62, -0.6, -0.56), v(0.62, 0.36, 0.1)),
		-- stethoscope around the neck
		rod("ink", v(0.56, -0.05, -0.64), v(0.74, 0.88, -0.58), 0.14),
		rod("ink", v(0.74, 0.88, -0.6), v(0.62, 0.88, 0.64), 0.14),
		rod("ink", v(-0.64, 0.88, 0.62), v(0.64, 0.88, 0.62), 0.14),
		rod("ink", v(-0.74, 0.88, -0.6), v(-0.62, 0.88, 0.64), 0.14),
		rod("ink", v(-0.62, 0.36, -0.64), v(-0.74, 0.88, -0.58), 0.14),
		rod("steel", v(0.55, -0.1, -0.58), v(0.55, -0.1, -0.74), 0.44),
		-- back: collar, heart and tie strings
		box("cap", v(0, 0.72, 0.57), v(1.1, 0.24, 0.12)),
		rod("white", v(-0.14, 0.2, 0.56), v(-0.14, 0.2, 0.62), 0.36),
		rod("white", v(0.14, 0.2, 0.56), v(0.14, 0.2, 0.62), 0.36),
		box("white", v(0, 0.08, 0.59), v(0.392, 0.392, 0.06), v(0, 0, 45)),
		box("cap", v(-0.13, -0.56, 0.59), v(0.12, 0.46, 0.08), v(0, 0, -24)),
		box("cap", v(0.13, -0.56, 0.59), v(0.12, 0.46, 0.08), v(0, 0, 24)),
	},
	Waist = {
		box("suit", v(0, 0, 0), v(2.18, 0.56, 1.18)),
		box("cap", v(0, -0.2, 0), v(2.24, 0.18, 1.24)),
		-- drawstring bow
		rod("cream", v(0, 0.02, -0.62), v(0.26, 0.12, -0.62), 0.13),
		rod("cream", v(0, 0.02, -0.62), v(-0.24, 0.12, -0.62), 0.13),
		rod("cream", v(0, 0.02, -0.63), v(0.13, -0.26, -0.67), 0.1),
		rod("cream", v(0, 0.02, -0.63), v(-0.13, -0.26, -0.67), 0.1),
	},
	Sleeve = {
		box("suit", v(0, 0, 0), v(1.08, 1.28, 1.08)),
		box("cap", v(0, -0.53, 0), v(1.2, 0.2, 1.2)),
	},
	-- Dark cloth around the leg and a lighter panel in front and back: that leaves a dark stripe on the side and a
	-- dark seam between the legs, which would otherwise look like a skirt.
	Thigh = {
		box("cap", v(0, 0, 0), v(1.05, 1.32, 1.06)),
		box("suit", v(0, 0, 0), v(0.86, 1.34, 1.16)),
	},
	Shin = {
		box("cap", v(0, 0.05, 0), v(1.05, 1.2, 1.06)),
		box("suit", v(0, 0.05, 0), v(0.86, 1.2, 1.16)),
		box("suit", v(0, -0.42, 0), v(1.08, 0.22, 1.26)),
	},
	-- clogs with a white round toe
	Shoe = {
		box("cap", v(0, 0.045, 0.03), v(1.09, 0.39, 1.14)),
		rod("white", v(0, -0.06, -0.38), v(0, 0.21, -0.38), 1.02),
		rod("cap", v(0, -0.15, -0.36), v(0, -0.02, -0.36), 1.12),
	},
}

-- Where the clothes go: middle and height as a share of the body part. R15 has a part for each piece of clothing;
-- on R6 the long parts carry two or three of them, so nothing is left out.
type Fit = { limb: string, cloth: string, middle: number, height: number }
local function fit(limb: string, cloth: string, middle: number, height: number): Fit
	return { limb = limb, cloth = cloth, middle = middle, height = height }
end
local FITS: { Fit } = {
	fit("UpperTorso", "Chest", 0, 1),
	fit("LowerTorso", "Waist", 0, 1),
	fit("LeftUpperArm", "Sleeve", 0, 1),
	fit("RightUpperArm", "Sleeve", 0, 1),
	fit("LeftUpperLeg", "Thigh", 0, 1),
	fit("RightUpperLeg", "Thigh", 0, 1),
	fit("LeftLowerLeg", "Shin", 0, 1),
	fit("RightLowerLeg", "Shin", 0, 1),
	fit("LeftFoot", "Shoe", 0, 1),
	fit("RightFoot", "Shoe", 0, 1),
	-- R6
	fit("Torso", "Chest", 0.1, 0.8),
	fit("Torso", "Waist", -0.4, 0.2),
	fit("Left Arm", "Sleeve", 0.2, 0.585),
	fit("Right Arm", "Sleeve", 0.2, 0.585),
	fit("Left Leg", "Thigh", 0.195, 0.61),
	fit("Right Leg", "Thigh", 0.195, 0.61),
	fit("Left Leg", "Shin", -0.1, 0.595),
	fit("Right Leg", "Shin", -0.1, 0.595),
	fit("Left Leg", "Shoe", -0.425, 0.15),
	fit("Right Leg", "Shoe", -0.425, 0.15),
}

-- Many avatars have a tall foot that is mostly ankle: the clog stays low and at the bottom.
local SHOE_STRETCH = 1.5

-- Hats, drawn on a head 1.2 wide. y = 0 is the top of the head, the face starts at -0.3.
local HEAD_WIDTH = 1.2
local HATS: { [string]: { Piece } } = {
	ScrubCap = {
		rod("suit", v(0, -0.29, 0), v(0, 0, 0), 1.68),
		-- knot and tails
		box("suit", v(0, -0.14, 0.86), v(0.28, 0.24, 0.16)),
		box("suit", v(0.13, -0.42, 0.86), v(0.17, 0.5, 0.08), v(-8, 0, 18)),
		box("suit", v(-0.13, -0.42, 0.86), v(0.17, 0.5, 0.08), v(-8, 0, -18)),
	},
	HeadMirror = {
		rod("white", v(0, -0.29, 0), v(0, -0.05, 0), 1.68),
		box("ink", v(0, 0, -0.84), v(0.24, 0.3, 0.16)),
		rod("steel", v(0, 0.14, -0.88), v(0, 0.17, -0.98), 0.82),
		rod("glass", v(0, 0.14, -0.88), v(0, 0.178, -1.01), 0.6),
	},
	TallCap = {
		rod("white", v(0, -0.29, 0), v(0, 0.04, 0), 1.68),
		-- three crossed slabs make the pleats
		box("cap", v(0, 0.45, 0), v(1.53, 1, 0.56)),
		box("cap", v(0, 0.45, 0), v(1.53, 1, 0.56), v(0, 60, 0)),
		box("cap", v(0, 0.45, 0), v(1.53, 1, 0.56), v(0, 120, 0)),
	},
}
-- The round top of each hat.
local DOMES: { [string]: Piece } = {
	ScrubCap = egg("cap", v(0, 0, 0), v(1.62, 0.88, 1.62)),
	HeadMirror = egg("cap", v(0, 0, 0), v(1.62, 0.88, 1.62)),
	TallCap = egg("cap", v(0, 1, 0), v(1.98, 0.95, 1.98)),
}
-- Drawn on a ball 1 wide and stretched to the dome.
local PATTERNS: { [string]: { Piece } } = {
	Plain = {
	},
	Stripe = {
		egg("cream", v(0, 0, 0), v(0.52, 1.13, 1.05)),
	},
	Dots = {
		egg("cream", v(0, 0.43, 0.25), v(0.32, 0.16, 0.32), v(17, 0, 0)),
		egg("cream", v(0.2165, 0.43, -0.125), v(0.32, 0.16, 0.32), v(-8.5, 0, -15)),
		egg("cream", v(-0.2165, 0.43, -0.125), v(0.32, 0.16, 0.32), v(-8.5, 0, 15)),
	},
	-- A cap-colored ball covers the middle of the cream one: only a ring stays visible.
	Ring = {
		egg("cream", v(0, 0, 0), v(0.92, 1.1, 0.92)),
		egg("cap", v(0, 0, 0), v(0.77, 1.16, 0.77)),
	},
}

-- The models. `middle` is the middle of the body part in the model's own space; hats start at the top of the head.
-- Imported models look to -Z, like characters. Left and right limbs share one symmetric model.
type Model3D = { mesh: string, tinted: boolean }
type Cloth = { middle: Vector3, models: { Model3D } }
local function tinted(mesh: string): Model3D
	return { mesh = mesh, tinted = true }
end
local function fixed(mesh: string): Model3D
	return { mesh = mesh, tinted = false }
end
local SUIT_MODELS: { [string]: Cloth } = {
	Chest = { middle = v(0, 0, 0), models = { tinted("Wear_DoctorSuit"), fixed("Wear_DoctorSuit_Details") } },
	Waist = { middle = v(0, -1, 0), models = { tinted("Wear_DoctorSuit_Waist"), fixed("Wear_DoctorSuit_Bow") } },
	Sleeve = { middle = v(-1.5, 0.169, 0), models = { tinted("Wear_DoctorSuit_Sleeve") } },
	Thigh = { middle = v(-0.5, -1.52, 0), models = { tinted("Wear_DoctorSuit_Thigh") } },
	Shin = { middle = v(-0.5, -2.17, 0), models = { tinted("Wear_DoctorSuit_Shin") } },
	Shoe = { middle = v(-0.5, -2.76, 0), models = { tinted("Wear_DoctorSuit_Shoe"), fixed("Wear_DoctorSuit_Toe") } },
}
local HAT_MODELS: { [string]: { Model3D } } = {
	ScrubCap = { tinted("Wear_ScrubCap") },
	HeadMirror = { tinted("Wear_HeadMirror"), fixed("Wear_HeadMirror_Details") },
	TallCap = { tinted("Wear_TallCap"), fixed("Wear_TallCap_Details") },
}

local Outfits = {}

-- The pattern on top of the hat tells the colors apart without seeing color.
Outfits.suits = {
	{ id = "Blue", color = Color3.fromHex("#4D7CFF"), cap = Color3.fromHex("#2F55C9"), pattern = "Plain" },
	{ id = "Orange", color = Color3.fromHex("#FF8A1C"), cap = Color3.fromHex("#C85F00"), pattern = "Stripe" },
	{ id = "Pink", color = Color3.fromHex("#E84393"), cap = Color3.fromHex("#A81E63"), pattern = "Dots" },
	{ id = "Purple", color = Color3.fromHex("#9A62D8"), cap = Color3.fromHex("#6D3FA8"), pattern = "Ring" },
} :: { Suit }
Outfits.hats = { "ScrubCap", "HeadMirror", "TallCap" }

function Outfits.suit(id: unknown): Suit?
	for _, suit in Outfits.suits do
		if suit.id == id then
			return suit
		end
	end
	return nil
end

function Outfits.isValid(slot: string, id: unknown): boolean
	if slot == "Suit" then
		return Outfits.suit(id) ~= nil
	end
	return slot == "Hat" and table.find(Outfits.hats, id :: any) ~= nil
end

-- For players who never chose: spread over the four colors.
function Outfits.default(userId: number): { Suit: string, Hat: string }
	return { Suit = Outfits.suits[userId % #Outfits.suits + 1].id, Hat = Outfits.hats[1] }
end

local function join(outfit: Model, to: BasePart, part: BasePart, at: CFrame)
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Anchored = false
	part.Massless = true
	part.CastShadow = false
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = to, part
	weld.C0 = at
	weld.Parent = part
	part.Parent = outfit
end

local function attachModel(outfit: Model, to: BasePart, model: Model3D, middle: Vector3, origin: Vector3, scale: Vector3, suit: Suit)
	local asset = Assets.meshes[model.mesh]
	local part = Meshes.copy(model.mesh)
	part.Size = asset.size * scale
	part.Color = if model.tinted then suit.color else Color3.new(1, 1, 1)
	join(outfit, to, part, CFrame.new(origin + (asset.offset - middle) * scale))
end

-- All or nothing: a suit with one sleeve missing is worse than the drawn one.
local function allLoaded(models: { Model3D }): boolean
	for _, model in models do
		if not Meshes.has(model.mesh) then
			return false
		end
	end
	return true
end

local function suitLoaded(): boolean
	for _, cloth in SUIT_MODELS do
		if not allLoaded(cloth.models) then
			return false
		end
	end
	return true
end

-- Puts one piece on a body part. `origin` is the piece's zero point in that part, `scale` stretches the drawing.
local function attach(outfit: Model, to: BasePart, piece: Piece, origin: Vector3, scale: Vector3, suit: Suit)
	local at = piece.at * scale
	local turn = piece.turn
	local size: Vector3
	if piece.to then
		local way = piece.to * scale - at
		local width = piece.size.X * math.min(scale.X, scale.Y, scale.Z)
		size = Vector3.new(way.Magnitude, width, width)
		at += way / 2
		turn = CFrame.fromRotationBetweenVectors(Vector3.xAxis, way.Unit)
	else
		size = piece.size
			* Vector3.new(
				(turn.XVector * scale).Magnitude,
				(turn.YVector * scale).Magnitude,
				(turn.ZVector * scale).Magnitude
			)
	end
	local part = Instance.new("Part")
	part.Name = to.Name
	part.Shape = if piece.shape == "Rod" then Enum.PartType.Cylinder else Enum.PartType.Block
	part.Size = size
	part.Color = if piece.paint == "suit"
		then suit.color
		elseif piece.paint == "cap" then suit.cap
		else PAINT[piece.paint]
	part.Material = Enum.Material.SmoothPlastic
	if piece.shape == "Egg" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	end
	join(outfit, to, part, turn + (origin + at))
end

local function addHat(outfit: Model, head: BasePart, suit: Suit, hat: string)
	local socket = head:FindFirstChild("HatAttachment") :: Attachment?
	local top = Vector3.new(0, if socket then socket.Position.Y else head.Size.Y / 2, 0)
	-- An R6 head is a part 2 wide that only shows a mesh of 1.25.
	local width = math.max(head.Size.Z, math.min(head.Size.X, head.Size.Z * 1.25))
	local scale = Vector3.one * (width / HEAD_WIDTH)
	local models = table.clone(HAT_MODELS[hat])
	if suit.pattern ~= "Plain" then
		table.insert(models, fixed(`Wear_{hat}_{suit.pattern}`))
	end
	if allLoaded(models) then
		for _, model in models do
			attachModel(outfit, head, model, Vector3.zero, top, scale, suit)
		end
		return
	end
	local dome = DOMES[hat]
	attach(outfit, head, dome, top, scale, suit)
	for _, piece in HATS[hat] do
		attach(outfit, head, piece, top, scale, suit)
	end
	for _, piece in PATTERNS[suit.pattern] do
		attach(outfit, head, piece, top + dome.at * scale, dome.size * scale, suit)
	end
end

-- Server. Replaces what the character wore before. Wrong ids are a mistake of the caller.
function Outfits.wear(character: Model, suitId: string, hat: string)
	local suit = Outfits.suit(suitId)
	assert(suit and Outfits.isValid("Hat", hat), `unknown outfit {suitId} {hat}`)
	local old = character:FindFirstChild("DoctorOutfit")
	if old then
		old:Destroy()
	end
	local outfit = Instance.new("Model")
	outfit.Name = "DoctorOutfit"

	local withModels = suitLoaded()
	for _, place in FITS do
		local limb = character:FindFirstChild(place.limb)
		if limb and limb:IsA("BasePart") then
			local origin = Vector3.new(0, limb.Size.Y * place.middle, 0)
			local scale = limb.Size * Vector3.new(1, place.height, 1) / BODY_SIZE[place.cloth]
			if place.cloth == "Shoe" and scale.Y > SHOE_STRETCH then
				origin -= Vector3.new(0, (scale.Y - SHOE_STRETCH) * BODY_SIZE.Shoe.Y / 2, 0)
				scale = Vector3.new(scale.X, SHOE_STRETCH, scale.Z)
			end
			if withModels then
				local cloth = SUIT_MODELS[place.cloth]
				for _, model in cloth.models do
					attachModel(outfit, limb, model, cloth.middle, origin, scale, suit)
				end
			else
				for _, piece in BODY[place.cloth] do
					attach(outfit, limb, piece, origin, scale, suit)
				end
			end
		end
	end
	local head = character:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		addHat(outfit, head, suit, hat)
	end
	-- Two hats on one head look broken, so the avatar's own hat is hidden.
	for _, accessory in character:GetChildren() do
		if accessory:IsA("Accessory") and accessory.AccessoryType == Enum.AccessoryType.Hat then
			local handle = accessory:FindFirstChild("Handle")
			if handle and handle:IsA("BasePart") then
				handle.Transparency = 1
			end
		end
	end
	outfit.Parent = character
end

return Outfits

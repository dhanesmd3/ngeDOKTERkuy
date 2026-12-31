--!strict
-- What a doctor wears: a color for the scrubs and a hat, put over the player's own avatar.
-- Used in the Lobby and the Hospital. Ids are saved in PlayerProfile.equipped, so never rename one.
-- Docs: docs/01-Desain/Lobby.md §7. Colors: docs/04-Seni/Art-Bible.md §3.

export type Suit = { id: string, color: Color3, cap: Color3, pattern: "Plain" | "Stripe" | "Dots" | "Cross" }

local WHITE = Color3.fromHex("#FFF4DC")
local STEEL = Color3.fromHex("#C9DDE2")
local GLASS = Color3.fromHex("#BFE6FF")

local COVER = 0.14 -- the scrubs are this much bigger than the body part below
local CAP_WIDTH = 1.3 -- times the head
local COVERED = {
	"UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm",
	"LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
	"Torso", "Left Leg", "Right Leg", -- R6
}

local Outfits = {}

-- The pattern on top of the hat tells the colors apart without seeing color.
Outfits.suits = {
	{ id = "Blue", color = Color3.fromHex("#4D7CFF"), cap = Color3.fromHex("#2F55C9"), pattern = "Plain" },
	{ id = "Orange", color = Color3.fromHex("#FF8A1C"), cap = Color3.fromHex("#C85F00"), pattern = "Stripe" },
	{ id = "Pink", color = Color3.fromHex("#E84393"), cap = Color3.fromHex("#A81E63"), pattern = "Dots" },
	{ id = "Purple", color = Color3.fromHex("#9A62D8"), cap = Color3.fromHex("#6D3FA8"), pattern = "Cross" },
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

local function attach(outfit: Model, to: BasePart, offset: CFrame, size: Vector3, color: Color3, shape: Enum.PartType?)
	local part = Instance.new("Part")
	part.Name = to.Name
	part.Shape = shape or Enum.PartType.Block
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.Massless = true
	part.CastShadow = false
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = to, part
	weld.C0 = offset
	weld.Parent = part
	part.Parent = outfit
end

local function addHat(outfit: Model, head: BasePart, suit: Suit, hat: string)
	local socket = head:FindFirstChild("HatAttachment") :: Attachment?
	local top = if socket then socket.Position.Y else head.Size.Y / 2
	local width = math.max(head.Size.X, head.Size.Z) * CAP_WIDTH
	-- A cylinder lies along X, so it is turned upright. `y` is the bottom.
	local function disc(y: number, height: number, across: number, color: Color3, x: number?, z: number?)
		local at = CFrame.new(x or 0, top + y + height / 2, z or 0) * CFrame.Angles(0, 0, math.rad(90))
		attach(outfit, head, at, Vector3.new(height, across, across), color, Enum.PartType.Cylinder)
	end

	local height = if hat == "TallCap" then 1.5 else 0.6
	disc(-0.25, 0.3, width * 1.04, WHITE)
	disc(-0.05, height, width, suit.cap)
	if hat == "TallCap" then
		disc(height - 0.15, 0.3, width * 1.15, suit.cap)
	elseif hat == "HeadMirror" then
		local front = CFrame.new(0, top + 0.25, -width / 2 - 0.12) * CFrame.Angles(0, math.rad(90), 0)
		attach(outfit, head, front, Vector3.new(0.12, 0.85, 0.85), STEEL, Enum.PartType.Cylinder)
		attach(outfit, head, front * CFrame.new(0.04, 0, 0), Vector3.new(0.14, 0.6, 0.6), GLASS, Enum.PartType.Cylinder)
	end

	local roof = height - 0.03 + (if hat == "TallCap" then 0.15 else 0)
	local bar = CFrame.new(0, top + roof, 0)
	local barSize = Vector3.new(width * 0.2, 0.1, width * 0.9)
	if suit.pattern == "Stripe" then
		attach(outfit, head, bar, barSize, WHITE)
	elseif suit.pattern == "Cross" then
		attach(outfit, head, bar * CFrame.Angles(0, math.rad(45), 0), barSize, WHITE)
		attach(outfit, head, bar * CFrame.Angles(0, math.rad(-45), 0), barSize, WHITE)
	elseif suit.pattern == "Dots" then
		for index = 0, 2 do
			local turn = math.rad(index * 120)
			disc(roof - 0.05, 0.1, width * 0.28, WHITE, math.sin(turn) * width * 0.26, math.cos(turn) * width * 0.26)
		end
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

	for _, name in COVERED do
		local limb = character:FindFirstChild(name)
		if limb and limb:IsA("BasePart") then
			attach(outfit, limb, CFrame.new(), limb.Size + Vector3.one * COVER, suit.color)
		end
	end
	local chest = (character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")) :: BasePart?
	if chest then
		local front = -(chest.Size.Z + COVER) / 2
		local size = chest.Size
		attach(outfit, chest, CFrame.new(0, size.Y / 2 - 0.12, front), Vector3.new(size.X * 0.5, 0.25, 0.1), WHITE)
		attach(outfit, chest, CFrame.new(-size.X / 4, size.Y * 0.08, front), Vector3.new(0.5, 0.5, 0.1), WHITE)
		attach(outfit, chest, CFrame.new(-size.X / 4, size.Y * 0.08 + 0.2, front), Vector3.new(0.5, 0.1, 0.14), suit.cap)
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

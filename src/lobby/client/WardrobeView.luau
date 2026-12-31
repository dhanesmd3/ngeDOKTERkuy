--!strict
-- Pick a color and a hat: opens while the player stands on the round stage, closes when they step off.
-- The mirror behind it shows the result. Docs: docs/01-Desain/Lobby.md §7.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UI = ReplicatedStorage.SharedClient.UI
local Card = require(UI.Card)
local Icon = require(UI.Icon)
local Net = require(ReplicatedStorage.Shared.Net)
local Outfits = require(ReplicatedStorage.SharedClient.Outfits)
local Scale = require(UI.Scale)
local Style = require(UI.Style)
local Text = require(UI.Text)

Text.register({
	["wardrobe.title"] = "Pick your scrubs",
	["wardrobe.suit.Blue"] = "Blue",
	["wardrobe.suit.Orange"] = "Orange",
	["wardrobe.suit.Pink"] = "Pink",
	["wardrobe.suit.Purple"] = "Purple",
	["wardrobe.hat.ScrubCap"] = "Scrub cap",
	["wardrobe.hat.HeadMirror"] = "Mirror cap",
	["wardrobe.hat.TallCap"] = "Tall cap",
})

local WIDTH = 620
local TILE_HEIGHT = 52
local CHECK = 22

local WardrobeView = {}

local me = Players.LocalPlayer

type Tile = { id: string, slot: string, select: (on: boolean) -> () }

local function newTile(parent: Instance, slot: string, id: string, count: number, color: Color3): Tile
	local button = Instance.new("TextButton")
	button.Name = id
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	Style.round(button, Style.corner.button)
	local stroke = Style.outline(button, Style.color.ink, 0)
	local content = Instance.new("Frame")
	content.BackgroundTransparency = 1
	content.AnchorPoint = Vector2.new(0.5, 0.5)
	content.Position = UDim2.fromScale(0.5, 0.5)
	content.AutomaticSize = Enum.AutomaticSize.XY
	content.Parent = button
	Style.list(content, Enum.FillDirection.Horizontal, Style.space.xs)
	local check = Icon.new(content, "check", CHECK, Style.color.ink)
	Text.new(content, `wardrobe.{slot:lower()}.{id}`, "Body", { LayoutOrder = 2 })
	button.Activated:Connect(function()
		Net.get("Equip"):FireServer({ slot = slot, itemId = id })
	end)
	button.Parent = parent
	Scale.watch(button, function(scale)
		local height = math.max(TILE_HEIGHT, Scale.atLeast(Style.minTouch, scale), Scale.textSize("Body", scale) + 16)
		button.Size = UDim2.new(1 / count, -math.ceil(Style.space.s * (count - 1) / count), 0, height)
	end)
	return {
		id = id,
		slot = slot,
		select = function(on: boolean)
			check.root.Visible = on
			stroke.Thickness = if on then 4 else 0
			stroke.Enabled = on
		end,
	}
end

local function build(): ScreenGui
	local gui = Scale.screen("Wardrobe", 20)
	local panel = Card.new(gui, {
		kind = "Panel",
		size = UDim2.fromOffset(WIDTH, 0),
		anchor = Vector2.new(0.5, 0),
	})
	Scale.apply(panel.root)
	panel.root.AutomaticSize = Enum.AutomaticSize.Y
	panel.face.Size = UDim2.fromScale(1, 0)
	panel.face.AutomaticSize = Enum.AutomaticSize.Y
	local edge = Instance.new("UIPadding") -- keeps the bottom edge visible while the panel grows
	edge.PaddingBottom = UDim.new(0, Style.edgeDepth)
	edge.Parent = panel.root
	Style.pad(panel.face, Style.space.l, Style.space.m)
	Style.list(panel.face, Enum.FillDirection.Vertical, Style.space.m).HorizontalAlignment = Enum.HorizontalAlignment.Center
	local title = Text.new(panel.face, "wardrobe.title", "Number")

	local tiles: { Tile } = {}
	local function row(order: number): Frame
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.LayoutOrder = order
		frame.Size = UDim2.fromScale(1, 0)
		frame.AutomaticSize = Enum.AutomaticSize.Y
		Style.list(frame, Enum.FillDirection.Horizontal, Style.space.s)
		frame.Parent = panel.face
		return frame
	end
	local suits = row(1)
	for _, suit in Outfits.suits do
		table.insert(tiles, newTile(suits, "Suit", suit.id, #Outfits.suits, suit.color:Lerp(Style.color.paper, 0.45)))
	end
	local hats = row(2)
	for _, hat in Outfits.hats do
		table.insert(tiles, newTile(hats, "Hat", hat, #Outfits.hats, Style.color.secondary))
	end

	local function show()
		for _, tile in tiles do
			tile.select(me:GetAttribute(tile.slot) == tile.id)
		end
	end
	local changed = me.AttributeChanged:Connect(show)
	show()

	-- Beside Roblox's own buttons, as high as possible: on a phone the character must stay visible.
	local function fit()
		local scale, topbar = Scale.current().factor, GuiService.TopbarInset
		title.Visible = not Scale.current().isPhone
		panel.root.Size = UDim2.fromOffset(math.min(WIDTH, (topbar.Width - 2 * Style.space.m) / scale), 0)
		panel.root.Position =
			UDim2.fromOffset(topbar.Min.X + topbar.Width / 2 - gui.AbsolutePosition.X, Style.space.s + Style.panelStroke)
	end
	Scale.watch(panel.root, fit)
	local topbarChanged = GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
	gui.Destroying:Once(function()
		changed:Disconnect()
		topbarChanged:Disconnect()
	end)
	return gui
end

-- A copy of the character, seen from the front.
local function buildMirror(glass: BasePart): SurfaceGui
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Mirror"
	gui.Adornee = glass
	gui.Face = Enum.NormalId.Left -- toward the stage
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.ResetOnSpawn = false
	local view = Instance.new("ViewportFrame")
	view.BackgroundTransparency = 1
	view.Size = UDim2.fromScale(1, 1)
	view.Ambient = Color3.new(0.8, 0.8, 0.8)
	view.LightColor = Color3.new(1, 1, 1)
	view.Parent = gui
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.Parent = view
	view.CurrentCamera = camera

	local copy: Model? = nil
	local function draw()
		local character = me.Character
		if copy then
			copy:Destroy()
			copy = nil
		end
		if not character then
			return
		end
		character.Archivable = true
		local clone = character:Clone()
		clone:PivotTo(CFrame.new())
		clone.Parent = view
		copy = clone
		camera.CFrame = CFrame.lookAt(Vector3.new(0, 0.6, -10), Vector3.new(0, 0.4, 0))
	end
	-- The server changes the outfit just after the attribute.
	local connection = me.Character and me.Character.ChildAdded:Connect(function(child)
		if child.Name == "DoctorOutfit" then
			task.wait()
			draw()
		end
	end)
	gui.Destroying:Once(function()
		if connection then
			connection:Disconnect()
		end
	end)
	draw()
	gui.Parent = me:WaitForChild("PlayerGui")
	return gui
end

-- `onChange` hears when the panel opens and closes.
function WardrobeView.start(onChange: (open: boolean) -> ())
	local corner: any = workspace:WaitForChild("Lobby"):WaitForChild("Wardrobe")
	local stage, glass = corner:WaitForChild("Stage") :: BasePart, corner:WaitForChild("MirrorGlass") :: BasePart
	local open: { ScreenGui | SurfaceGui }? = nil
	RunService.Heartbeat:Connect(function()
		local character = me.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		local on = root ~= nil and ((root.Position - stage.Position) * Vector3.new(1, 0, 1)).Magnitude <= stage.Size.Z / 2
		if on == (open ~= nil) then
			return
		end
		if open then
			for _, gui in open do
				gui:Destroy()
			end
			open = nil
		else
			open = { build(), buildMirror(glass) }
		end
		onChange(on)
	end)
end

return WardrobeView

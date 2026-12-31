--!strict
-- Icons by name. Uses the uploaded image from Assets.images when there is one, else a text glyph,
-- so screens can be built before any art is uploaded.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Assets)
local Style = require("./Style")

export type Name =
	"star" | "check" | "close" | "lock" | "clock" | "alert" | "moon" | "bolt"
	| "clipboard" | "coin" | "gear" | "hand" | "crown" | "cloud" | "info"
export type Icon = { root: Frame, set: (name: Name, color: Color3?) -> () }

local GLYPHS: { [string]: string } = {
	star = "★",
	check = "✓", -- not the heavy one: that is a colored emoji and ignores the text color
	close = "X",
	lock = "🔒",
	clock = "⏰",
	alert = "!",
	moon = "🌙",
	bolt = "⚡",
	clipboard = "📋",
	coin = "💰",
	gear = "⚙",
	hand = "✋",
	crown = "👑",
	cloud = "☁",
	info = "i",
}

-- These glyphs are drawn small inside their line, so they are enlarged to fill the square.
local ZOOM: { [string]: number } = { star = 1.8, check = 1.8, cloud = 1.4 }

local Icon = {}
Icon.glyphs = GLYPHS

-- Always square. `size` is in the units of the parent.
function Icon.new(parent: Instance, name: Name, size: number, color: Color3?): Icon
	local root = Instance.new("Frame")
	root.Name = "Icon"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(size, size)

	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.ScaleType = Enum.ScaleType.Fit
	image.Parent = root

	local glyph = Instance.new("TextLabel")
	glyph.BackgroundTransparency = 1
	glyph.AnchorPoint = Vector2.new(0.5, 0.5)
	glyph.Position = UDim2.fromScale(0.5, 0.5)
	glyph.Font = Enum.Font.FredokaOne
	glyph.TextScaled = true
	glyph.Parent = root

	local function set(newName: Name, newColor: Color3?)
		assert(GLYPHS[newName], `unknown icon "{newName}"`)
		local id = Assets.images[newName]
		image.Visible = id ~= nil
		glyph.Visible = id == nil
		image.Image = id or ""
		glyph.Text = GLYPHS[newName]
		local zoom = ZOOM[newName] or 1
		glyph.Size = UDim2.fromScale(zoom, zoom)
		image.ImageColor3 = newColor or Style.color.ink
		glyph.TextColor3 = newColor or Style.color.ink
	end
	set(name, color)
	root.Parent = parent
	return { root = root, set = set }
end

return Icon

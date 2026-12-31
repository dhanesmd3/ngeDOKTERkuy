--!strict
-- Visual tokens of the "Toy Clinic" look. The only file that may contain UI hex colors.
-- Docs: docs/04-Seni/UI.md §2 and docs/04-Seni/Art-Bible.md §3.

export type TextRole = "Shout" | "Title" | "Number" | "Button" | "Body" | "Small"
export type TextStyle = { font: Enum.Font, phone: number, desktop: number }
export type Tone = "Info" | "Good" | "Bad"

local Style = {}

Style.color = {
	ink = Color3.fromHex("#143B36"), -- text and outlines
	paper = Color3.fromHex("#FFFFFF"),
	edge = Color3.fromHex("#B5CBC7"),
	primary = Color3.fromHex("#FFD23F"), -- one yellow button per screen
	primaryEdge = Color3.fromHex("#C99700"),
	secondary = Color3.fromHex("#BFE6DF"),
	secondaryEdge = Color3.fromHex("#6FB0A5"),
	disabled = Color3.fromHex("#E4EBE9"),
	disabledEdge = Color3.fromHex("#C3CFCC"),
	disabledText = Color3.fromHex("#5C706C"),
	hud = Color3.fromHex("#0F4A42"), -- dark background for white text
	good = Color3.fromHex("#2FAE66"),
	warn = Color3.fromHex("#FFD23F"),
	sleep = Color3.fromHex("#9A62D8"),
	outbreak = Color3.fromHex("#9BD84A"),
	danger = Color3.fromHex("#E3342F"), -- danger and alarms only
}

Style.corner = { panel = 22, card = 12, button = 14 }
Style.space = { xs = 4, s = 8, m = 12, l = 16, xl = 24 }
Style.panelStroke = 4
Style.focusStroke = 4
Style.edgeDepth = 5
Style.pressDepth = 4
Style.minTouch = 48 -- real screen points, never scaled down
Style.animSeconds = 0.15 -- 0.25 is the limit for any UI animation

-- Sizes are real screen points. Scale.luau picks the column.
Style.text = {
	Shout = { font = Enum.Font.LuckiestGuy, phone = 34, desktop = 56 },
	Title = { font = Enum.Font.LuckiestGuy, phone = 28, desktop = 44 },
	Number = { font = Enum.Font.LuckiestGuy, phone = 26, desktop = 34 },
	Button = { font = Enum.Font.FredokaOne, phone = 18, desktop = 20 },
	Body = { font = Enum.Font.FredokaOne, phone = 16, desktop = 18 },
	Small = { font = Enum.Font.FredokaOne, phone = 13, desktop = 14 },
} :: { [TextRole]: TextStyle }

function Style.round(object: GuiObject, radius: number?): UICorner
	local corner = Instance.new("UICorner")
	corner.CornerRadius = if radius then UDim.new(0, radius) else UDim.new(0.5, 0)
	corner.Parent = object
	return corner
end

function Style.outline(object: GuiObject, color: Color3, thickness: number): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color
	stroke.Thickness = thickness
	stroke.Parent = object
	return stroke
end

function Style.pad(object: GuiObject, x: number, y: number)
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft, padding.PaddingRight = UDim.new(0, x), UDim.new(0, x)
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, y), UDim.new(0, y)
	padding.Parent = object
end

function Style.list(object: GuiObject, direction: Enum.FillDirection, gap: number): UIListLayout
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = direction
	layout.Padding = UDim.new(0, gap)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = if direction == Enum.FillDirection.Horizontal
		then Enum.VerticalAlignment.Center
		else Enum.VerticalAlignment.Top
	layout.Parent = object
	return layout
end

return Style

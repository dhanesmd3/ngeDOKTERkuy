--!strict
-- Big alert in the upper third: one to three words and an icon. A new one replaces the old one.

local TweenService = game:GetService("TweenService")

local Icon = require("./Icon")
local Scale = require("./Scale")
local Style = require("./Style")
local Text = require("./Text")

-- Warn: something is coming, no frame. Danger: red frame, only for the cases in UI.md §5.
-- Outbreak: green frame.
export type Kind = "Warn" | "Danger" | "Outbreak"

local MAX_SECONDS = 1.5
local LOOK: { [Kind]: { icon: Icon.Name, color: Color3, frame: boolean } } = {
	Warn = { icon = "alert", color = Style.color.warn, frame = false },
	Danger = { icon = "alert", color = Style.color.danger, frame = true },
	Outbreak = { icon = "cloud", color = Style.color.outbreak, frame = true },
}

local Shout = {}

local current: { ScreenGui } = {}

local function clear()
	for _, gui in current do
		gui:Destroy()
	end
	current = {}
end

function Shout.show(content: Text.Content, kind: Kind, icon: Icon.Name?)
	clear()
	local look = LOOK[kind]
	local gui = Scale.screen("Shout", 100)
	local mine = { gui }

	if look.frame then
		local frameGui = Scale.screen("ShoutFrame", 99, true)
		table.insert(mine, frameGui)
		local frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Position = UDim2.fromOffset(6, 6)
		frame.Size = UDim2.new(1, -12, 1, -12)
		Style.outline(frame, look.color, 12)
		frame.Parent = frameGui
	end
	current = mine

	local column = Instance.new("Frame")
	column.BackgroundTransparency = 1
	column.AnchorPoint = Vector2.new(0.5, 0.5)
	column.Position = UDim2.fromScale(0.5, 0.2)
	column.AutomaticSize = Enum.AutomaticSize.XY
	Style.list(column, Enum.FillDirection.Vertical, Style.space.xs).HorizontalAlignment =
		Enum.HorizontalAlignment.Center

	local badge = Instance.new("Frame")
	badge.BackgroundColor3 = look.color
	badge.BorderSizePixel = 0
	badge.Size = UDim2.fromOffset(52, 52)
	Style.round(badge)
	Style.outline(badge, Style.color.ink, 3)
	badge.Parent = column
	local symbol = Icon.new(badge, icon or look.icon, 36, if kind == "Danger" then Style.color.paper else Style.color.ink)
	symbol.root.AnchorPoint = Vector2.new(0.5, 0.5)
	symbol.root.Position = UDim2.fromScale(0.5, 0.5)

	local label = Text.new(column, content, "Shout", { LayoutOrder = 2, TextColor3 = Style.color.paper })
	local outline = Style.outline(label, Style.color.ink, 4)
	outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	column.Parent = gui

	local pop = Instance.new("UIScale")
	pop.Scale = 0.8
	pop.Parent = badge
	TweenService:Create(pop, TweenInfo.new(Style.animSeconds, Enum.EasingStyle.Back), { Scale = 1 }):Play()

	task.delay(MAX_SECONDS, function()
		if current == mine then
			clear()
		end
	end)
end

return Shout

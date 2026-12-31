--!strict
-- Short message at the bottom. One at a time; two more may wait, older ones are dropped.

local Icon = require("./Icon")
local Scale = require("./Scale")
local Style = require("./Style")
local Text = require("./Text")

local SECONDS = 2
local MAX_WAITING = 2
local ICONS: { [Style.Tone]: Icon.Name } = { Info = "info", Good = "check", Bad = "alert" }

local Toast = {}

local waiting: { { content: Text.Content, tone: Style.Tone } } = {}
local running = false

local function present(gui: ScreenGui, content: Text.Content, tone: Style.Tone)
	local pill = Instance.new("Frame")
	pill.Name = "Toast"
	pill.BackgroundColor3 = Style.color.hud
	pill.BorderSizePixel = 0
	pill.AnchorPoint = Vector2.new(0.5, 1)
	pill.Position = UDim2.new(0.5, 0, 1, -Style.space.xl)
	pill.AutomaticSize = Enum.AutomaticSize.XY
	Style.round(pill, Style.corner.button)
	Style.pad(pill, Style.space.l, Style.space.m)
	Style.list(pill, Enum.FillDirection.Horizontal, Style.space.s)
	Icon.new(pill, ICONS[tone], 24, if tone == "Bad" then Style.color.warn else Style.color.paper)
	local label = Text.new(pill, content, "Body", {
		LayoutOrder = 2,
		TextColor3 = Style.color.paper,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local limit = Instance.new("UISizeConstraint") -- stays clear of the thumb buttons
	limit.MaxSize = Vector2.new(workspace.CurrentCamera.ViewportSize.X * 0.5, math.huge)
	limit.Parent = label
	pill.Parent = gui
	task.wait(SECONDS)
	pill:Destroy()
end

function Toast.show(content: Text.Content, tone: Style.Tone?)
	if #waiting >= MAX_WAITING then
		table.remove(waiting, 1)
	end
	table.insert(waiting, { content = content, tone = tone or "Info" })
	if running then
		return
	end
	running = true
	task.spawn(function()
		local gui = Scale.screen("Toasts", 200)
		while #waiting > 0 do
			local message = table.remove(waiting, 1) :: any
			present(gui, message.content, message.tone)
		end
		gui:Destroy()
		running = false
	end)
end

return Toast

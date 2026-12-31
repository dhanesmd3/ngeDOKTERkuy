--!strict
-- Full screen while the server sends this player to the Hospital: level, one tip, a little ambulance.
-- Follows the Departing attribute of the player. Docs: docs/04-Seni/UI.md §9.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")

local UI = ReplicatedStorage.SharedClient.UI
local Button = require(UI.Button)
local Icon = require(UI.Icon)
local LevelText = require(script.Parent.LevelText)
local Net = require(ReplicatedStorage.Shared.Net)
local Scale = require(UI.Scale)
local Style = require(UI.Style)
local Text = require(UI.Text)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

Text.register({
	["travel.going"] = "Off to the Hospital!",
	["travel.back"] = "Back to pad",
	["travel.retry"] = "Ambulance won't start. Trying again...",
	["travel.catching_up"] = "Catching up with your party...",
	["travel.left_behind"] = "Your party started without you",
	["travel.no_pad"] = "All pads are taken. Try again in a moment!",
	["travel.tip.throw"] = "Too far to walk? Throw it to a friend!",
	["travel.tip.talk"] = "Say what you are doing. Two doctors, one bed is a mess!",
	["travel.tip.clock"] = "Look for the patient who has waited the longest",
})

local TIPS: { { icon: Icon.Name, key: string } } = {
	{ icon = "hand", key = "travel.tip.throw" },
	{ icon = "info", key = "travel.tip.talk" },
	{ icon = "clock", key = "travel.tip.clock" },
}
local ORDER = 150 -- above windows, below toasts
local DRIVE_SECONDS = 4

local WaitScreen = {}

local function block(parent: Instance, x: number, y: number, width: number, height: number, color: Color3, corner: number?): Frame
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	frame.Position = UDim2.fromOffset(x, y)
	frame.Size = UDim2.fromOffset(width, height)
	Style.round(frame, corner)
	frame.Parent = parent
	return frame
end

-- 96 x 60, drives to the right.
local function newAmbulance(parent: Instance): Frame
	local root = Instance.new("Frame")
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(96, 60)
	block(root, 12, 0, 14, 10, Style.color.primary, 4)
	block(root, 0, 6, 66, 42, Style.color.paper, 8)
	block(root, 56, 18, 40, 30, Style.color.paper, 8)
	block(root, 68, 22, 20, 13, Style.color.secondaryEdge, 4)
	block(root, 0, 28, 58, 8, Style.color.secondaryEdge, 1)
	for _, x in { 12, 66 } do
		local wheel = block(root, x, 38, 20, 20, Style.color.ink)
		block(wheel, 6, 6, 8, 8, Style.color.edge)
	end
	root.Parent = parent
	return root
end

local function build(levelId: string): ScreenGui
	local gui = Scale.screen("WaitScreen", ORDER, true)
	local back = Instance.new("TextButton") -- a button, so clicks do not reach the pad panel
	back.Text = ""
	back.AutoButtonColor = false
	back.Selectable = false
	back.BackgroundColor3 = Style.color.hud
	back.BorderSizePixel = 0
	back.Size = UDim2.fromScale(1, 1)
	back.Parent = gui

	local column = Instance.new("Frame")
	column.BackgroundTransparency = 1
	column.AnchorPoint = Vector2.new(0.5, 0.5)
	column.Position = UDim2.fromScale(0.5, 0.5)
	column.Size = UDim2.new(0, 640, 0, 0)
	column.AutomaticSize = Enum.AutomaticSize.Y
	column.Parent = back
	Scale.apply(column)
	local layout = Style.list(column, Enum.FillDirection.Vertical, Style.space.l)
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

	local function line(content: Text.Content, role: Style.TextRole, order: number)
		Text.new(column, content, role, {
			LayoutOrder = order,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true,
			TextColor3 = Style.color.paper,
		})
	end
	line("travel.going", "Body", 1)
	line(LevelText.title(levelId), "Title", 2)

	local road = Instance.new("Frame")
	road.BackgroundTransparency = 1
	road.LayoutOrder = 3
	road.Size = UDim2.new(1, 0, 0, 72)
	road.ClipsDescendants = true
	road.Parent = column
	block(road, 0, 62, 640, 6, Style.color.secondaryEdge, 3)
	local ambulance = newAmbulance(road)

	local tip = TIPS[math.random(#TIPS)]
	local tipIcon = Icon.new(column, tip.icon, 40, Style.color.primary)
	tipIcon.root.LayoutOrder = 4
	line(tip.key, "Button", 5)

	local button = Button.new(column, {
		variant = "Secondary",
		content = "travel.back",
		onActivated = function()
			Net.get("LeaveParty"):FireServer({})
		end,
	})
	button.root.LayoutOrder = 6
	button.root.Visible = false

	local started = os.clock()
	local moving = RunService.Heartbeat:Connect(function()
		local time = os.clock() - started
		local x = time % DRIVE_SECONDS / DRIVE_SECONDS
		ambulance.Position = UDim2.new(x * 1.2 - 0.18, 0, 0, 4 + math.round(math.sin(time * 14)))
		if time > Tuning.Travel.backSeconds + 0.5 then
			button.root.Visible = true
		end
	end)
	gui.Destroying:Once(function()
		moving:Disconnect()
	end)
	return gui
end

function WaitScreen.start()
	local me = Players.LocalPlayer
	local gui: ScreenGui? = nil
	local function draw()
		if gui then
			gui:Destroy()
			gui = nil
		end
		local levelId = me:GetAttribute("Departing")
		if levelId then
			local shown = build(levelId)
			gui = shown
			TeleportService:SetTeleportGui(shown) -- keeps the picture while Roblox changes places
		end
	end
	me:GetAttributeChangedSignal("Departing"):Connect(draw)
	draw()
end

return WaitScreen

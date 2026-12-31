--!strict
-- Buttons at the top while the player is not on a pad: "Play solo", and "Party up again" for a minute
-- after a party came back together. Docs: docs/01-Desain/Lobby.md §3 and §9.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UI = ReplicatedStorage.SharedClient.UI
local Button = require(UI.Button)
local Modal = require(UI.Modal)
local Net = require(ReplicatedStorage.Shared.Net)
local Scale = require(UI.Scale)
local Style = require(UI.Style)
local Text = require(UI.Text)

Text.register({
	["solo.play"] = "Play solo",
	["solo.again"] = "Party up again ({Seconds:int})",
	["solo.unsaved.title"] = "Still loading",
	["solo.unsaved.body"] = "Your stars are not here yet. You can play Level 1 now, but progress won't be saved.",
	["solo.unsaved.play"] = "Play anyway",
	["solo.unsaved.wait"] = "Wait",
})

local PlayButtons = {}

local loaded = false
local onPad = false
local dressing = false

local function playSolo()
	Net.get("PlaySolo"):FireServer({})
end

local function askUnsaved()
	local modal: Modal.Modal
	modal = Modal.open({ title = "solo.unsaved.title", size = Vector2.new(600, 330) })
	Style.list(modal.body, Enum.FillDirection.Vertical, Style.space.l)
	Text.new(modal.body, "solo.unsaved.body", "Body", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local buttons = Instance.new("Frame")
	buttons.BackgroundTransparency = 1
	buttons.LayoutOrder = 2
	buttons.AutomaticSize = Enum.AutomaticSize.XY
	Style.list(buttons, Enum.FillDirection.Horizontal, 10)
	buttons.Parent = modal.body
	Button.new(buttons, {
		variant = "Secondary",
		content = "solo.unsaved.play",
		onActivated = function()
			modal.close()
			playSolo()
		end,
	})
	local wait = Button.new(buttons, { variant = "Primary", content = "solo.unsaved.wait", onActivated = modal.close })
	wait.root.LayoutOrder = 2
end

function PlayButtons.start()
	local me = Players.LocalPlayer
	local gui = Scale.screen("PlayButtons", 10)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 0)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Parent = gui
	Scale.apply(row)
	Style.list(row, Enum.FillDirection.Horizontal, 10)

	local function pressSolo()
		if loaded then
			playSolo()
		else
			askUnsaved()
		end
	end
	-- One yellow button per screen: "Party up again" takes the yellow while it is there.
	local solo = Button.new(row, { variant = "Primary", content = "solo.play", onActivated = pressSolo })
	local soloQuiet = Button.new(row, { variant = "Secondary", content = "solo.play", onActivated = pressSolo })
	local again = Button.new(row, {
		variant = "Primary",
		content = { key = "solo.again", args = { Seconds = 0 } },
		onActivated = function()
			Net.get("PartyAgain"):FireServer({})
		end,
	})
	again.root.LayoutOrder = 2

	local shown = -1
	RunService.Heartbeat:Connect(function()
		gui.Enabled = not onPad and not dressing and me:GetAttribute("Departing") == nil
		local expires = me:GetAttribute("PartyAgainUntil") :: number?
		local left = if expires then math.max(0, math.ceil(expires - workspace:GetServerTimeNow())) else 0
		if left ~= shown then
			shown = left
			again.root.Visible = left > 0
			solo.root.Visible = left == 0
			soloQuiet.root.Visible = left > 0
			again.setContent({ key = "solo.again", args = { Seconds = left } })
		end
	end)

	-- As high as possible, so the level board stays visible. Below Roblox's own buttons only when they would overlap.
	local function fit()
		local topbar = GuiService.TopbarInset
		local left = gui.AbsolutePosition.X + (gui.AbsoluteSize.X - row.AbsoluteSize.X) / 2
		row.Position = UDim2.new(0.5, 0, 0, if left < topbar.Min.X then topbar.Max.Y else Style.space.s)
	end
	fit()
	row:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit)
end

function PlayButtons.setLoaded()
	loaded = true
end

function PlayButtons.setDressing(value: boolean)
	dressing = value
end

function PlayButtons.setOnPad(value: boolean)
	onPad = value
end

return PlayButtons

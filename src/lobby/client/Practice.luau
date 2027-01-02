--!strict
-- The throwing corner on this screen: the doctors' arms, the moving bed, who will be hit, and the one
-- button that grabs or throws. ThrownView draws the dolls and ThrowAim the aim. The server decides
-- everything; this predicts with the same rules.
-- Docs: docs/01-Desain/Lobby.md §6 and docs/01-Desain/Kontrol-dan-Kamera.md §5.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UI = ReplicatedStorage.SharedClient.UI
local Button = require(UI.Button)
local DoctorMotion = require(ReplicatedStorage.SharedClient.DoctorMotion)
local KeyHint = require(UI.KeyHint)
local Net = require(ReplicatedStorage.Shared.Net)
local Pops = require(ReplicatedStorage.SharedClient.Pops)
local PracticeField = require(ReplicatedStorage.Lobby.PracticeField)
local Scale = require(UI.Scale)
local Style = require(UI.Style)
local Text = require(UI.Text)
local ThrowAim = require(ReplicatedStorage.SharedClient.ThrowAim)
local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
local ThrownView = require(ReplicatedStorage.SharedClient.ThrownView)
local Tuning = require(ReplicatedStorage.Shared.Tuning)

Text.register({
	["practice.grab"] = "Grab",
	["practice.throw"] = "Throw",
	["practice.step.grab"] = "Grab a doll",
	["practice.step.face"] = "Face a friend or a bed",
	["practice.step.throw"] = "Throw!",
	["practice.catches"] = "Catches in a row: {Count:int}",
	["practice.moment.Bed"] = "Nice throw!",
	["practice.moment.Catch"] = "Nice catch!",
	["practice.moment.Bonk"] = "Bonk!",
	["practice.moment.Drop"] = "Oops!",
})

local JUMP_HEIGHT = { phone = 100, tablet = 220 } -- room for Roblox's own jump button

local Practice = {}

-- The board behind the target bed: three steps and the catches in a row.
local function drawSign(corner: any)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PracticeSign"
	gui.Adornee = corner.HintBoard
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.ResetOnSpawn = false
	local paper = Instance.new("Frame")
	paper.BackgroundColor3 = Style.color.paper
	paper.BorderSizePixel = 0
	paper.AnchorPoint = Vector2.new(0.5, 0.5)
	paper.Position = UDim2.fromScale(0.5, 0.5)
	paper.Size = UDim2.fromScale(0.94, 0.92)
	paper.Parent = gui
	local function line(y: number, height: number, left: number, align: Enum.TextXAlignment): TextLabel
		local label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Font = Style.text.Body.font
		label.Position = UDim2.fromScale(left, y)
		label.Size = UDim2.fromScale(0.96 - left, height)
		label.TextColor3 = Style.color.ink
		label.TextScaled = true
		label.TextXAlignment = align
		label.Parent = paper
		return label
	end
	for index, key in { "practice.step.grab", "practice.step.face", "practice.step.throw" } do
		local y = 0.06 + (index - 1) * 0.23
		local badge = Instance.new("TextLabel")
		badge.BackgroundColor3 = Style.color.primary
		badge.BorderSizePixel = 0
		badge.Position = UDim2.fromScale(0.05, y)
		badge.Size = UDim2.fromScale(0.13, 0.19)
		badge.Font = Style.text.Title.font
		badge.Text = tostring(index)
		badge.TextColor3 = Style.color.ink
		badge.TextScaled = true
		Style.round(badge)
		badge.Parent = paper
		Text.set(line(y + 0.02, 0.15, 0.22, Enum.TextXAlignment.Left), key)
	end
	local catches = line(0.76, 0.18, 0.04, Enum.TextXAlignment.Center)
	catches.Font = Style.text.Title.font
	local function count()
		Text.set(catches, { key = "practice.catches", args = { Count = corner:GetAttribute("Catches") or 0 } })
	end
	corner:GetAttributeChangedSignal("Catches"):Connect(count)
	count()
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

type Action = "Grab" | "Throw"
local ACTIONS = {
	Grab = { text = "practice.grab", key = Enum.KeyCode.E, button = Enum.KeyCode.ButtonA },
	Throw = { text = "practice.throw", key = Enum.KeyCode.F, button = Enum.KeyCode.ButtonX },
}

-- One button: "Grab" next to a doll with empty hands, "Throw" with a doll.
local function showAction(name: Action, onPress: () -> ()): ScreenGui
	local action = ACTIONS[name]
	local gui = Scale.screen("Practice", 15)
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.AutomaticSize = Enum.AutomaticSize.XY
	Style.list(row, Enum.FillDirection.Horizontal, Style.space.s)
	row.Parent = gui
	Scale.apply(row)
	KeyHint.new(row, { key = action.key, button = action.button })
	local button = Button.new(row, { variant = "Secondary", icon = "hand", content = action.text, onActivated = onPress })
	button.root.LayoutOrder = 2
	button.root.Selectable = false -- a gamepad uses the button in the hint

	Scale.watch(row, function()
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			row.AnchorPoint = Vector2.new(1, 1)
			row.Position = UDim2.new(1, -Style.space.xl, 1, -(if Scale.current().isPhone then JUMP_HEIGHT.phone else JUMP_HEIGHT.tablet))
		else
			row.AnchorPoint = Vector2.new(0.5, 1)
			row.Position = UDim2.new(0.5, 0, 1, -Style.space.xl * 2)
		end
	end)
	ContextActionService:BindAction("Practice", function(_, state: Enum.UserInputState)
		if state == Enum.UserInputState.Begin then
			onPress()
		end
		return Enum.ContextActionResult.Sink
	end, false, action.key, action.button)
	gui.Destroying:Once(function()
		ContextActionService:UnbindAction("Practice")
	end)
	return gui
end

-- The free doll in reach, closest to the spot just in front of the player.
local function nearestDoll(corner: any, root: BasePart, facing: Vector3): Model?
	local spot = root.Position + facing * Tuning.Reach.itemAhead
	local best: Model?, bestDistance = nil, Tuning.Reach.item
	for _, doll in corner.Dolls:GetChildren() do
		if doll:GetAttribute("Free") then
			local distance = ((doll.Body.Position - spot) * Vector3.new(1, 0, 1)).Magnitude
			if distance < bestDistance then
				best, bestDistance = doll, distance
			end
		end
	end
	return best
end

function Practice.start()
	local me = Players.LocalPlayer
	local corner: any = workspace:WaitForChild("Lobby"):WaitForChild("Practice")
	while not corner.MovingBed:GetAttribute("Home") do
		task.wait()
	end
	local bedStart = corner.MovingBed:GetPivot()
	drawSign(corner)

	local outline = Instance.new("Highlight")
	outline.FillTransparency = 1
	outline.OutlineColor = Style.color.primary
	outline.Enabled = false
	outline.Parent = corner

	local facing = Vector3.zAxis
	local near: Model? = nil
	local aim = ThrowAim.start(PracticeField)
	local function press()
		local root = PracticeField.rootOf(me)
		if me:GetAttribute("Holding") then
			if root and not aim.isSwinging(workspace:GetServerTimeNow()) then
				aim.throw(root, facing)
			end
		elseif near then
			Net.get("Act"):FireServer({ facing = facing, targetId = near.Name })
		end
	end

	local shown: Action? = nil
	local gui: ScreenGui? = nil
	RunService.PreSimulation:Connect(function(dt: number)
		local now = workspace:GetServerTimeNow()
		for _, person in PracticeField.people() do
			local character: any = person.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root then
				local swingAt = person:GetAttribute("SwingAt")
				if person == me then
					swingAt = aim.swingAt() or swingAt
				end
				local pose, quick = ThrownView.pose(PracticeField, person, corner.Dolls:GetChildren(), swingAt, now)
				DoctorMotion.step(character, root, pose, quick, dt)
			end
		end
		aim.turn(now, dt)
	end)
	RunService.PreRender:Connect(function(dt: number)
		local now = workspace:GetServerTimeNow()
		corner.MovingBed:PivotTo(bedStart + PracticeField.bedOffset(now))
		local holders: { [string]: any } = {}
		for _, person in PracticeField.people() do
			local held = person:GetAttribute("Holding")
			if held then
				holders[held] = person
			end
		end
		ThrownView.step(PracticeField, corner.Dolls:GetChildren(), holders, now, dt)

		local root = PracticeField.rootOf(me)
		if root then
			facing = ThrowRules.flat(root.CFrame.LookVector) or facing
		end
		aim.preview(root, facing, now)
		local holding = me:GetAttribute("Holding") ~= nil
		near = if root and not holding then nearestDoll(corner, root, facing) else nil
		outline.Adornee = near
		outline.Enabled = near ~= nil
		local wanted: Action? = if root and holding then "Throw" elseif near then "Grab" else nil
		if wanted ~= shown then
			shown = wanted
			if gui then
				gui:Destroy()
			end
			gui = if wanted then showAction(wanted, press) else nil
		end
	end)

	corner:GetAttributeChangedSignal("MomentAt"):Connect(function()
		local kind, position = corner:GetAttribute("Moment"), corner:GetAttribute("MomentPosition")
		Pops.text(`practice.moment.{kind}`, position)
		if kind == "Bed" then
			Pops.confetti(position)
		end
	end)
end

return Practice

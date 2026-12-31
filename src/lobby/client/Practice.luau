--!strict
-- The throwing corner on this screen: flying dolls, the moving bed, who will be hit, and the one
-- button that grabs or throws. The server decides everything; this predicts with the same rules.
-- Docs: docs/01-Desain/Lobby.md §6 and docs/01-Desain/Kontrol-dan-Kamera.md §5.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local UI = ReplicatedStorage.SharedClient.UI
local Button = require(UI.Button)
local Icon = require(UI.Icon)
local KeyHint = require(UI.KeyHint)
local Net = require(ReplicatedStorage.Shared.Net)
local PracticeField = require(ReplicatedStorage.Lobby.PracticeField)
local Scale = require(UI.Scale)
local Style = require(UI.Style)
local Text = require(UI.Text)
local ThrowRules = require(ReplicatedStorage.SharedClient.ThrowRules)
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

local ARC_DOTS = 9
local SPIN = 7 -- radians per second
local DOLL_BOTTOM = 0.5
local CONFETTI = 16
local JUMP_HEIGHT = { phone = 100, tablet = 220 } -- room for Roblox's own jump button

local Practice = {}

local function marker(shape: Enum.PartType, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = "PracticeMarker"
	part.Shape = shape
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	return part
end

local function floatText(content: Text.Content, position: Vector3)
	local anchor = marker(Enum.PartType.Block, Vector3.one * 0.1, Style.color.paper)
	anchor.Transparency = 1
	anchor.Position = position + Vector3.new(0, 2, 0)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(7, 1.8)
	gui.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Style.text.Title.font
	label.TextScaled = true
	label.TextColor3 = Style.color.paper
	Style.outline(label, Style.color.ink, 3).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	Text.set(label, content)
	label.Parent = gui
	gui.Parent = anchor
	anchor.Parent = workspace
	TweenService:Create(anchor, TweenInfo.new(1), { Position = anchor.Position + Vector3.new(0, 2, 0) }):Play()
	task.delay(1.1, anchor.Destroy, anchor)
end

local function confetti(position: Vector3)
	local colors = { Style.color.primary, Style.color.good, Style.color.sleep, Style.color.secondary }
	for index = 1, CONFETTI do
		local piece = marker(Enum.PartType.Block, Vector3.new(0.4, 0.08, 0.3), colors[index % #colors + 1])
		piece.Material = Enum.Material.SmoothPlastic
		piece.Position = position
		piece.Parent = workspace
		local turn = index / CONFETTI * 2 * math.pi
		local out = Vector3.new(math.cos(turn), 0, math.sin(turn)) * (2 + index % 3)
		local spin = CFrame.Angles(turn * 3, turn * 5, turn)
		local up = TweenService:Create(piece, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(position + out * 0.6 + Vector3.new(0, 3, 0)) * spin,
		})
		up.Completed:Once(function()
			TweenService:Create(piece, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				CFrame = CFrame.new(position + out - Vector3.new(0, 1.5, 0)) * spin:Inverse(),
				Transparency = 1,
			}):Play()
		end)
		up:Play()
		task.delay(1.2, piece.Destroy, piece)
	end
end

-- The same sign on both sides of the board: three steps and the catches in a row.
local function drawSign(corner: any, board: BasePart, face: Enum.NormalId)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "PracticeSign"
	gui.Adornee = board
	gui.Face = face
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
	drawSign(corner, corner.HintBoard, Enum.NormalId.Back)
	drawSign(corner, corner.HintFrame, Enum.NormalId.Front)

	local ring = marker(Enum.PartType.Cylinder, Vector3.new(0.12, 4, 4), Style.color.primary)
	ring.Transparency = 0.35
	local dots: { Part } = {}
	for index = 1, ARC_DOTS do
		dots[index] = marker(Enum.PartType.Ball, Vector3.one * 0.35, Style.color.primary)
	end
	local glove = Instance.new("BillboardGui") -- above the friend who will catch
	glove.Size = UDim2.fromScale(1.6, 1.6)
	glove.StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0)
	glove.ResetOnSpawn = false
	Icon.new(glove, "hand", 0).root.Size = UDim2.fromScale(1, 1)
	glove.Parent = me:WaitForChild("PlayerGui")
	local outline = Instance.new("Highlight")
	outline.FillTransparency = 1
	outline.OutlineColor = Style.color.primary
	outline.Enabled = false
	outline.Parent = corner

	local facing = Vector3.zAxis
	local near: Model? = nil
	local function press()
		if me:GetAttribute("Holding") then
			Net.get("Throw"):FireServer({ facing = facing })
		elseif near then
			Net.get("Act"):FireServer({ facing = facing, targetId = near.Name })
		end
	end

	local function preview(root: BasePart?, now: number)
		local holding = root ~= nil and me:GetAttribute("Holding") ~= nil
		local target: ThrowRules.Target? = nil
		if root and holding then
			local from = PracticeField.clamp(PracticeField.releasePoint(root, facing))
			target = ThrowRules.pick(from, facing, PracticeField.targets(me, now))
			local floor = PracticeField.floorY()
			local velocity: Vector3, seconds: number
			if target then
				seconds = ThrowRules.secondsTo("item", target.isFriend)
				velocity = ThrowRules.aim(from, target.position, seconds)
				ring.CFrame = CFrame.new(target.position.X, floor + 0.15, target.position.Z) * CFrame.Angles(0, 0, math.rad(90))
			else
				velocity = ThrowRules.straight(facing, "item")
				seconds = ThrowRules.landSeconds(from, velocity, floor)
				velocity = ThrowRules.aim(from, PracticeField.clamp(ThrowRules.position(from, velocity, seconds)), seconds)
			end
			for index, dot in dots do
				dot.Position = ThrowRules.position(from, velocity, seconds * index / (ARC_DOTS + 1))
				dot.Color = if target then Style.color.primary else Style.color.edge
			end
		end
		for _, dot in dots do
			dot.Parent = if holding then workspace else nil
		end
		ring.Parent = if target then workspace else nil
		local friend = if target and target.isFriend then (target.key :: Player).Character else nil
		glove.Adornee = friend and friend:FindFirstChild("HumanoidRootPart") :: BasePart?
		glove.Enabled = glove.Adornee ~= nil
	end

	local shown: Action? = nil
	local gui: ScreenGui? = nil
	RunService.PreRender:Connect(function()
		local now = workspace:GetServerTimeNow()
		corner.MovingBed:PivotTo(bedStart + PracticeField.bedOffset(now))
		for _, doll in corner.Dolls:GetChildren() do
			local since = doll:GetAttribute("FlightAt")
			if since then
				local time = math.max(0, now - since)
				local position = ThrowRules.position(doll:GetAttribute("FlightFrom"), doll:GetAttribute("FlightVelocity"), time)
				local height = math.max(position.Y, PracticeField.floorY() + DOLL_BOTTOM)
				doll.Body.CFrame = CFrame.new(position.X, height, position.Z) * CFrame.Angles(time * SPIN, 0, 0)
			end
		end

		local root = PracticeField.rootOf(me)
		if root then
			facing = ThrowRules.flat(root.CFrame.LookVector) or facing
		end
		preview(root, now)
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
		floatText(`practice.moment.{kind}`, position)
		if kind == "Bed" then
			confetti(position)
		end
	end)
end

return Practice

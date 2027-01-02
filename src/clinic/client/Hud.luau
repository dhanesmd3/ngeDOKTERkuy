--!strict
-- Clock, coins with the way to the next star, a guide for the first patient, and the score at the end.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local UI = ReplicatedStorage.SharedClient.UI
local Button = require(UI.Button)
local Card = require(UI.Card)
local ClinicRules = require(ReplicatedStorage.Clinic.ClinicRules)
local Icon = require(UI.Icon)
local Layout = require(ReplicatedStorage.Clinic.Layout)
local Modal = require(UI.Modal)
local Net = require(ReplicatedStorage.Shared.Net)
local PatientCards = require(script.Parent.PatientCards)
local Pops = require(ReplicatedStorage.SharedClient.Pops)
local Scale = require(UI.Scale)
local StarRow = require(UI.StarRow)
local Style = require(UI.Style)
local Text = require(UI.Text)
local Ward = require(ReplicatedStorage.Clinic.Ward)

Text.register({
	["clinic.guide.walk"] = "Walk to the patient",
	["clinic.guide.check"] = "Press {Act} to check up",
	["clinic.guide.tap"] = "Tap to check up",
	["clinic.guide.wait"] = "Stay close...",
	["clinic.guide.bottle"] = "Grab the {Color} bottle",
	["clinic.guide.wrong"] = "Wrong color! Throw it away",
	["clinic.guide.throw"] = "Throw it to your patient!",
	["clinic.guide.carry"] = "Pick up your patient",
	["clinic.guide.exit"] = "Bring them to the Exit",
	["clinic.guide.enter"] = "A patient is coming in",
	["clinic.effect.Home"] = "+{Coins:int}",
	["clinic.effect.Lost"] = "Too slow!",
	["clinic.effect.Cured"] = "All better!",
	["clinic.effect.Wrong"] = "Wrong bottle!",
	["clinic.effect.CheckFirst"] = "Check up first!",
	["clinic.effect.Checked"] = "Aha!",
	["clinic.effect.Catch"] = "Nice catch!",
	["clinic.effect.Bonk"] = "Bonk!",
	["clinic.effect.Drop"] = "Oops!",
	["clinic.over.title"] = "Shift over!",
	["clinic.over.coins"] = "Shift score: {Coins:int}",
	["clinic.over.patients"] = "Sent home: {Healed:int}   Lost: {Lost:int}",
	["clinic.over.next"] = "Next star at {Coins:int}",
	["clinic.over.best"] = "You got every star!",
	["clinic.over.again"] = "Play again",
})

local LAST_SECONDS = 20
local CARD_NEAR = 7 -- close enough to the patient to talk about the button

local Hud = {}

local function bigText(parent: Instance, props: { [string]: any }): TextLabel
	return Text.new(parent, { raw = "" }, "Number", props)
end

-- What to do next and where, for somebody who has never played.
local function nextStep(me: Player, room: any): (Text.Content?, Vector3?)
	local root = Ward.rootOf(me)
	local patient: any = nil
	for _, thing in Ward.things() do
		if thing:GetAttribute("Kind") == "Patient" then
			patient = thing
		end
	end
	local body = patient and patient:FindFirstChild("Body")
	if not body or not root then
		return nil, nil
	end
	local stage, held, above = patient:GetAttribute("Stage"), me:GetAttribute("HoldKind"), body.Position + Vector3.new(0, 7.8, 0)
	if stage == "Walk" then
		return "clinic.guide.enter", nil
	elseif patient:GetAttribute("CheckAt") then
		return "clinic.guide.wait", nil
	elseif stage == "New" then
		if ((root.Position - body.Position) * Vector3.new(1, 0, 1)).Magnitude > CARD_NEAR then
			return "clinic.guide.walk", above
		end
		local device = UserInputService.PreferredInput
		if device == Enum.PreferredInput.Touch then
			return "clinic.guide.tap", above
		end
		local key = if device == Enum.PreferredInput.Gamepad then "A" else "E"
		return { key = "clinic.guide.check", args = { Act = key } }, above
	elseif stage == "Needs" then
		local potion = patient:GetAttribute("Potion")
		if held == "Potion" then
			local bottle = room.Things:FindFirstChild(me:GetAttribute("Holding"))
			if bottle and bottle:GetAttribute("Potion") ~= potion then
				return "clinic.guide.wrong", nil
			end
			return "clinic.guide.throw", above
		end
		return { key = "clinic.guide.bottle", args = { Color = potion:lower() } }, Layout.shelves[potion] + Vector3.new(0, 7, -2.5)
	elseif held == "Patient" then
		return "clinic.guide.exit", Layout.exit.middle + Vector3.new(0, 4, 0)
	end
	return "clinic.guide.carry", above
end

local function showScore(room: any): () -> ()
	local coins, stars, crew = room:GetAttribute("Coins"), room:GetAttribute("Stars"), room:GetAttribute("Crew")
	local function again()
		Net.get("ResultsVote"):FireServer({ choice = "Replay" })
	end
	-- Closing the window also starts again: there is nothing else to do here.
	local modal = Modal.open({ title = "clinic.over.title", size = Vector2.new(480, 440), onClose = again })
	local list = Style.list(modal.body, Enum.FillDirection.Vertical, Style.space.l)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	local row = StarRow.new(modal.body, 72)
	row.root.LayoutOrder = 1
	row.set(stars, true)
	Text.new(modal.body, { key = "clinic.over.coins", args = { Coins = coins } }, "Number", { LayoutOrder = 2 })
	local patients = { Healed = room:GetAttribute("Healed"), Lost = room:GetAttribute("Lost") }
	Text.new(modal.body, { key = "clinic.over.patients", args = patients }, "Body", { LayoutOrder = 3 })
	local nextStar = ClinicRules.starCoins(crew)[stars + 1]
	local goal: Text.Content = if nextStar then { key = "clinic.over.next", args = { Coins = nextStar } } else "clinic.over.best"
	Text.new(modal.body, goal, "Body", { LayoutOrder = 4 })
	local button = Button.new(modal.body, {
		variant = "Primary",
		content = "clinic.over.again",
		onActivated = again,
	})
	button.root.LayoutOrder = 5
	modal.focus(button.root)
	return modal.close
end

function Hud.start()
	local me = Players.LocalPlayer
	local room = Ward.room()
	while not room:GetAttribute("Phase") do
		task.wait()
	end
	local gui = Scale.screen("ClinicHud", 10)

	local clock = Card.new(gui, {
		kind = "Panel",
		size = UDim2.fromOffset(150, 58),
		position = UDim2.new(0.5, 0, 0, 10),
		anchor = Vector2.new(0.5, 0),
	})
	Scale.apply(clock.root)
	local time = bigText(clock.face, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })

	local score = Card.new(gui, {
		kind = "Panel",
		size = UDim2.fromOffset(270, 76),
		position = UDim2.new(1, -14, 0, 10),
		anchor = Vector2.new(1, 0),
	})
	Scale.apply(score.root)
	Icon.new(score.face, "coin", 32).root.Position = UDim2.fromOffset(12, 6)
	local coins = bigText(score.face, { Position = UDim2.fromOffset(52, 4) })
	local stars = StarRow.new(score.face, 30)
	stars.root.AnchorPoint = Vector2.new(1, 0)
	stars.root.Position = UDim2.new(1, -12, 0, 8)
	local track = Instance.new("Frame")
	track.BackgroundColor3 = Style.color.edge
	track.Position = UDim2.new(0, 14, 1, -24)
	track.Size = UDim2.new(1, -28, 0, 12)
	Style.round(track)
	track.Parent = score.face
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Style.color.primary
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(0, 1)
	Style.round(fill)
	fill.Parent = track

	local guide = Card.new(gui, {
		kind = "Panel",
		size = UDim2.fromOffset(310, 58),
		position = UDim2.fromOffset(14, 10),
		anchor = Vector2.zero,
		color = Style.color.primary,
		edge = Style.color.primaryEdge,
	})
	Scale.apply(guide.root)
	local hint = Text.new(guide.face, { raw = "" }, "Button", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	local arrowAt = Pops.marker(Enum.PartType.Block, Vector3.one * 0.1, Style.color.primary)
	arrowAt.Transparency = 1
	local arrow = Instance.new("BillboardGui")
	arrow.Size = UDim2.fromScale(3, 3)
	local tip = Instance.new("TextLabel")
	tip.BackgroundTransparency = 1
	tip.Size = UDim2.fromScale(1, 1)
	tip.Font = Enum.Font.FredokaOne
	tip.Text = "▼"
	tip.TextScaled = true
	tip.TextColor3 = Style.color.primary
	Style.outline(tip, Style.color.ink, 3).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	tip.Parent = arrow
	arrow.Parent = arrowAt

	local function showCoins()
		local have, crew = room:GetAttribute("Coins"), room:GetAttribute("Crew")
		local needed = ClinicRules.starCoins(crew)
		coins.Text = tostring(have)
		stars.set(ClinicRules.stars(have, crew))
		fill.Size = UDim2.fromScale(math.clamp(have / needed[#needed], 0, 1), 1)
	end
	room:GetAttributeChangedSignal("Coins"):Connect(showCoins)
	room:GetAttributeChangedSignal("Crew"):Connect(showCoins)
	showCoins()

	local closeScore: (() -> ())? = nil
	local function showPhase()
		if closeScore then
			closeScore()
			closeScore = nil
		end
		if room:GetAttribute("Phase") == "Over" then
			closeScore = showScore(room)
		end
	end
	room:GetAttributeChangedSignal("Phase"):Connect(showPhase)
	showPhase()

	Net.get("Effect").OnClientEvent:Connect(function(payload)
		local args = if payload.name == "Home" then { Coins = payload.value } else {}
		Pops.text({ key = "clinic.effect." .. payload.name, args = args }, payload.position)
		if payload.name == "Home" or payload.name == "Cured" then
			Pops.confetti(payload.position)
		end
	end)

	RunService.PreRender:Connect(function()
		local now = workspace:GetServerTimeNow()
		PatientCards.step(now)
		local phase = room:GetAttribute("Phase")
		local endsAt = room:GetAttribute("EndsAt")
		local left = if phase == "First" then ClinicRules.seconds else 0
		if phase == "Play" and endsAt then
			left = math.clamp(math.ceil(endsAt - now), 0, ClinicRules.seconds)
		end
		time.Text = string.format("%d:%02d", left // 60, left % 60)
		time.TextColor3 = if phase == "Play" and left <= LAST_SECONDS then Style.color.danger else Style.color.ink

		local content: Text.Content?, place: Vector3? = nil, nil
		if phase == "First" then
			content, place = nextStep(me, room)
		end
		guide.root.Visible = content ~= nil
		if content then
			Text.set(hint, content)
		end
		arrowAt.Parent = if place then workspace else nil
		if place then
			arrowAt.Position = place + Vector3.new(0, math.abs(math.sin(os.clock() * 4)) * 1.2, 0)
		end
	end)
end

return Hud

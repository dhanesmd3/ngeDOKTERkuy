--!strict
-- Above every patient: what is wrong ("?", the bottle, or ready to go home) and how much patience is left.
-- A bottle is told apart by its sign as well as its color.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ClinicRules = require(ReplicatedStorage.Clinic.ClinicRules)
local Pops = require(ReplicatedStorage.SharedClient.Pops)
local Style = require(ReplicatedStorage.SharedClient.UI.Style)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Ward = require(ReplicatedStorage.Clinic.Ward)

type Card = { spot: BasePart, gui: BillboardGui, face: Frame, sign: TextLabel, bar: Frame, fill: Frame }

local ABOVE = Vector3.new(0, 5.3, 0.6)

local PatientCards = {}

PatientCards.look = { -- also used by the guide
	Blue = { color = Color3.fromRGB(61, 107, 255), sign = "●" },
	Yellow = { color = Color3.fromRGB(255, 194, 26), sign = "★" },
	Pink = { color = Color3.fromRGB(255, 111, 177), sign = "■" },
}

local cards: { [Instance]: Card } = {}

local function newCard(): Card
	-- On its own spot: an offset on the billboard would turn with the patient.
	local spot = Pops.marker(Enum.PartType.Block, Vector3.one * 0.1, Style.color.paper)
	spot.Transparency = 1
	spot.Parent = workspace
	local gui = Instance.new("BillboardGui")
	gui.Name = "PatientCard"
	gui.Size = UDim2.fromScale(3.6, 3.4)
	local face = Instance.new("Frame")
	face.AnchorPoint = Vector2.new(0.5, 0)
	face.Position = UDim2.fromScale(0.5, 0.02)
	face.Size = UDim2.fromScale(0.7, 0.7 * 3.6 / 3.4)
	Style.round(face)
	Style.outline(face, Style.color.ink, 3)
	face.Parent = gui
	local sign = Instance.new("TextLabel")
	sign.BackgroundTransparency = 1
	sign.AnchorPoint = Vector2.new(0.5, 0.5)
	sign.Position = UDim2.fromScale(0.5, 0.5)
	sign.Size = UDim2.fromScale(0.82, 0.82)
	sign.Font = Enum.Font.FredokaOne
	sign.TextScaled = true
	sign.Parent = face
	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = Style.color.edge
	bar.Position = UDim2.fromScale(0.05, 0.83)
	bar.Size = UDim2.fromScale(0.9, 0.14)
	Style.round(bar)
	Style.outline(bar, Style.color.ink, 2)
	bar.Parent = gui
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(1, 1)
	Style.round(fill)
	fill.Parent = bar
	gui.Parent = spot
	return { spot = spot, gui = gui, face = face, sign = sign, bar = bar, fill = fill }
end

local function update(card: Card, thing: any, now: number)
	local stage, potion = thing:GetAttribute("Stage"), thing:GetAttribute("Potion")
	card.gui.Enabled = stage ~= "Walk" and stage ~= "Leave"
	local color, sign, signColor = Style.color.paper, "?", Style.color.ink
	if stage == "Cured" then
		color, sign, signColor = Style.color.good, "✓", Style.color.paper
	elseif potion then
		local look = PatientCards.look[potion]
		color, sign, signColor = look.color, look.sign, Style.color.paper
	end
	card.face.BackgroundColor3, card.sign.Text, card.sign.TextColor3 = color, sign, signColor

	local checkAt, patience = thing:GetAttribute("CheckAt"), thing:GetAttribute("Patience") or 1
	if checkAt then
		card.fill.Size = UDim2.fromScale(math.clamp((now - checkAt) / ClinicRules.checkSeconds, 0, 1), 1)
		card.fill.BackgroundColor3 = Style.color.sleep
	else
		local isLow = patience < Tuning.Patient.patienceWarnRatio
		card.fill.Size = UDim2.fromScale(patience, 1)
		card.fill.BackgroundColor3 = if isLow then Style.color.danger elseif patience < 0.5 then Style.color.warn else Style.color.good
	end
end

function PatientCards.step(now: number)
	for thing, card in cards do
		if not thing.Parent then
			card.spot:Destroy()
			cards[thing] = nil
		end
	end
	for _, thing in Ward.things() do
		local body = thing:FindFirstChild("Body")
		if body and thing:GetAttribute("Kind") == "Patient" then
			cards[thing] = cards[thing] or newCard()
			cards[thing].spot.Position = body.Position + ABOVE
			update(cards[thing], thing, now)
		end
	end
end

return PatientCards

--!strict
-- Signs above the pads and the crown on each leader, drawn from the pad attributes the server sets.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UI = ReplicatedStorage.SharedClient.UI
local Icon = require(UI.Icon)
local LevelText = require(script.Parent.LevelText)
local Style = require(UI.Style)
local TeleportContract = require(ReplicatedStorage.Shared.TeleportContract)
local Text = require(UI.Text)

Text.register({
	["pad.empty"] = "Step in!",
	["pad.seats"] = "{Count:int}/{Max:int}",
	["pad.leader"] = "{Name}  {Count:int}/{Max:int}",
	["pad.starting"] = "Starting!",
	["pad.leaving"] = "Leaving...",
})

local PIXELS_PER_STUD = 60
local CROWN_HEIGHT = 2.6

local PadSigns = {}

local function line(parent: Instance, y: number, height: number, font: Enum.Font): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = font
	label.Position = UDim2.fromScale(0.04, y)
	label.Size = UDim2.fromScale(0.92, height)
	label.TextColor3 = Style.color.ink
	label.TextScaled = true
	label.Parent = parent
	return label
end

local function crownFor(): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Name = "Crown"
	gui.Size = UDim2.fromScale(1.4, 1.4)
	gui.StudsOffsetWorldSpace = Vector3.new(0, CROWN_HEIGHT, 0)
	gui.ResetOnSpawn = false
	Icon.new(gui, "crown", 0).root.Size = UDim2.fromScale(1, 1)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

local function watch(model: Instance)
	local gui = Instance.new("SurfaceGui")
	gui.Name = `{model.Name}Sign`
	gui.Adornee = model:WaitForChild("Sign") :: BasePart
	gui.Face = Enum.NormalId.Back -- toward the spawn
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS_PER_STUD
	gui.ResetOnSpawn = false
	local big = line(gui, 0.08, 0.5, Style.text.Title.font)
	local small = line(gui, 0.62, 0.3, Style.text.Body.font)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	local crown = crownFor()

	local function draw()
		local state = model:GetAttribute("State")
		local levelId = model:GetAttribute("LevelId")
		local leader = Players:GetPlayerByUserId(model:GetAttribute("LeaderId") or 0)
		if not levelId then
			Text.set(big, "pad.empty")
		elseif state == "Countdown" then
			Text.set(big, "pad.starting")
		elseif state == "Teleporting" then
			Text.set(big, "pad.leaving")
		else
			Text.set(big, LevelText.title(levelId))
		end
		local args = {
			Name = if leader then leader.DisplayName else "",
			Count = model:GetAttribute("Count") or 0,
			Max = TeleportContract.maxParty,
		}
		Text.set(small, { key = if leader then "pad.leader" else "pad.seats", args = args })
		local character = leader and leader.Character
		crown.Adornee = character and character:FindFirstChild("Head") :: BasePart?
		crown.Enabled = crown.Adornee ~= nil
	end
	model.AttributeChanged:Connect(draw)
	draw()
end

function PadSigns.start()
	for index = 1, 4 do
		task.spawn(function()
			watch(workspace:WaitForChild("Lobby"):WaitForChild("Pads"):WaitForChild(`Pad{index}`))
		end)
	end
end

return PadSigns

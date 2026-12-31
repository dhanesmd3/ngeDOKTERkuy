--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LevelBoard = require(script.LevelBoard)
local Net = require(ReplicatedStorage.Shared.Net)
local PadPanel = require(script.PadPanel)
local PadSigns = require(script.PadSigns)
local PlayButtons = require(script.PlayButtons)
local Practice = require(script.Practice)
local Scenery = require(script.Scenery)
local Text = require(ReplicatedStorage.SharedClient.UI.Text)
local Toast = require(ReplicatedStorage.SharedClient.UI.Toast)
local WaitScreen = require(script.WaitScreen)
local WallBoard = require(script.WallBoard)
local WardrobeView = require(script.WardrobeView)

Text.register({ ["welcome.back"] = "Welcome back, doctor!" })

local me = Players.LocalPlayer
local party: PadPanel.Party? = nil
local levels = {} -- the player's own progress, from ProfileChanged
local welcomed = false

local function updateBoards()
	LevelBoard.update(party, levels)
	WallBoard.update(LevelBoard.shownStars())
end

local function welcomeBack()
	local levelId = me:GetAttribute("ReturnedFrom")
	if levelId and not welcomed then
		welcomed = true
		Toast.show("welcome.back", "Good")
		task.spawn(WallBoard.celebrate, LevelBoard.shownStars(), levelId)
	end
end

PadSigns.start()
PadPanel.start(LevelBoard.open)
PlayButtons.start()
WaitScreen.start()
WallBoard.start()
task.spawn(Scenery.start)
task.spawn(Practice.start)
task.spawn(WardrobeView.start, PlayButtons.setDressing)
if me:GetAttribute("ReturnedFrom") then
	WallBoard.showSaving()
end
Net.get("ProfileChanged").OnClientEvent:Connect(function(payload)
	levels = payload.data.levels
	PlayButtons.setLoaded()
	updateBoards()
	welcomeBack()
end)
Net.get("PartyChanged").OnClientEvent:Connect(function(payload)
	party = payload.party
	PadPanel.show(party)
	PlayButtons.setOnPad(party ~= nil)
	updateBoards()
end)
Net.get("Notice").OnClientEvent:Connect(function(payload)
	Toast.show({ key = payload.key, args = payload.args or {} }, payload.tone)
end)

Net.get("ClientReady"):FireServer({})
print("[Lobby] client ready")

if RunService:IsStudio() and workspace:GetAttribute("DevGallery") == true then
	require(ReplicatedStorage.SharedClient.UI.Gallery).open()
end

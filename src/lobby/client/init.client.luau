--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LevelBoard = require(script.LevelBoard)
local Net = require(ReplicatedStorage.Shared.Net)
local PadPanel = require(script.PadPanel)
local PadSigns = require(script.PadSigns)
local Toast = require(ReplicatedStorage.SharedClient.UI.Toast)
local WallBoard = require(script.WallBoard)

local party: PadPanel.Party? = nil
local levels = {} -- the player's own progress, from ProfileChanged

local function updateBoards()
	LevelBoard.update(party, levels)
	WallBoard.update(LevelBoard.shownStars())
end

PadSigns.start()
PadPanel.start(LevelBoard.open)
WallBoard.start()
Net.get("ProfileChanged").OnClientEvent:Connect(function(payload)
	levels = payload.data.levels
	updateBoards()
end)
Net.get("PartyChanged").OnClientEvent:Connect(function(payload)
	party = payload.party
	PadPanel.show(party)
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

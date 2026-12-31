--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)
local PadPanel = require(script.PadPanel)
local PadSigns = require(script.PadSigns)
local Toast = require(ReplicatedStorage.SharedClient.UI.Toast)

PadSigns.start()
Net.get("PartyChanged").OnClientEvent:Connect(function(payload)
	PadPanel.show(payload.party)
end)
Net.get("Notice").OnClientEvent:Connect(function(payload)
	Toast.show({ key = payload.key, args = payload.args or {} }, payload.tone)
end)

Net.get("ClientReady"):FireServer({})
print("[Lobby] client ready")

if RunService:IsStudio() and workspace:GetAttribute("DevGallery") == true then
	require(ReplicatedStorage.SharedClient.UI.Gallery).open()
end

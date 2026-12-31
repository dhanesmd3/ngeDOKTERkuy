--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Net = require(ReplicatedStorage.Shared.Net)

Net.get("ClientReady"):FireServer({})
print("[Lobby] client ready")

if RunService:IsStudio() and workspace:GetAttribute("DevGallery") == true then
	require(ReplicatedStorage.SharedClient.UI.Gallery).open()
end

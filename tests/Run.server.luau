--!strict
-- Runs on every Studio Play. Does nothing on live servers.
if not game:GetService("RunService"):IsStudio() then
	return
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Shared = ReplicatedStorage.Shared
local UI = ReplicatedStorage.SharedClient.UI

local passed = 0
passed += require(script.Parent.SharedSpec)(
	require(Shared.LevelCatalog),
	require(Shared.TeleportContract),
	require(Shared.Tuning)
)
passed += require(script.Parent.UISpec)(require(UI.Scale), require(UI.Text), require(UI.Meter))
passed += require(script.Parent.ProfileSpec)(require(ServerScriptService.SharedServer.ProfileRules))
passed += require(script.Parent.ThrowSpec)(
	require(ReplicatedStorage.SharedClient.ThrowRules),
	require(ReplicatedStorage.SharedClient.Tumble),
	require(ReplicatedStorage.SharedClient.Outfits),
	require(Shared.Tuning)
)

-- The Lobby's own rules only exist in the Lobby place.
local partyRules = ServerScriptService.Server:FindFirstChild("PartyRules")
if partyRules then
	passed += require(script.Parent.PartySpec)(require(partyRules))
	passed += require(script.Parent.DepartureSpec)(require(ServerScriptService.Server.Departure), require(Shared.Tuning))
	local boardRules = game:GetService("StarterPlayer").StarterPlayerScripts.Client.BoardRules
	passed += require(script.Parent.BoardSpec)(require(boardRules), require(Shared.LevelCatalog))
end

print(`[Tests] {passed} checks passed`)

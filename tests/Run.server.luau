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

print(`[Tests] {passed} checks passed`)

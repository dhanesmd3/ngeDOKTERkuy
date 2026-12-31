--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Net = require(ReplicatedStorage.Shared.Net)
local Pads = require(script.Pads)
local PlayerData = require(ServerScriptService.SharedServer.PlayerData)

Net.start("Lobby")
PlayerData.start()
-- Task D-07 sends the party to the Hospital here. Until then everyone comes back to the pad.
Pads.start(function()
	task.wait(2)
	return "party.not_open"
end)
print(`[Lobby] server ready, {#LevelCatalog.levels} levels in the catalog`)

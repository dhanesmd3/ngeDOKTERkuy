--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerData = require(ServerScriptService.SharedServer.PlayerData)

Net.start("Lobby")
PlayerData.start()
print(`[Lobby] server ready, {#LevelCatalog.levels} levels in the catalog`)

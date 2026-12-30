--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Net = require(ReplicatedStorage.Shared.Net)

Net.start("Lobby")
print(`[Lobby] server ready, {#LevelCatalog.levels} levels in the catalog`)

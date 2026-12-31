--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Departure = require(script.Departure)
local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Meshes = require(ReplicatedStorage.SharedClient.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Pads = require(script.Pads)
local PartyRules = require(script.PartyRules)
local PlayerData = require(ServerScriptService.SharedServer.PlayerData)
local Practice = require(script.Practice)
local TeleportContract = require(ReplicatedStorage.Shared.TeleportContract)
local Types = require(ReplicatedStorage.Shared.Types)
local Wardrobe = require(script.Wardrobe)
local Welcome = require(script.Welcome)

Net.start("Lobby")
PlayerData.start()
Departure.start()
Pads.start()
Welcome.start()

Net.onServer("PlaySolo", function(player)
	if Pads.isOnPad(player) or Departure.isAway(player) then
		return
	end
	local levelId = PartyRules.bestLevel(PlayerData.getProgress(player)) :: Types.LevelId
	local problem = Departure.send({ player }, TeleportContract.build(levelId, player.UserId, { player.UserId }, true))
	if problem then
		Net.get("Notice"):FireClient(player, { key = problem, tone = "Info" })
	end
end)

-- Dolls and clothes are put together from the models, so these two wait for them.
Meshes.load()
Meshes.dress(workspace.Lobby)
Practice.start()
Wardrobe.start()

print(`[Lobby] server ready, {#LevelCatalog.levels} levels in the catalog`)

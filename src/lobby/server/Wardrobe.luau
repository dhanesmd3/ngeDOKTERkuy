--!strict
-- Dresses every doctor and remembers what they picked. Everything here is free until M4.
-- Docs: docs/01-Desain/Lobby.md §7. Clients see the attributes Suit and Hat on the Player.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Net = require(ReplicatedStorage.Shared.Net)
local Outfits = require(ReplicatedStorage.SharedClient.Outfits)
local PlayerData = require(ServerScriptService.SharedServer.PlayerData)

local LOAD_SECONDS = 60

local Wardrobe = {}

local function dress(player: Player)
	local character = player.Character
	if character and character:FindFirstChild("Head") then
		Outfits.wear(character, player:GetAttribute("Suit") :: string, player:GetAttribute("Hat") :: string)
	end
end

local function add(player: Player)
	for slot, id in Outfits.default(player.UserId) do
		player:SetAttribute(slot, id)
	end
	-- Again when the avatar is complete: it changes the size of the body parts.
	player.CharacterAppearanceLoaded:Connect(function()
		dress(player)
	end)
	dress(player)
	if PlayerData.waitFor(player, LOAD_SECONDS) then
		local data = PlayerData.read(player)
		for slot, id in if data then data.equipped else {} do
			if Outfits.isValid(slot, id) then
				player:SetAttribute(slot, id)
			end
		end
		dress(player)
	end
end

function Wardrobe.start()
	Players.PlayerAdded:Connect(add)
	for _, player in Players:GetPlayers() do
		task.spawn(add, player)
	end
	Net.onServer("Equip", function(player, payload)
		local slot: string, id: string = payload.slot, payload.itemId
		if not Outfits.isValid(slot, id) then
			return
		end
		player:SetAttribute(slot, id)
		dress(player)
		PlayerData.update(player, function(data)
			data.equipped[slot] = id
		end)
	end)
end

return Wardrobe

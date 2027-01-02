--!strict
-- The clinic try-out: level 1 with the new room set, to feel how the room plays. Not the real Hospital: that grows in
-- src/hospital (tasks A-02 to A-07). Nothing is saved here. Docs: docs/06-Kerja/Tugas-Dhanes.md D-25.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Meshes = require(ReplicatedStorage.SharedClient.Meshes)
local Net = require(ReplicatedStorage.Shared.Net)
local Outfits = require(ReplicatedStorage.SharedClient.Outfits)
local Room = require(script.Room)
local Shift = require(script.Shift)

Net.start("Hospital")
Room.build()

local function dress(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if character and humanoid and character:FindFirstChild("Head") then
		humanoid.UseJumpPower = true
		humanoid.JumpPower = 0
		local outfit = Outfits.default(player.UserId)
		Outfits.wear(character, outfit.Suit, outfit.Hat)
	end
end
local function add(player: Player)
	player.CharacterAppearanceLoaded:Connect(function()
		dress(player)
	end)
	dress(player)
end
task.spawn(function()
	Meshes.load()
	Players.PlayerAdded:Connect(add)
	for _, player in Players:GetPlayers() do
		add(player)
	end
end)

print("[Clinic] server ready")
Shift.start()

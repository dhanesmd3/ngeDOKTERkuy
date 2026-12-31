--!strict
-- Players who come back from the Hospital: they appear next to the pads and may party up again.
-- Their TeleportData can be forged, so it only decides what is shown. Docs: docs/01-Desain/Lobby.md §9.
-- Clients see two attributes on the Player: ReturnedFrom (level id) and PartyAgainUntil (server time).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Departure = require(script.Parent.Departure)
local Net = require(ReplicatedStorage.Shared.Net)
local Pads = require(script.Parent.Pads)
local TeleportContract = require(ReplicatedStorage.Shared.TeleportContract)
local Tuning = require(ReplicatedStorage.Shared.Tuning)
local Types = require(ReplicatedStorage.Shared.Types)

local PADS_FRONT = 9 -- studs from the middle of the pads toward the spawn

local Welcome = {}

local cameFrom: { [Player]: Types.TeleportData } = {}

-- Players in this server who carry the same party list, the old leader first.
local function partyOf(player: Player): { Player }
	local data = cameFrom[player]
	local together: { Player } = {}
	if data then
		local list = table.concat(data.partyUserIds, ",")
		for _, userId in data.partyUserIds do
			local other = Players:GetPlayerByUserId(userId)
			local theirs = other and cameFrom[other]
			if other and theirs and table.concat(theirs.partyUserIds, ",") == list then
				table.insert(together, if userId == data.leaderUserId then 1 else #together + 1, other)
			end
		end
	end
	return together
end

local function standNearPads(character: Model)
	character:WaitForChild("HumanoidRootPart", 10)
	task.wait() -- Roblox places the character at the spawn first
	local pads = workspace.Lobby.Pads
	local middle = (pads.Pad2.Rim.Position + pads.Pad3.Rim.Position) / 2
	local side = math.random(-6, 6)
	local position = middle + Vector3.new(side, 3, PADS_FRONT)
	character:PivotTo(CFrame.lookAt(position, position - Vector3.zAxis))
end

-- `raw` is the TeleportData the player arrived with.
function Welcome.arrived(player: Player, raw: unknown)
	local data = TeleportContract.validate(raw)
	if not data then
		return
	end
	cameFrom[player] = data
	player:SetAttribute("ReturnedFrom", data.levelId)
	task.spawn(function()
		standNearPads(player.Character or player.CharacterAdded:Wait())
	end)
	local together = partyOf(player)
	if #together > 1 then
		for _, other in together do
			other:SetAttribute("PartyAgainUntil", workspace:GetServerTimeNow() + Tuning.Travel.partyAgainSeconds)
		end
	end
end

-- After Pads.start.
function Welcome.start()
	local function add(player: Player)
		Welcome.arrived(player, player:GetJoinData().TeleportData)
	end
	Players.PlayerAdded:Connect(add)
	for _, player in Players:GetPlayers() do
		add(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		cameFrom[player] = nil
	end)

	Net.onServer("PartyAgain", function(player)
		local free = {}
		for _, other in partyOf(player) do
			local expires = other:GetAttribute("PartyAgainUntil") :: number?
			if expires and expires > workspace:GetServerTimeNow() and not Pads.isOnPad(other) and not Departure.isAway(other) then
				table.insert(free, other)
			end
		end
		if not table.find(free, player) then
			return
		end
		if not Pads.gather(free) then
			Net.get("Notice"):FireClient(player, { key = "travel.no_pad", tone = "Info" })
			return
		end
		for _, other in free do
			other:SetAttribute("PartyAgainUntil", nil)
		end
	end)
end

return Welcome

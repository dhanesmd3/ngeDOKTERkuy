--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)

Net.get("ClientReady"):FireServer({})
print("[Lobby] client ready")

--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModuleFolder = require(ReplicatedStorage.Shared.ModuleFolder)
local Net = require(ReplicatedStorage.Shared.Net)

ModuleFolder.load(script.Tasks)
ModuleFolder.load(script.Events)

Net.get("ClientReady"):FireServer({})
print("[Hospital] client ready")

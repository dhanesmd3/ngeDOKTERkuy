--!strict
-- Runs on every Studio Play. Does nothing on live servers.
if not game:GetService("RunService"):IsStudio() then
	return
end

local Shared = game:GetService("ReplicatedStorage").Shared
local run = require(script.Parent.SharedSpec)

print(`[Tests] {run(require(Shared.LevelCatalog), require(Shared.TeleportContract), require(Shared.Tuning))} checks passed`)

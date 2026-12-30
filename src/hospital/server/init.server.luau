--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local ModuleFolder = require(ReplicatedStorage.Shared.ModuleFolder)
local Net = require(ReplicatedStorage.Shared.Net)

-- Studio: the Workspace attribute DevLevelId picks the level. Live servers must use
-- TeleportContract.resolveLevel with the leader's saved stars instead (task A-08).
local function pickLevelId(): string
	local devLevelId = workspace:GetAttribute("DevLevelId")
	if RunService:IsStudio() and type(devLevelId) == "string" then
		if LevelCatalog.get(devLevelId) then
			return devLevelId
		end
		warn(`[Hospital] unknown DevLevelId "{devLevelId}", using {LevelCatalog.firstLevelId}`)
	end
	return LevelCatalog.firstLevelId
end

local function count(modules: { [string]: any }): number
	local total = 0
	for _ in modules do
		total += 1
	end
	return total
end

Net.start("Hospital")
local levelId = pickLevelId()
local levels = ModuleFolder.load(ReplicatedStorage.Hospital.Levels)
local machines = ModuleFolder.load(script.Machines)
local events = ModuleFolder.load(script.Events)

print(`[Hospital] server ready, level {levelId}, {count(levels)} levels, {count(machines)} machines, {count(events)} events`)

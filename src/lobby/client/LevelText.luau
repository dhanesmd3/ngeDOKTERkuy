--!strict
-- Text for a level name, so names can be translated like every other text.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LevelCatalog = require(ReplicatedStorage.Shared.LevelCatalog)
local Text = require(ReplicatedStorage.SharedClient.UI.Text)

for _, level in LevelCatalog.levels do
	Text.register({ [`level.{level.id:lower()}.name`] = level.name })
end
Text.register({ ["level.title"] = "{Id} {Name}" })

local LevelText = {}

-- "Noodle Arms"
function LevelText.name(levelId: string): Text.Content
	return `level.{levelId:lower()}.name`
end

-- "L04 Noodle Arms"
function LevelText.title(levelId: string): Text.Content
	return { key = "level.title", args = { Id = levelId, Name = Text.resolve(LevelText.name(levelId)) } }
end

return LevelText

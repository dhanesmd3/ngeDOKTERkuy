--!strict
-- Labels from localization keys. English is the source; Indonesian arrives in task D-14, and
-- Text.resolve is the only place that has to learn about it.
-- Each place registers its own strings: Text.register({ ["hud.score.label"] = "Shift score" }).

local Scale = require("./Scale")
local Style = require("./Style")

-- "some.key", a key with parameters, or raw text that is never translated (player names).
export type Content = string | { key: string, args: { [string]: any } } | { raw: string }

local Text = {}

local strings: { [string]: string } = {}

local function isStudio(): boolean
	return game:GetService("RunService"):IsStudio()
end

function Text.register(source: { [string]: string })
	for key, value in source do
		assert(strings[key] == nil or strings[key] == value, `text key "{key}" is registered twice`)
		strings[key] = value
	end
end

-- "{Points:int} more" + { Points = 3 } -> "3 more". Same parameter syntax as Roblox localization.
function Text.fill(template: string, args: { [string]: any }): string
	return (
		template:gsub("{(%w+):?%w*}", function(name)
			local value = args[name]
			assert(value ~= nil, `missing text parameter "{name}" in "{template}"`)
			return tostring(value)
		end)
	)
end

-- A missing key stops the game in Studio and shows the key itself on live servers.
function Text.resolve(content: Content): string
	if type(content) == "table" and (content :: any).raw then
		return (content :: any).raw
	end
	local key: string = if type(content) == "table" then (content :: any).key else content :: string
	local template = strings[key]
	if not template then
		assert(not isStudio(), `unknown text key "{key}"`)
		return key
	end
	return Text.fill(template, if type(content) == "table" then (content :: any).args else {})
end

function Text.set(label: TextLabel, content: Content)
	label.Text = Text.resolve(content)
end

-- The label grows with its text unless `props` sets another Size and AutomaticSize.
function Text.new(parent: Instance, content: Content, role: Style.TextRole, props: { [string]: any }?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = role
	label.BackgroundTransparency = 1
	label.Font = Style.text[role].font
	label.TextColor3 = Style.color.ink
	label.Size = UDim2.new()
	label.AutomaticSize = Enum.AutomaticSize.XY
	label.TextSize = Scale.textSize(role, 1)
	Text.set(label, content)
	for name, value in props or {} do
		(label :: any)[name] = value
	end
	label.Parent = parent
	Scale.watch(label, function(parentScale)
		label.TextSize = Scale.textSize(role, parentScale)
	end)
	return label
end

return Text

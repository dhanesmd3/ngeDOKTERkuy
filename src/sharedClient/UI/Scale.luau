--!strict
-- Screen size, safe area and the player's Text size and Button size settings.
-- Panels shrink with the screen (Scale.apply). Text and touch areas do not: they undo that
-- scale through Scale.watch, so they keep the real sizes from Style.

local Style = require("./Style")

export type Metrics = { factor: number, isPhone: boolean }

local DESIGN_HEIGHT = 720
local MIN_FACTOR, MAX_FACTOR = 0.7, 1.3
local PHONE_HEIGHT = 500 -- landscape phones are 360 to 440 points high, tablets start near 744

local Scale = {}

local textSetting, buttonSetting = 1, 1
local watchers: { [Instance]: (parentScale: number) -> () } = {}
local cameraConnected = false

function Scale.metrics(screenHeight: number): Metrics
	return {
		factor = math.clamp(screenHeight / DESIGN_HEIGHT, MIN_FACTOR, MAX_FACTOR),
		isPhone = screenHeight < PHONE_HEIGHT,
	}
end

function Scale.textPoints(role: Style.TextRole, isPhone: boolean, setting: number): number
	local style = Style.text[role]
	return math.round((if isPhone then style.phone else style.desktop) * setting)
end

function Scale.current(): Metrics
	local camera = workspace.CurrentCamera
	return Scale.metrics(if camera then camera.ViewportSize.Y else DESIGN_HEIGHT)
end

-- Product of every UIScale on `object` and its ancestors.
local function scaleOf(object: Instance): number
	local total = 1
	local node: Instance? = object
	while node and node:IsA("GuiObject") do
		local scale = node:FindFirstChildOfClass("UIScale")
		if scale then
			total *= scale.Scale
		end
		node = node.Parent
	end
	return total
end

local function refresh()
	-- Factors first (LayerCollector children), then everything that undoes them.
	for object, callback in table.clone(watchers) do
		if object:IsA("UIScale") then
			callback(1)
		end
	end
	for object, callback in table.clone(watchers) do
		if not object:IsA("UIScale") then
			callback(scaleOf(object))
		end
	end
end

-- Runs `callback` now-ish (after the current thread finished building the UI) and after every
-- change of screen or settings. Stops when `object` is destroyed.
function Scale.watch(object: Instance, callback: (parentScale: number) -> ())
	if not cameraConnected then
		cameraConnected = true
		local camera = workspace.CurrentCamera
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(refresh)
	end
	watchers[object] = callback
	object.Destroying:Once(function()
		watchers[object] = nil
	end)
	task.defer(function()
		if watchers[object] then
			callback(scaleOf(object))
		end
	end)
end

-- Makes a panel follow the screen height. Put it on the panel, not on the ScreenGui.
function Scale.apply(panel: GuiObject)
	local scale = Instance.new("UIScale")
	scale.Scale = Scale.current().factor
	scale.Parent = panel
	Scale.watch(scale, function()
		scale.Scale = Scale.current().factor
	end)
end

function Scale.textSize(role: Style.TextRole, parentScale: number): number
	return Scale.textPoints(role, Scale.current().isPhone, textSetting) / parentScale
end

-- Offset that is at least `points` on screen. Offsets are whole numbers and Roblox cuts the
-- decimals off, so this rounds up.
function Scale.atLeast(points: number, parentScale: number): number
	return math.ceil(points / parentScale)
end

function Scale.buttonSetting(): number
	return buttonSetting
end

-- 1, 1.2 or 1.4
function Scale.setTextSize(setting: number)
	textSetting = setting
	refresh()
end

-- 0.85, 1 or 1.2. Only thumb buttons (Button variant "Round") follow it.
function Scale.setButtonSize(setting: number)
	buttonSetting = setting
	refresh()
end

-- Every screen starts here. `fullBleed` is only for dark backdrops and screen frames.
function Scale.screen(name: string, order: number, fullBleed: boolean?): ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.DisplayOrder = order
	gui.ResetOnSpawn = false
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.ScreenInsets = if fullBleed then Enum.ScreenInsets.None else Enum.ScreenInsets.DeviceSafeInsets
	gui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
	return gui
end

return Scale

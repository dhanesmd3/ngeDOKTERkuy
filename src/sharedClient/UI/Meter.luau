--!strict
-- Bar for anything between 0 and 1. The caller decides what the levels mean through `bands`,
-- and every band has its own icon, so the state is readable without color.

local TweenService = game:GetService("TweenService")

local Icon = require("./Icon")
local Style = require("./Style")

-- The first band whose `upTo` is at least the value wins. Order them from low to high; the last is 1.
export type Band = { upTo: number, color: Color3, icon: Icon.Name }
export type Options = {
	bands: { Band },
	width: UDim,
	height: number?, -- default 18
	ticks: { number }?, -- marks on the bar, 0 to 1 (star thresholds)
}
export type Meter = { root: Frame, set: (value: number) -> () }

local FILL = TweenInfo.new(Style.animSeconds)

local Meter = {}

function Meter.bandFor(bands: { Band }, value: number): Band
	for _, band in bands do
		if value <= band.upTo then
			return band
		end
	end
	return bands[#bands]
end

function Meter.new(parent: Instance, options: Options): Meter
	local height = options.height or 18

	local root = Instance.new("Frame")
	root.Name = "Meter"
	root.BackgroundTransparency = 1
	root.Size = UDim2.new(options.width, UDim.new(0, height + 6))

	local first = Meter.bandFor(options.bands, 1)
	local icon = Icon.new(root, first.icon, height + 6)

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.BackgroundColor3 = Style.color.edge
	track.BorderSizePixel = 0
	track.AnchorPoint = Vector2.new(0, 0.5)
	track.Position = UDim2.new(0, height + 6 + Style.space.s, 0.5, 0)
	track.Size = UDim2.new(1, -(height + 6 + Style.space.s), 0, height)
	Style.round(track)
	Style.outline(track, Style.color.ink, 2)
	track.Parent = root

	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.BackgroundColor3 = first.color
	fill.BorderSizePixel = 0
	fill.Size = UDim2.fromScale(1, 1)
	Style.round(fill)
	fill.Parent = track

	for _, at in options.ticks or {} do
		local tick = Instance.new("Frame")
		tick.Name = "Tick"
		tick.BackgroundColor3 = Style.color.ink
		tick.BorderSizePixel = 0
		tick.AnchorPoint = Vector2.new(0.5, 0)
		tick.Position = UDim2.fromScale(at, 0)
		tick.Size = UDim2.new(0, 3, 1, 0)
		tick.ZIndex = 2
		tick.Parent = track
	end

	root.Parent = parent
	return {
		root = root,
		set = function(value: number)
			value = math.clamp(value, 0, 1)
			local band = Meter.bandFor(options.bands, value)
			icon.set(band.icon)
			TweenService:Create(fill, FILL, { Size = UDim2.fromScale(value, 1), BackgroundColor3 = band.color }):Play()
		end,
	}
end

return Meter

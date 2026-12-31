--!strict
-- 0 to 3 stars. Earned and missing stars differ in size as well as color.

local TweenService = game:GetService("TweenService")

local Icon = require("./Icon")
local Style = require("./Style")

export type StarRow = { root: Frame, set: (count: number, animate: boolean?) -> () }

local MAX = 3
local POP = TweenInfo.new(0.2, Enum.EasingStyle.Back)
local MISSING_SCALE = 0.7

local StarRow = {}

function StarRow.new(parent: Instance, size: number): StarRow
	local root = Instance.new("Frame")
	root.Name = "StarRow"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromOffset(size * MAX + Style.space.xs * (MAX - 1), size)

	local stars: { Icon.Icon } = {}
	for index = 1, MAX do
		local star = Icon.new(root, "star", size)
		star.root.AnchorPoint = Vector2.new(0.5, 0.5)
		star.root.Position = UDim2.new(0, (index - 1) * (size + Style.space.xs) + size / 2, 0.5, 0)
		stars[index] = star
	end

	local run = 0 -- a newer set() stops the older animation
	local function set(count: number, animate: boolean?)
		run += 1
		local thisRun = run
		local missing = UDim2.fromOffset(size * MISSING_SCALE, size * MISSING_SCALE)
		for index, star in stars do
			local earned = index <= count
			star.set("star", if earned and not animate then Style.color.primary else Style.color.edge)
			star.root.Size = if earned and not animate then UDim2.fromOffset(size, size) else missing
		end
		if animate then
			task.spawn(function()
				for index = 1, math.min(count, MAX) do
					task.wait(POP.Time)
					if run ~= thisRun or not root.Parent then
						return
					end
					stars[index].set("star", Style.color.primary)
					TweenService:Create(stars[index].root, POP, { Size = UDim2.fromOffset(size, size) }):Play()
				end
			end)
		end
	end
	set(0)
	root.Parent = parent
	return { root = root, set = set }
end

return StarRow

--!strict
-- Toy button: the face sinks when pressed. Works with mouse, touch and gamepad.
-- The touch area is never smaller than Style.minTouch real points, whatever the panel scale.

local TweenService = game:GetService("TweenService")

local Icon = require("./Icon")
local Scale = require("./Scale")
local Style = require("./Style")
local Text = require("./Text")

export type Options = {
	-- Primary: the one yellow action of a screen. Secondary: mint. Small: mint, low.
	-- Round: icon only, real points, follows the Button size setting (thumb buttons).
	variant: "Primary" | "Secondary" | "Small" | "Round",
	content: Text.Content?,
	icon: Icon.Name?,
	diameter: number?, -- Round only, default 56
	width: UDim?, -- default: as wide as the content
	onActivated: () -> (),
}
export type Button = {
	root: TextButton,
	setEnabled: (enabled: boolean) -> (),
	setLoading: (loading: boolean) -> (), -- ignores presses and shows moving dots
	setContent: (content: Text.Content) -> (),
}

local HEIGHT = { Primary = 56, Secondary = 56, Small = 40, Round = 56 }
local PRESS = TweenInfo.new(0.06)

local Button = {}

function Button.new(parent: Instance, options: Options): Button
	local variant = options.variant
	local isRound = variant == "Round"
	local enabled, loading = true, false

	local root = Instance.new("TextButton")
	root.Name = variant
	root.Text = ""
	root.AutoButtonColor = false
	root.BackgroundTransparency = 1

	local body = Instance.new("Frame") -- the darker bottom edge
	body.Name = "Edge"
	body.BorderSizePixel = 0
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Parent = root

	local face = Instance.new("Frame")
	face.Name = "Face"
	face.BorderSizePixel = 0
	face.Size = UDim2.new(1, 0, 1, -Style.edgeDepth)
	face.Parent = body

	local ring = Instance.new("Frame") -- gamepad focus
	ring.Name = "Focus"
	ring.BackgroundTransparency = 1
	ring.Position = UDim2.fromOffset(-3, -3)
	ring.Size = UDim2.new(1, 6, 1, 6)
	ring.Visible = false
	Style.outline(ring, Style.color.primary, Style.focusStroke)
	ring.Parent = body
	local focusLine = Style.outline(body, Style.color.ink, 3)
	focusLine.Enabled = false

	local radius = if isRound then nil else Style.corner.button
	Style.round(body, radius)
	Style.round(face, radius)
	Style.round(ring, if radius then radius + 3 else nil)

	local row = Instance.new("Frame")
	row.Name = "Content"
	row.BackgroundTransparency = 1
	row.AnchorPoint = Vector2.new(0.5, 0.5)
	row.Position = UDim2.fromScale(0.5, 0.5)
	row.AutomaticSize = Enum.AutomaticSize.XY
	row.Parent = face
	local layout = Style.list(row, Enum.FillDirection.Horizontal, Style.space.s)

	local icon = if options.icon then Icon.new(row, options.icon, 24) else nil
	local label = if options.content
		then Text.new(row, options.content, if variant == "Small" then "Body" else "Button", { LayoutOrder = 2 })
		else nil

	local dots = Instance.new("TextLabel")
	dots.Name = "Loading"
	dots.BackgroundTransparency = 1
	dots.Font = Style.text.Button.font
	dots.Size = UDim2.fromScale(1, 1)
	dots.Visible = false
	dots.Parent = face

	local function paint()
		local usable = enabled and not loading
		local isPrimary = variant == "Primary"
		body.BackgroundColor3 = if not enabled
			then Style.color.disabledEdge
			elseif isPrimary then Style.color.primaryEdge
			else Style.color.secondaryEdge
		face.BackgroundColor3 = if not enabled
			then Style.color.disabled
			elseif isPrimary then Style.color.primary
			else Style.color.secondary
		local textColor = if enabled then Style.color.ink else Style.color.disabledText
		if label then
			label.TextColor3 = textColor
		end
		if icon and options.icon then
			icon.set(options.icon, textColor)
		end
		dots.TextColor3 = textColor
		row.Visible = not loading
		dots.Visible = loading
		root.Interactable = usable
		root.Selectable = enabled
	end

	-- Size: undo the panel scale where real points matter.
	local parentScale = 1
	local function resize()
		local minTouch = Scale.atLeast(Style.minTouch, parentScale)
		local width: UDim
		local height: number
		if isRound then
			local diameter = Scale.atLeast((options.diameter or HEIGHT.Round) * Scale.buttonSetting(), parentScale)
			width, height = UDim.new(0, diameter), diameter
			if icon then
				icon.root.Size = UDim2.fromOffset(diameter * 0.45, diameter * 0.45)
			end
		else
			local content = layout.AbsoluteContentSize / parentScale
			height = math.ceil(math.max(HEIGHT[variant], content.Y + 2 * Style.space.s + Style.edgeDepth))
			width = options.width or UDim.new(0, math.ceil(math.max(content.X + 2 * Style.space.xl, minTouch)))
		end
		body.Size = UDim2.new(1, 0, 0, height)
		root.Size = UDim2.new(width, UDim.new(0, math.max(height, minTouch)))
		if isRound then
			root.Size = UDim2.fromOffset(math.max(height, minTouch), math.max(height, minTouch))
			body.Size = UDim2.fromOffset(height, height)
		end
		dots.TextSize = Scale.textSize("Button", parentScale)
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resize)

	root:GetPropertyChangedSignal("GuiState"):Connect(function()
		local pressed = root.GuiState == Enum.GuiState.Press
		TweenService:Create(face, PRESS, { Position = UDim2.fromOffset(0, if pressed then Style.pressDepth else 0) }):Play()
	end)
	root.SelectionImageObject = Instance.new("Frame") -- hides the default blue box
	;(root.SelectionImageObject :: Frame).BackgroundTransparency = 1
	root.SelectionGained:Connect(function()
		ring.Visible, focusLine.Enabled = true, true
	end)
	root.SelectionLost:Connect(function()
		ring.Visible, focusLine.Enabled = false, false
	end)
	root.Activated:Connect(function()
		if enabled and not loading then
			options.onActivated()
		end
	end)

	paint()
	root.Parent = parent
	Scale.watch(root, function(scale)
		parentScale = scale
		resize()
	end)

	return {
		root = root,
		setEnabled = function(value: boolean)
			enabled = value
			paint()
		end,
		setLoading = function(value: boolean)
			local starts = value and not loading
			loading = value
			paint()
			if starts then
				task.spawn(function()
					local count = 0
					while loading and root.Parent do
						count = count % 3 + 1
						dots.Text = string.rep("•", count)
						task.wait(0.35)
					end
				end)
			end
		end,
		setContent = function(content: Text.Content)
			assert(label, "this button has no text")
			Text.set(label, content)
		end,
	}
end

return Button

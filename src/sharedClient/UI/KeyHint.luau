--!strict
-- Picture of the button to press on the device in use. Changes the moment the player switches.

local UserInputService = game:GetService("UserInputService")

local Scale = require("./Scale")
local Style = require("./Style")
local Text = require("./Text")

export type Options = {
	key: Enum.KeyCode, -- keyboard
	button: Enum.KeyCode, -- gamepad
	touch: Text.Content?, -- name of the on-screen button; nil hides the hint on touch
}

local HEIGHT = 32

local KeyHint = {}

function KeyHint.new(parent: Instance, options: Options): Frame
	local root = Instance.new("Frame")
	root.Name = "KeyHint"
	root.BackgroundColor3 = Style.color.secondaryEdge
	root.BorderSizePixel = 0
	Style.round(root, 8)

	local face = Instance.new("Frame")
	face.Name = "Face"
	face.BackgroundColor3 = Style.color.secondary
	face.BorderSizePixel = 0
	face.Size = UDim2.new(1, 0, 1, -3)
	Style.round(face, 8)
	face.Parent = root

	local label = Text.new(face, { raw = "" }, "Button", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
	})
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(1, 1)
	image.ScaleType = Enum.ScaleType.Fit
	image.Parent = root

	local parentScale = 1
	local function resize()
		local height = math.max(HEIGHT, label.TextSize + 10)
		local textWidth = label.AbsoluteSize.X / parentScale
		root.Size = UDim2.fromOffset(if image.Visible then height else math.max(height, textWidth + 16), height)
	end

	local function show()
		local device = UserInputService.PreferredInput
		image.Visible = device == Enum.PreferredInput.Gamepad
		face.Visible = not image.Visible
		root.BackgroundTransparency = if image.Visible then 1 else 0
		root.Visible = device ~= Enum.PreferredInput.Touch or options.touch ~= nil
		if image.Visible then
			image.Image = UserInputService:GetImageForKeyCode(options.button)
		elseif device == Enum.PreferredInput.Touch then
			if options.touch then
				Text.set(label, options.touch)
			end
		else
			-- Shift, Space and similar keys have no printable character.
			local name = UserInputService:GetStringForKeyCode(options.key)
			label.Text = if name:match("%S") then name else (options.key.Name:gsub("^Left", ""):gsub("^Right", ""))
		end
		resize()
	end

	label:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	local connection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(show)
	root.Destroying:Once(function()
		connection:Disconnect()
	end)
	show()
	root.Parent = parent
	Scale.watch(root, function(scale)
		parentScale = scale
		resize()
	end)
	return root
end

return KeyHint

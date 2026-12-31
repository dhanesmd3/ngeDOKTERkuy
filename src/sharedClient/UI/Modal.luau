--!strict
-- Dark backdrop, panel, title and close button. Owns gamepad focus while it is open:
-- focus starts inside, cannot leave, and goes back to where it was. B closes.

local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Button = require("./Button")
local Card = require("./Card")
local Scale = require("./Scale")
local Style = require("./Style")
local Text = require("./Text")

export type Options = {
	title: Text.Content,
	size: Vector2, -- for a 720 high screen; shrinks to fit smaller ones
	onClose: (() -> ())?,
}
export type Modal = {
	body: ScrollingFrame, -- scrolls when Text size or a translation needs more room
	focus: (target: GuiObject) -> (), -- first focus for gamepads, default: the close button
	close: () -> (),
}

local ORDER = 50
local HEADER = 68
local CLOSE_DIAMETER = 56
local openCount = 0

local Modal = {}

function Modal.open(options: Options): Modal
	openCount += 1
	local order = ORDER + openCount * 2
	local backdropGui = Scale.screen("ModalBackdrop", order, true)
	local gui = Scale.screen("Modal", order + 1)
	local before = GuiService.SelectedObject

	local backdrop = Instance.new("TextButton") -- a button, so clicks do not reach the game
	backdrop.Text = ""
	backdrop.AutoButtonColor = false
	backdrop.Selectable = false
	backdrop.BackgroundColor3 = Style.color.ink
	backdrop.BackgroundTransparency = 1
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.Parent = backdropGui
	TweenService:Create(backdrop, TweenInfo.new(Style.animSeconds), { BackgroundTransparency = 0.45 }):Play()

	local panel = Card.new(gui, {
		kind = "Panel",
		size = UDim2.fromOffset(options.size.X, options.size.Y),
		position = UDim2.fromScale(0.5, 0.5),
		anchor = Vector2.new(0.5, 0.5),
	})
	Scale.apply(panel.root)
	Style.pad(panel.face, Style.space.xl, Style.space.l)
	panel.root.SelectionGroup = true
	panel.root.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
	panel.root.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
	panel.root.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
	panel.root.SelectionBehaviorRight = Enum.SelectionBehavior.Stop

	local title = Text.new(panel.face, options.title, "Title", {
		AutomaticSize = Enum.AutomaticSize.None,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	})

	local body = Instance.new("ScrollingFrame")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.CanvasSize = UDim2.new()
	body.AutomaticCanvasSize = Enum.AutomaticSize.Y
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.ScrollBarThickness = 6
	body.ScrollBarImageColor3 = Style.color.secondaryEdge
	body.Selectable = false
	body.Parent = panel.face

	local isOpen = true
	local connections: { RBXScriptConnection } = {}
	local function close()
		if not isOpen then
			return
		end
		isOpen = false
		openCount -= 1
		for _, connection in connections do
			connection:Disconnect()
		end
		backdropGui:Destroy()
		gui:Destroy()
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = if before and before:IsDescendantOf(game) then before else nil
		end
		if options.onClose then
			options.onClose()
		end
	end

	local closeButton = Button.new(panel.face, { variant = "Round", icon = "close", diameter = CLOSE_DIAMETER, onActivated = close })
	closeButton.root.AnchorPoint = Vector2.new(1, 0)
	closeButton.root.Position = UDim2.fromScale(1, 0)

	-- B closes the top modal only, and does not reach the game (B is also Dash).
	local context = Instance.new("InputContext")
	context.Priority = 1000 + order
	context.Sink = true
	local action = Instance.new("InputAction")
	action.Name = "Close"
	action.Type = Enum.InputActionType.Bool
	local binding = Instance.new("InputBinding")
	binding.KeyCode = Enum.KeyCode.ButtonB
	binding.Parent = action
	action.Parent = context
	context.Parent = gui
	table.insert(connections, action.Pressed:Connect(close))

	local firstFocus: GuiObject = closeButton.root
	local focusing = false
	local function applyFocus()
		if focusing then
			return
		end
		focusing = true
		task.spawn(function()
			-- Roblox refuses to select an object until the frame after it was first drawn.
			task.wait()
			task.wait()
			for _ = 1, 10 do
				task.wait()
				if not isOpen or UserInputService.PreferredInput ~= Enum.PreferredInput.Gamepad then
					break
				end
				GuiService.SelectedObject = firstFocus
				if GuiService.SelectedObject == firstFocus then
					break
				end
			end
			focusing = false
		end)
	end
	applyFocus()
	table.insert(connections, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(applyFocus))

	local scale = 1
	local function fit()
		local room = gui.AbsoluteSize / scale - Vector2.new(24, 24)
		local size = options.size:Min(room)
		panel.root.Size = UDim2.fromOffset(size.X, size.Y)

		-- On phones the panel reaches under Roblox's own top bar buttons: move the title past them.
		local topbar = GuiService.TopbarInset
		local corner = (gui.AbsoluteSize - size * scale) / 2
		local left = 0
		if corner.Y < topbar.Max.Y then
			left = math.max(0, (topbar.Min.X - corner.X) / scale - Style.space.m)
		end
		-- The close button keeps its real size, so on small panels it can be taller than HEADER.
		local header = math.max(HEADER, Scale.atLeast(CLOSE_DIAMETER * Scale.buttonSetting(), scale))
		title.Position = UDim2.fromOffset(left, 0)
		title.Size = UDim2.new(1, -(header + Style.space.m + left), 0, header)
		body.Position = UDim2.fromOffset(0, header + Style.space.s)
		body.Size = UDim2.new(1, 0, 1, -(header + Style.space.s))
	end
	Scale.watch(panel.root, function(parentScale)
		scale = parentScale
		fit()
	end)
	-- The ScreenGui gets its new size a moment after the viewport does.
	table.insert(connections, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit))
	table.insert(connections, GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fit))

	return {
		body = body,
		focus = function(target: GuiObject)
			firstFocus = target
			applyFocus()
		end,
		close = close,
	}
end

return Modal

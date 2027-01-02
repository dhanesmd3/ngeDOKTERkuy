--!strict
-- Small celebrations in the world: words that float up and confetti. Only on this screen.

local TweenService = game:GetService("TweenService")

local Style = require("./UI/Style")
local Text = require("./UI/Text")

local CONFETTI = 16

local Pops = {}

-- A part without any collision, for hints and effects.
function Pops.marker(shape: Enum.PartType, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = "Marker"
	part.Shape = shape
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.Neon
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery, part.CastShadow = false, false, false, false
	return part
end

function Pops.text(content: Text.Content, position: Vector3)
	local anchor = Pops.marker(Enum.PartType.Block, Vector3.one * 0.1, Style.color.paper)
	anchor.Transparency = 1
	anchor.Position = position + Vector3.new(0, 2, 0)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(7, 1.8)
	gui.AlwaysOnTop = true
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Style.text.Title.font
	label.TextScaled = true
	label.TextColor3 = Style.color.paper
	Style.outline(label, Style.color.ink, 3).ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
	Text.set(label, content)
	label.Parent = gui
	gui.Parent = anchor
	anchor.Parent = workspace
	TweenService:Create(anchor, TweenInfo.new(1), { Position = anchor.Position + Vector3.new(0, 2, 0) }):Play()
	task.delay(1.1, anchor.Destroy, anchor)
end

function Pops.confetti(position: Vector3)
	local colors = { Style.color.primary, Style.color.good, Style.color.sleep, Style.color.secondary }
	for index = 1, CONFETTI do
		local piece = Pops.marker(Enum.PartType.Block, Vector3.new(0.4, 0.08, 0.3), colors[index % #colors + 1])
		piece.Material = Enum.Material.SmoothPlastic
		piece.Position = position
		piece.Parent = workspace
		local turn = index / CONFETTI * 2 * math.pi
		local out = Vector3.new(math.cos(turn), 0, math.sin(turn)) * (2 + index % 3)
		local spin = CFrame.Angles(turn * 3, turn * 5, turn)
		local up = TweenService:Create(piece, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = CFrame.new(position + out * 0.6 + Vector3.new(0, 3, 0)) * spin,
		})
		up.Completed:Once(function()
			TweenService:Create(piece, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				CFrame = CFrame.new(position + out - Vector3.new(0, 1.5, 0)) * spin:Inverse(),
				Transparency = 1,
			}):Play()
		end)
		up:Play()
		task.delay(1.2, piece.Destroy, piece)
	end
end

return Pops

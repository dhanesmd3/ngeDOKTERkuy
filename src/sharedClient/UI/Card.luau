--!strict
-- White surface with a toy-plastic bottom edge. "Panel" = big, with an ink outline. "Card" = small.

local Style = require("./Style")

export type Options = {
	kind: "Panel" | "Card",
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	color: Color3?, -- face, default paper
	edge: Color3?,
}
-- Put content in `face`. Move and resize `root`.
export type Card = { root: Frame, face: Frame }

local Card = {}

function Card.new(parent: Instance, options: Options): Card
	local radius = if options.kind == "Panel" then Style.corner.panel else Style.corner.card

	local root = Instance.new("Frame")
	root.Name = options.kind
	root.BackgroundColor3 = options.edge or Style.color.edge
	root.BorderSizePixel = 0
	root.Size = options.size
	root.Position = options.position or UDim2.new()
	root.AnchorPoint = options.anchor or Vector2.zero
	Style.round(root, radius)
	if options.kind == "Panel" then
		Style.outline(root, Style.color.ink, Style.panelStroke)
	end

	local face = Instance.new("Frame")
	face.Name = "Face"
	face.BackgroundColor3 = options.color or Style.color.paper
	face.BorderSizePixel = 0
	face.Size = UDim2.new(1, 0, 1, -Style.edgeDepth)
	Style.round(face, radius)
	face.Parent = root

	root.Parent = parent
	return { root = root, face = face }
end

return Card

--!strict
-- The room as the player sees it: the models of the set over the server's plain blocks, and the parts that move.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Layout = require(ReplicatedStorage.Clinic.Layout)
local Models = require(script.Parent.Models)
local Ward = require(ReplicatedStorage.Clinic.Ward)

local FAN_TURNS = 0.7 -- per second
local DOOR_OPENS = 8 -- studs from the door to somebody who walks
local EXIT_OPENS = 9

local RoomView = {}

-- Moves `part` towards open (1) or closed (0) every frame.
type Leaf = { part: MeshPart, closed: CFrame, open: CFrame, share: number, isExit: boolean }

function RoomView.start()
	local names: { string } = {}
	for _, piece in Layout.pieces do
		if not table.find(names, piece.mesh) then
			table.insert(names, piece.mesh)
		end
	end
	if Models.load(names) > 0 then
		return -- the plain blocks stay
	end

	local view = Instance.new("Folder")
	view.Name = "RoomView"
	local leaves: { Leaf } = {}
	local blades: MeshPart, bladesAt: CFrame
	for _, piece in Layout.pieces do
		local where = CFrame.new(piece.x, 0, piece.z) * CFrame.Angles(0, math.rad(piece.yaw + 180), 0)
		local part = Models.copy(piece.mesh, where, Vector3.new(piece.stretch, 1, 1))
		part.Parent = view
		local isLeft = piece.mesh:match("LeafL$") ~= nil
		if piece.mesh == "Prop_ClinicFan_Blades" then
			blades, bladesAt = part, part.CFrame
		elseif piece.mesh:match("^ExitDoor_Leaf") then
			local hinge = where * CFrame.new(if isLeft then 3.4 else -3.4, 0, 0)
			local turn = CFrame.Angles(0, math.rad(if isLeft then 80 else -80), 0)
			local open = hinge * turn * hinge:ToObjectSpace(part.CFrame)
			table.insert(leaves, { part = part, closed = part.CFrame, open = open, share = 0, isExit = true })
		elseif piece.mesh:match("Door_Leaf") then
			local slide = CFrame.new(if isLeft then 1.35 else -1.35, 0, 0)
			table.insert(leaves, { part = part, closed = part.CFrame, open = part.CFrame * slide, share = 0, isExit = false })
		end
	end
	view.Parent = workspace
	for _, block in Ward.room():WaitForChild("Blocks"):GetChildren() do
		block.Transparency = 1
		block.CastShadow = false
	end

	RunService.PreRender:Connect(function(dt: number)
		blades.CFrame = bladesAt * CFrame.Angles(0, 0, os.clock() * FAN_TURNS * 2 * math.pi)
		local isSomebodyIn, isSomebodyOut = false, false
		for _, thing in Ward.things() do
			local body = thing:FindFirstChild("Body")
			if body and thing:GetAttribute("Kind") == "Patient" then
				local walks = thing:GetAttribute("WalkAt") ~= nil
				isSomebodyIn = isSomebodyIn or (walks and (body.Position - Layout.door).Magnitude < DOOR_OPENS)
				isSomebodyOut = isSomebodyOut or (not thing:GetAttribute("Bed") and (body.Position - Layout.exit.middle).Magnitude < EXIT_OPENS)
			end
		end
		for _, leaf in leaves do
			local goal = if leaf.isExit then isSomebodyOut else isSomebodyIn
			leaf.share += ((if goal then 1 else 0) - leaf.share) * (1 - math.exp(-dt * 9))
			leaf.part.CFrame = leaf.closed:Lerp(leaf.open, leaf.share)
		end
	end)
end

return RoomView

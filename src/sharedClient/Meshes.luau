--!strict
-- Loads the Blender models listed in Assets.meshes and puts them into a map.
-- A map marks its parts with attributes:
--   Mesh  on an invisible stand-in: the model's name. Size, place, color, name and attributes come from the stand-in.
--   For   on the same part: the group it belongs to.
--   Old   the group that replaces this part. Parts that players touch stay, invisible.
--   Show  the group that needs this part; invisible until then.
-- A group only changes when all its models are there, so a failed download leaves the old shapes in place.
-- Docs: docs/04-Seni/Pipeline-Blender.md §9.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Assets)

local LOAD_SECONDS = 15

local Meshes = {}

local loaded: { [string]: MeshPart } = {}

-- Server. Waits until every model has arrived or failed, but never longer than LOAD_SECONDS.
function Meshes.load()
	local waiting = 0
	for name, asset in Assets.meshes do
		waiting += 1
		task.spawn(function()
			local ok, result = pcall(function(): MeshPart
				return AssetService:CreateMeshPartAsync(Content.fromUri(asset.id), {
					CollisionFidelity = Enum.CollisionFidelity.Box,
					RenderFidelity = Enum.RenderFidelity.Automatic,
				})
			end)
			if ok then
				local part = result
				part.Name = name
				part.Size = asset.size
				part.Material = Enum.Material.SmoothPlastic
				part.Color = Color3.new(1, 1, 1) -- the colors are in the mesh
				part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
				loaded[name] = part
			else
				warn(`[Meshes] {name}: {result}`)
			end
			waiting -= 1
		end)
	end
	local started = os.clock()
	while waiting > 0 and os.clock() - started < LOAD_SECONDS do
		task.wait()
	end
end

function Meshes.has(name: string): boolean
	return loaded[name] ~= nil
end

function Meshes.copy(name: string): MeshPart
	return loaded[name]:Clone()
end

local function replace(standIn: BasePart, name: string)
	local part = Meshes.copy(name)
	part.Name = standIn.Name
	part.Size = standIn.Size
	part.CFrame = standIn.CFrame
	part.Color = standIn.Color
	part.Material = standIn.Material
	part.CastShadow = standIn.CastShadow
	part.Anchored = true
	for key, value in standIn:GetAttributes() do
		part:SetAttribute(key, value)
	end
	part.Parent = standIn.Parent
	standIn:Destroy()
end

local function retire(part: BasePart)
	if part.CanCollide or part:GetAttribute("Keep") then
		part.Transparency = 1
		part.CastShadow = false
	else
		part:Destroy()
	end
end

-- Server, after load(). Swaps every group of the map that is complete.
function Meshes.dress(map: Instance)
	local missing: { [string]: boolean } = {}
	local parts: { BasePart } = {}
	for _, thing in map:GetDescendants() do
		if thing:IsA("BasePart") then
			table.insert(parts, thing)
			local name = thing:GetAttribute("Mesh") :: string?
			if name and not loaded[name] then
				missing[thing:GetAttribute("For") :: string] = true
			end
		end
	end
	for _, part in parts do
		local name = part:GetAttribute("Mesh") :: string?
		local old = part:GetAttribute("Old") :: string?
		local show = part:GetAttribute("Show") :: string?
		if name and not missing[part:GetAttribute("For") :: string] then
			replace(part, name)
		elseif old and not missing[old] then
			retire(part)
		elseif show and not missing[show] then
			part.Transparency = 0
		end
	end
end

return Meshes

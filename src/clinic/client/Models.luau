--!strict
-- Models for this screen: uploaded ones from Assets.meshes, or, before they are imported, the same shapes built
-- from ReplicatedStorage.ClinicPreview (written by tools/blender/clinic/preview.py, Studio only).

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Assets)

type Model3D = { part: MeshPart, offset: Vector3 }

local LOAD_SECONDS = 20
local OPTIONS = { CollisionFidelity = Enum.CollisionFidelity.Box }

local Models = {}

local loaded: { [string]: Model3D } = {}

local function triples(numbers: { number }, make: (x: number, y: number, z: number) -> any): { any }
	local list = table.create(#numbers // 3)
	for index = 1, #numbers, 3 do
		table.insert(list, make(numbers[index], numbers[index + 1], numbers[index + 2]))
	end
	return list
end

-- `shape.t` holds nine numbers for every triangle: three corners, three normals, three colors, counted from 0.
local function build(shape: any): MeshPart
	local mesh = AssetService:CreateEditableMesh() :: EditableMesh
	local corners = triples(shape.v, function(x, y, z)
		return mesh:AddVertex(Vector3.new(x, y, z))
	end)
	local normals = triples(shape.n, function(x, y, z)
		return mesh:AddNormal(Vector3.new(x, y, z).Unit)
	end)
	local colors = triples(shape.c, function(r, g, b)
		return mesh:AddColor(Color3.fromRGB(r, g, b), 1)
	end)
	local t = shape.t
	for index = 1, #t, 9 do
		local a, b, c = t[index] + 1, t[index + 1] + 1, t[index + 2] + 1
		local face = mesh:AddTriangle(corners[a], corners[b], corners[c])
		mesh:SetFaceNormals(face, { normals[t[index + 3] + 1], normals[t[index + 4] + 1], normals[t[index + 5] + 1] })
		mesh:SetFaceColors(face, { colors[t[index + 6] + 1], colors[t[index + 7] + 1], colors[t[index + 8] + 1] })
	end
	-- A mesh that can still grow reserves room for the largest one, and only a few of those fit in memory.
	local small = AssetService:CreateEditableMeshAsync(Content.fromObject(mesh), { FixedSize = true })
	mesh:Destroy()
	return AssetService:CreateMeshPartAsync(Content.fromObject(small), OPTIONS)
end

-- One at a time, for the same reason.
local isBuilding = false
local function buildInTurn(shape: any): MeshPart
	while isBuilding do
		task.wait()
	end
	isBuilding = true
	local ok, result = pcall(build, shape)
	isBuilding = false
	assert(ok, result)
	return result :: any
end

local function load(name: string)
	local asset = (Assets.meshes :: any)[name]
	local preview = ReplicatedStorage:FindFirstChild("ClinicPreview")
	local shape = preview and preview:FindFirstChild(name)
	local part: MeshPart, size: Vector3, offset: Vector3
	if asset then
		part, size, offset = AssetService:CreateMeshPartAsync(Content.fromUri(asset.id), OPTIONS), asset.size, asset.offset
	elseif shape then
		local data = require(shape) :: any
		part, size, offset = buildInTurn(data), Vector3.new(table.unpack(data.size)), Vector3.new(table.unpack(data.offset))
	else
		error("not imported yet")
	end
	part.Name, part.Size = name, size
	part.Material = Enum.Material.SmoothPlastic
	part.Color = Color3.new(1, 1, 1) -- the colors are in the mesh
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	loaded[name] = { part = part, offset = offset }
end

-- Waits until all of them are there or failed. Returns how many are missing.
function Models.load(names: { string }): number
	local waiting, missing = 0, 0
	for _, name in names do
		if not loaded[name] then
			waiting += 1
			task.spawn(function()
				local ok, problem = pcall(load, name)
				if not ok then
					missing += 1
					warn(`[Clinic] {name}: {problem}`)
				end
				waiting -= 1
			end)
		end
	end
	local started = os.clock()
	while waiting > 0 and os.clock() - started < LOAD_SECONDS do
		task.wait()
	end
	return missing + waiting
end

function Models.has(name: string): boolean
	return loaded[name] ~= nil
end

-- A copy with its zero point at `where`. Models look to -Z, like characters.
function Models.copy(name: string, where: CFrame, scale: Vector3): MeshPart
	local model = loaded[name]
	local part = model.part:Clone()
	part.Size *= scale
	part.CFrame = where * CFrame.new(model.offset * scale)
	return part
end

return Models

--!strict
-- Loads every ModuleScript in a folder and indexes it by `id`.
-- Adding a machine, task, event or level is adding a file; no list to edit.

local ModuleFolder = {}

function ModuleFolder.load(folder: Instance): { [string]: any }
	local modules: { [string]: any } = {}
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			local module = (require :: any)(child)
			assert(
				type(module) == "table" and module.id == child.Name,
				`{child:GetFullName()} must return a table with id = "{child.Name}"`
			)
			modules[child.Name] = module
		end
	end
	return modules
end

return ModuleFolder

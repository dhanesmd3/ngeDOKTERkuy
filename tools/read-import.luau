-- Command Bar in Studio, with the import still in the Workspace: prints one line per mesh.
-- Save the lines as build/impor/hasil.txt and run: node tools/read-import.mjs build/impor/hasil.txt
local lines = {}
for _, mesh in workspace:FindFirstChild("Lobby_Pack"):GetDescendants() do
	if mesh:IsA("MeshPart") then
		local numbers = { mesh.Size.X, mesh.Size.Y, mesh.Size.Z, mesh.CFrame:GetComponents() }
		table.insert(lines, mesh.Name .. "|" .. mesh.MeshId .. "|" .. table.concat(numbers, "|"))
	end
end
print(table.concat(lines, "\n"))
return table.concat(lines, "\n")

local Config = require("@s/core/config")
local protected = {
	Collectibles = true,
	Particles = true,
	Toys = true,
	Planters = true,
	Sprouts = true,
	Honeycombs = true,
	Bees = true,
	Monsters = true,
	NPCs = true,
	Camera = true,
}
local function eligible(item)
	local parent = item
	while parent and parent ~= workspace do
		if
			protected[parent.Name]
			or parent:IsA("Camera")
			or (parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid"))
		then
			return false
		end
		parent = parent.Parent
	end
	return parent == workspace
end

return function(screen)
	local cfg = Config.State
	local saved = {}
	local removed
	local generation, connection = 0, nil
	local function set(item, key, value)
		local old = item[key]
		if old == value then
			return
		end
		item[key] = value
		saved[item] = saved[item] or {}
		saved[item][key] = { old, value }
	end
	local function flatten(item)
		if item:IsA("BasePart") then
			if not item.Anchored or item:IsA("Terrain") or not eligible(item) then
				return
			end
			if cfg.potato_material then
				set(item, "Material", Enum.Material.Plastic)
				set(item, "Reflectance", 0)
			end
			if cfg.potato_shadows then
				set(item, "CastShadow", false)
			end
			if cfg.potato_mesh and item:IsA("MeshPart") then
				set(item, "TextureID", "")
			end
		elseif item:IsA("Decal") or item:IsA("Texture") or item:IsA("SpecialMesh") then
			local part = item.Parent
			if not part or not part:IsA("BasePart") or not part.Anchored or not eligible(item) then
				return
			end
			if item:IsA("SpecialMesh") then
				if cfg.potato_mesh then
					set(item, "TextureId", "")
				end
			elseif cfg.potato_decals and item.Texture ~= "rbxassetid://3581259086" then
				set(item, "Transparency", 1)
			end
		end
	end
	local function restoreItem(item)
		local props = saved[item]
		if not props then
			return
		end
		saved[item] = nil
		for key, pair in props do
			pcall(function()
				if item[key] == pair[2] then
					item[key] = pair[1]
				end
			end)
		end
	end
	local function restore()
		generation += 1
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if removed then
			removed:Disconnect()
			removed = nil
		end
		for item in saved do
			restoreItem(item)
		end
		table.clear(saved)
	end
	local function apply()
		restore()
		if not cfg.hide_textures then
			return
		end
		local version = generation
		task.defer(function()
			if version ~= generation then
				return
			end
			require("@s/features/ai/field_plot").Capture(workspace:FindFirstChild("Flowers"))
			if version ~= generation then
				return
			end
			removed = workspace.DescendantRemoving:Connect(restoreItem)
			connection = workspace.DescendantAdded:Connect(function(item)
				if version == generation then
					pcall(flatten, item)
				end
			end)
			for i, item in workspace:GetDescendants() do
				if version ~= generation then
					return
				end
				pcall(flatten, item)
				if i % 350 == 0 then
					task.wait()
				end
			end
		end)
	end
	for _, id in { "hide_textures", "potato_material", "potato_mesh", "potato_decals", "potato_shadows" } do
		screen.Destroying:Once(Config.Subscribe(id, apply))
	end
	screen.Destroying:Once(restore)
	apply()
end

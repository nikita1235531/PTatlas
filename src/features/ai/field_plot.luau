-- Keep original zone extents. Walking margins would clip the outer flowers.
local saved = nil
local function read(part)
	local decal = part:FindFirstChildWhichIsA("Decal") or part:FindFirstChildWhichIsA("Texture")
	local mesh = part:FindFirstChildWhichIsA("SpecialMesh")
	local image = if decal then decal.Texture elseif mesh then mesh.TextureId
		elseif part:IsA("MeshPart") then part.TextureID else ""
	return { pos = part.Position, color = part.Color, image = image,
		tint = if decal then decal.Color3 else nil, width = part.Size.X, depth = part.Size.Z }
end
local function capture(root)
	if saved or not root then return end
	saved = {}
	for _, part in root:GetDescendants() do
		if part:IsA("BasePart") then table.insert(saved, read(part)) end
	end
end
local function inside(pos, center, size)
	return math.abs(pos.X - center.X) <= size.X / 2 and math.abs(pos.Z - center.Z) <= size.Z / 2
		and math.abs(pos.Y - center.Y) <= 16
end
local function flowers(root, center, size)
	local list = {}
	if saved then
		for _, data in saved do
			if inside(data.pos, center, size) then table.insert(list, data) end
		end
	elseif root then
		for _, part in root:GetDescendants() do
			if part:IsA("BasePart") and inside(part.Position, center, size) then
				table.insert(list, read(part))
			end
		end
	end
	return list
end
local function layout(center, size, width, height)
	local scale = math.min(math.max(1, width - 24) / size.X, math.max(1, height - 24) / size.Z)
	local function project(pos)
		local x = math.clamp(pos.X - center.X, -size.X/2, size.X/2)
		local z = math.clamp(pos.Z - center.Z, -size.Z/2, size.Z/2)
		return width / 2 + scale * x, height / 2 + scale * z
	end
	return project, scale
end
local function tokens(items, field, center, size, now, visit)
	for _, token in items.TokensIdMap do
		if token.Field == field and token.End > now then visit(token, false) end
	end
	for _, token in items.DupedIdMap do
		if token.End > now and (token.Field == field or not token.Field and inside(token.Position, center, size)) then
			visit(token, true)
		end
	end
end
return { Capture = capture, Flowers = flowers, Layout = layout, Tokens = tokens }

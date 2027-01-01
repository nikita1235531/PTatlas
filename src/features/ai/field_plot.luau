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
-- Match samples and map tiles by the flower's actual center, independent of zoom.
local plots={}
local function key(pos)
	return math.round(pos.X*100).."/"..math.round(pos.Z*100)
end
local function lookup(field,pos)
	local plot=plots[field]
	if not plot then return end
	local nearest,best=nil,math.huge
	for _,entry in plot.grid[math.floor(pos.X/4)*65536+math.floor(pos.Z/4)] or {} do
		local cell=entry.cell
		local x,z=pos.X-cell.pos.X,pos.Z-cell.pos.Z
		if math.abs(x)<=cell.width/2 and math.abs(z)<=cell.depth/2 and x*x+z*z<best then
			best,nearest=x*x+z*z,entry.row
		end
	end
	return nearest
end
local function sample(field,root,center,size,pos,dt,gain,now)
	local plot=plots[field]
	if not plot or not next(plot.grid) and now>=plot.retry then
		plot={grid={},rows={},retry=now+10,version=0}
		plots[field]=plot
		for _,cell in flowers(root,center,size) do
			local id=key(cell.pos)
			local row={pos=cell.pos,time=0,honey=0,rate=0}
			plot.rows[id]=row
			for x=math.floor((cell.pos.X-cell.width/2)/4),math.floor((cell.pos.X+cell.width/2)/4) do
				for z=math.floor((cell.pos.Z-cell.depth/2)/4),math.floor((cell.pos.Z+cell.depth/2)/4) do
					local k=x*65536+z
					plot.grid[k]=plot.grid[k] or {}
					table.insert(plot.grid[k],{cell=cell,row=row})
				end
			end
		end
	end
	local nearest=lookup(field,pos)
	if not nearest then return end
	nearest.time+=dt
	nearest.honey+=gain
	nearest.rate=60*nearest.honey/nearest.time
	plot.version+=1
	return nearest
end
return { Capture = capture, Archived = function() return saved end, Flowers = flowers, Layout = layout, Tokens = tokens,
	Sample=sample,Lookup=lookup,Plots=plots,Key=key,Reset=function() table.clear(plots) end }

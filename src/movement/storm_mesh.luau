-- Storm Shadow Ukraine by Viktor_, CC BY 4.0. See storm_data and README.
local data = require("@s/movement/storm_data")
local scale = 3
local function unpackData(value)
	local codec = game:GetService("EncodingService")
	return codec:DecompressBuffer(codec:Base64Decode(buffer.fromstring(value)), Enum.CompressionAlgorithm.Zstd)
end

local function fill(mesh, bytes)
	local vertex, normal, uv = {}, {}, {}
	assert(buffer.len(bytes) == data.Vertices*13 + data.Faces*6)
	for i=0,data.Vertices-1 do
		local at = i*13
		vertex[i] = mesh:AddVertex(Vector3.new(buffer.readi16(bytes,at),buffer.readi16(bytes,at+2),buffer.readi16(bytes,at+4)) / 7500)
		normal[i] = mesh:AddNormal(Vector3.new(buffer.readi8(bytes,at+6),buffer.readi8(bytes,at+7),buffer.readi8(bytes,at+8)).Unit)
		uv[i] = mesh:AddUV(Vector2.new(buffer.readu16(bytes,at+9),buffer.readu16(bytes,at+11)) / 65535)
		if i % 1024 == 1023 then task.wait() end
	end
	for i=0,data.Faces-1 do
		local at = data.Vertices*13 + i*6
		local a,b,c = buffer.readu16(bytes,at),buffer.readu16(bytes,at+2),buffer.readu16(bytes,at+4)
		local face = mesh:AddTriangle(vertex[a],vertex[b],vertex[c])
		mesh:SetFaceUVs(face,{uv[a],uv[b],uv[c]})
		mesh:SetFaceNormals(face,{normal[a],normal[b],normal[c]})
		if i % 1024 == 1023 then task.wait() end
	end
end

local started, failed, part = false, false, nil
local function preload()
	if started then return end
	started = true
	task.spawn(function()
		local ok, err = pcall(function()
			local service = game:GetService("AssetService")
			local mesh = assert(service:CreateEditableMesh(), "Mesh unavailable")
			fill(mesh, unpackData(data.Mesh))
			local result = service:CreateMeshPartAsync(Content.fromObject(mesh), {CollisionFidelity=Enum.CollisionFidelity.Box})
			result.Size = result.Size * scale
			result.Name = "Storm Shadow Ukraine"
			result.Anchored, result.CanCollide, result.CanTouch, result.CanQuery = true,false,false,false
			result.CastShadow = false
			result.Material = Enum.Material.SmoothPlastic
			local textured = pcall(function()
				local size = Vector2.new(512,512)
				local image = assert(service:CreateEditableImage({Size=size}))
				image:WritePixelsBuffer(Vector2.zero,size,unpackData(data.Pixels))
				result.TextureContent = Content.fromObject(image)
			end)
			result.Color = if textured then Color3.new(1,1,1) else Color3.fromRGB(105,119,122)
			part = result
		end)
		if not ok then
			failed = true
			warn("Storm Shadow: using simplified model",err)
		end
	end)
end
return { Preload=preload, Get=function() return part, failed end, Fill=fill, Scale=scale }

-- Share the same embedded texture between the intro, dashboard and glitch strips.
const atlas = require("@s/library/elements/bee_atlas")
local texture: EditableImage?
local asset: string?
local unavailable = false

const function createTexture()
	const encoding = game:GetService("EncodingService")
	const compressed = encoding:Base64Decode(buffer.fromstring(atlas.Pixels))
	const pixels = encoding:DecompressBuffer(compressed, Enum.CompressionAlgorithm.Zstd)
	const size = Vector2.new(atlas.SheetWidth, atlas.SheetHeight)
	if buffer.len(pixels) ~= size.X * size.Y * 4 then return nil end
	const image = game:GetService("AssetService"):CreateEditableImage({Size = size})
	if image then image:WritePixelsBuffer(Vector2.zero, size, pixels) end
	return image
end

const function localAsset()
	const path = "atlas/universe-bees.png"
	const bytes = if type(base64_decode) == "function" then base64_decode(atlas.Png)
		else buffer.tostring(game:GetService("EncodingService"):Base64Decode(buffer.fromstring(atlas.Png)))
	if not isfolder("atlas") then makefolder("atlas") end
	if not isfile(path) or readfile(path) ~= bytes then writefile(path, bytes) end
	return getcustomasset(path)
end

return function(label: ImageLabel): boolean
	if unavailable then return false end
	if not asset then
		const ok = pcall(function()
			if not texture then texture = createTexture() end
			if texture then label.ImageContent = Content.fromObject(texture) end
		end)
		if ok and texture then return true end
		const loaded, uri = pcall(localAsset)
		if not loaded or type(uri) ~= "string" or uri == "" then
			unavailable = true
			warn("Digital Bee: neither EditableImage nor local image assets are available")
			return false
		end
		asset = uri
	end
	label.Image = asset
	return true
end

const Utils = require("@s/library/utils")
const atlas = require("@s/library/elements/field_atlas")
const embedded = require("@s/library/elements/embedded_texture")
const bind = embedded(atlas, "atlas/universe-fields.png")

return function(parent,icon,name)
	local i = table.find(atlas.Fields,name)
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Size = UDim2.fromOffset(23,23)
	icon.Position = UDim2.fromOffset(38,10)
	if not i then return end
	local cover = Instance.new("ImageLabel")
	cover.Name = "Landscape"
	cover.Size = UDim2.fromOffset(56,32)
	cover.Position = UDim2.fromOffset(21,6)
	cover.BackgroundColor3 = Utils.ObjectColor
	cover.BorderSizePixel = 0
	cover.ImageRectSize = Vector2.new(128,72)
	cover.ImageRectOffset = Vector2.new((i-1)%4*128,math.floor((i-1)/4)*72)
	Utils.AddCorner(cover,7)
	if not bind(cover) then cover:Destroy() return end
	cover.Parent = parent
	local badge = Instance.new("Frame")
	badge.BackgroundColor3 = Utils.BackgroundColor
	badge.BorderSizePixel = 0
	badge.ZIndex = 2
	badge.Size = UDim2.fromOffset(20,20)
	badge.Position = UDim2.fromOffset(62,21)
	Utils.AddCorner(badge,10)
	badge.Parent = parent
	icon.Size = UDim2.fromOffset(16,16)
	icon.Position = UDim2.fromOffset(64,23)
	icon.ZIndex = 3
end
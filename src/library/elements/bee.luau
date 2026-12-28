-- Scalable monochrome bee for the session card.
const Utils = require("@s/library/utils")

return function(parent: GuiObject, size: number)
	const bee = Instance.new("Frame")
	bee.Name = "Bee"
	bee.BackgroundTransparency = 1
	bee.Size = UDim2.fromOffset(size, size)

	const function part(x: number, y: number, w: number, h: number, shade: number, angle: number?)
		const shape = Instance.new("Frame")
		shape.AnchorPoint = Vector2.new(0.5, 0.5)
		shape.Position = UDim2.fromScale(x / 80, y / 80)
		shape.Size = UDim2.fromScale(w / 80, h / 80)
		shape.BackgroundColor3 = Color3.new(shade, shade, shade)
		shape.BorderSizePixel = 0
		shape.Rotation = angle or 0
		Utils.AddCorner(shape, math.min(w, h) * 0.45)
		shape.Parent = bee
		return shape
	end

	for _, side in { -1, 1 } do
		part(40 + side * 23, 40, 20, 33, 1, side * 42).BackgroundTransparency = 0.18
		part(40 + side * 24, 53, 14, 20, 0.72, -side * 49)
		part(40 + side * 9, 18, 2, 14, 1, side * 32)
		part(40 + side * 13, 11, 5, 5, 1)
	end
	part(40, 67, 8, 8, 0.06, 45)
	part(40, 50, 33, 36, 0.06)
	part(40, 50, 33, 6, 1)
	part(40, 61, 26, 5, 0.9)
	part(40, 32, 38, 29, 1)
	for _, x in { 32, 48 } do
		part(x, 32, 5, 8, 0.04)
		part(x - 1, 30, 2, 2, 1)
	end
	part(40, 39, 6, 2, 0.1)
	bee.Parent = parent
	return bee
end

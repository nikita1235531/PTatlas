-- PT monogram on a 64-unit grid. No upload or asset-loading delay.
const Utils = require("@s/library/utils")
const HONEY = Color3.fromHex("FFBE3C")
const ICE = Color3.fromHex("ECE6FF")
const VIOLET = Color3.fromHex("AE94FF")

return function(parent: GuiObject, size: number)
	const logo = Instance.new("Frame")
	logo.Name = "PTatlas"
	logo.BackgroundTransparency = 1
	logo.Size = UDim2.fromOffset(size, size)

	const function part(color: Color3, x: number, y: number, w: number, h: number)
		const frame = Instance.new("Frame")
		frame.BackgroundColor3 = color
		frame.BorderSizePixel = 0
		frame.Position = UDim2.fromScale(x / 64, y / 64)
		frame.Size = UDim2.fromScale(w / 64, h / 64)
		frame.Parent = logo
		return frame
	end

	const function edge(a: number, b: number, x: number, y: number)
		const dx, dy = x - a, y - b
		const line = part(HONEY, (a + x) / 2, (b + y) / 2, math.sqrt(dx * dx + dy * dy) + 5, 5)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Rotation = math.deg(math.atan2(dy, dx))
		Utils.AddCorner(line, size / 20)
	end
	edge(32, 4, 56, 18)
	edge(56, 18, 56, 46)
	edge(56, 46, 32, 60)
	edge(32, 60, 8, 46)
	edge(8, 46, 8, 18)
	edge(8, 18, 32, 4)

	part(ICE, 15, 21, 6, 23)
	part(ICE, 20, 21, 9, 5)
	part(ICE, 27, 24, 5, 10)
	part(ICE, 20, 32, 9, 5)
	-- The two small diamonds bevel the outer corners of the P.
	for _, y in { 24, 34 } do
		const join = part(ICE, 29, y, math.sqrt(18), math.sqrt(18))
		join.AnchorPoint = Vector2.new(0.5, 0.5)
		join.Rotation = 45
	end
	part(VIOLET, 35, 21, 15, 5)
	part(VIOLET, 40, 25, 6, 19)
	logo.Parent = parent
	return logo
end

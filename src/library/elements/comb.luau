-- Pointy-topped hexagons are drawn locally, behind the bee.
return function(parent: GuiObject)
	const pattern = Instance.new("Frame")
	pattern.Size = UDim2.fromOffset(168, 110)
	pattern.Position = UDim2.new(1, -168, 0, -4)
	pattern.BackgroundTransparency = 1
	pattern.Parent = parent
	for column = 0, 4 do
		for row = 0, 2 do
			for i = 0, 5 do
				const a = math.rad(i * 60)
				const edge = Instance.new("Frame")
				edge.AnchorPoint = Vector2.new(0.5, 0.5)
				edge.BackgroundColor3 = Color3.new(1,1,1)
				edge.BackgroundTransparency = 0.97 - 0.014 * column
				edge.BorderSizePixel = 0
				edge.Size = UDim2.fromOffset(20, 1)
				edge.Position = UDim2.fromOffset(20 + 36 * column + row % 2 * 18 + math.cos(a) * 17, 22 + 31 * row + math.sin(a) * 17)
				edge.Rotation = 90 + 60 * i
				edge.Parent = pattern
			end
		end
	end
	return pattern
end

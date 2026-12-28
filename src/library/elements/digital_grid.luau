-- A fading pixel grid behind the 3D model. No per-frame work.
return function(parent: GuiObject)
	const pattern = Instance.new("Frame")
	pattern.Name = "DigitalGrid"
	pattern.Size = UDim2.fromOffset(180, 100)
	pattern.Position = UDim2.new(1, -180, 0, 0)
	pattern.BackgroundTransparency = 1
	pattern.Parent = parent
	const function pixel(x: number, y: number, w: number, h: number, color: string, opacity: number)
		const edge = Instance.new("Frame")
		edge.BackgroundColor3 = Color3.fromHex(color)
		edge.BackgroundTransparency = 1 - opacity
		edge.BorderSizePixel = 0
		edge.Size = UDim2.fromOffset(w, h)
		edge.Position = UDim2.fromOffset(x, y)
		edge.Parent = pattern
	end
	for col = 1, 11 do
		pixel(col * 16, 0, 1, 100, "99DEFF", 0.012 * col)
		for row = 1, 6 do
			pixel(col * 16 - 16, row * 16, 16, 1, "99DEFF", 0.012 * col)
		end
	end
	for _, cell in {{4,2},{6,5},{8,1},{10,4},{3,4},{10,1}} do
		pixel(16 * cell[1] - 2, 16 * cell[2] - 2, 5, 5, if cell[1] == 6 then "FF66F7" else "A1EEFF", 0.65)
	end
	return pattern
end

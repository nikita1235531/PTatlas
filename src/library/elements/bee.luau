const motion = require("@s/library/motion")
const atlas = require("@s/library/elements/bee_atlas")
const bind = require("@s/library/elements/bee_texture")

-- Horizontal bands in the sprite's own pixel coordinates: top, height, displacement.
const bands = { {63, 8, 0.028}, {107, 13, -0.037}, {149, 6, 0.022} }
const TURN = TweenInfo.new(0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

return function(parent: GuiObject, size: number, static: boolean?)
	-- The hit area never turns or moves with the artwork.
	const bee = Instance.new("Frame")
	bee.Name = "DigitalBee"
	bee.BackgroundTransparency = 1
	bee.Size = UDim2.fromOffset(math.floor(size * 1.5), size)
	const art = Instance.new("ImageLabel")
	art.Name = "Sprite"
	art.BackgroundTransparency = 1
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromScale(0.5, 0.5)
	art.Size = UDim2.fromScale(0.96, 0.96 * 1.5 * atlas.Height / atlas.Width)
	art.ImageRectSize = Vector2.new(atlas.Width, atlas.Height)
	art.Parent = bee
	bee.Parent = parent
	if not bind(art) or static then return bee, art end

	const strips: {ImageLabel} = {}
	for i, band in bands do
		const strip = Instance.new("ImageLabel")
		strip.BackgroundTransparency = 1
		strip.Name = "Scanline"
		strip.Size = UDim2.fromScale(1, band[2] / atlas.Height)
		strip.ImageRectSize = Vector2.new(atlas.Width, band[2])
		strip.ImageTransparency = 0.16
		strip.ImageColor3 = if i == 2 then Color3.fromHex("FFA2F3") else Color3.fromHex("89FFFF")
		strip.Visible = false
		strip.ZIndex = art.ZIndex + 1
		bind(strip)
		strip.Parent = art
		strips[i] = strip
	end

	local generation = 0
	local active = false
	const function glitch(shift: number, row: number)
		for i, strip in strips do
			const band = bands[i]
			strip.Visible = shift ~= 0
			strip.Position = UDim2.fromScale(shift * band[3], band[1] / atlas.Height)
			strip.ImageRectOffset = Vector2.new(0, row + band[1])
		end
	end
	const function hover(value: boolean)
		if value == active then return end
		active = value
		generation += 1
		const ticket = generation
		const animate = value and motion.Enabled()
		motion.Play(art, TURN, {Rotation = if animate then -5 else 0})
		if not animate then
			glitch(0, 0)
			art.ImageRectOffset = Vector2.new(0, if value then atlas.Height else 0)
			return
		end
		glitch(1, atlas.Height)
		task.delay(0.045, function()
			if ticket ~= generation then return end
			art.ImageRectOffset = Vector2.new(0, atlas.Height)
			glitch(-0.7, 0)
			task.delay(0.055, function()
				if ticket == generation then glitch(0, 0) end
			end)
		end)
	end
	bee.MouseEnter:Connect(function() hover(true) end)
	bee.MouseLeave:Connect(function() hover(false) end)
	bee.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then hover(true) end
	end)
	bee.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then hover(false) end
	end)
	bee.AncestryChanged:Connect(function()
		if not bee:IsDescendantOf(game) then hover(false) end
	end)
	bee.Destroying:Once(function() generation += 1 end)
	return bee, art
end

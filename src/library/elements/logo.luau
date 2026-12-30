const FADE = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const Mode = require("@s/library/elements/logo_mode")
const white = Color3.new(1, 1, 1)
const ice = Color3.fromHex("99E8FF")
const blue = Color3.fromRGB(0, 50, 160)
const red = Color3.fromRGB(218, 41, 28)
const stripes = ColorSequence.new({
	ColorSequenceKeypoint.new(0, white),
	ColorSequenceKeypoint.new(0.333, white),
	ColorSequenceKeypoint.new(0.334, blue),
	ColorSequenceKeypoint.new(0.666, blue),
	ColorSequenceKeypoint.new(0.667, red),
	ColorSequenceKeypoint.new(1, red),
})

return function(parent: GuiObject, size: number)
	const logo = Instance.new("Frame")
	logo.Name = "Universe"
	logo.BackgroundTransparency = 1
	logo.Size = UDim2.fromOffset(size, size)
	-- The same 100-unit grid as assets/Universe.svg. Keep the root unrotated
	-- so the HUD can position it without rotating the surrounding controls.
	local function block(parent, name, x, y, w, h, color, radius, angle)
		local part = Instance.new("Frame")
		part.Name = name
		part.BorderSizePixel = 0
		part.BackgroundColor3 = color
		part.Position = UDim2.fromScale(x/100, y/100)
		part.Size = UDim2.fromScale(w/100, h/100)
		part.Rotation = angle or 0
		if radius then
			Instance.new("UICorner", part).CornerRadius = UDim.new(radius/math.min(w,h), 0)
		end
		part.Parent = parent
		return part
	end
	local bee = block(logo,"Bee",0,0,100,100,white,nil,10)
	bee.BackgroundTransparency = 1
	block(bee,"WingL",1,33,26,14,ice,4,22)
	block(bee,"WingR",73,33,26,14,ice,4,-22)
	block(bee,"FinL",7,51,20,10,ice,3,-12)
	block(bee,"FinR",73,51,20,10,ice,3,12)
	block(bee,"Base",20,20,60,64,Color3.fromHex("281673"),10)
	local face = block(bee,"Face",20,16,60,62,white,10)
	local sky = Instance.new("UIGradient", face)
	sky.Rotation = 55
	sky.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 206, 251)),
		ColorSequenceKeypoint.new(0.47, Color3.fromRGB(76, 80, 219)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(68, 22, 143)),
	})
	local overlay = block(bee,"Tricolor",20,16,60,62,white,10)
	local flag = Mode.Active()
	overlay.BackgroundTransparency = if flag then 0 else 1
	local gradient = Instance.new("UIGradient",overlay)
	gradient.Color = stripes
	gradient.Rotation = 90

	local pixels = {
		block(bee,"EyeL",32,31,10,10,white),
		block(bee,"EyeR",58,31,10,10,white),
		block(bee,"SmileL",31,48,9,12,white),
		block(bee,"SmileR",60,48,9,12,white),
		block(bee,"Smile",37,57,26,9,white),
	}
	local function paint()
		for i, pixel in pixels do
			pixel.BackgroundColor3 = if flag and i<=2 then Color3.fromHex("070B19") else white
		end
	end
	paint()
	local function render()
		if flag == Mode.Active() then return end
		flag = Mode.Active()
		paint()
		require("@s/library/motion").Play(overlay, FADE, { BackgroundTransparency = if flag then 0 else 1 })
	end
	logo.Destroying:Once(Mode.Watch(render))
	logo.Parent = parent
	return logo
end

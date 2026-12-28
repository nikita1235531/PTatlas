const Mode = require("@s/library/elements/logo_mode")
const white = Color3.new(1,1,1)
const ink = Color3.fromRGB(12,12,12)
const silver = ColorSequence.new(white, Color3.fromRGB(192,192,192))
const blue = Color3.fromRGB(0,50,160)
const red = Color3.fromRGB(218,41,28)
const stripes = ColorSequence.new({
	ColorSequenceKeypoint.new(0,white),
	ColorSequenceKeypoint.new(0.333,white),
	ColorSequenceKeypoint.new(0.334,blue),
	ColorSequenceKeypoint.new(0.666,blue),
	ColorSequenceKeypoint.new(0.667,red),
	ColorSequenceKeypoint.new(1,red),
})

return function(parent: GuiObject, size: number)
	const logo = Instance.new("Frame")
	logo.Name = "PTatlas"
	logo.BackgroundColor3 = white
	logo.BorderSizePixel = 0
	logo.Size = UDim2.fromOffset(size, size)
	const corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.30, 0)
	corner.Parent = logo
	const surface = Instance.new("UIGradient")
	surface.Parent = logo
	const letters = Instance.new("TextLabel")
	letters.BackgroundTransparency = 1
	letters.Size = UDim2.fromScale(1,1)
	letters.Text = "PT"
	letters.TextSize = math.round(size * 0.53)
	letters.Font = Enum.Font.GothamBlack
	letters.TextStrokeColor3 = ink
	letters.Parent = logo
	const function render()
		const flag = Mode.Active()
		surface.Color = if flag then stripes else silver
		surface.Rotation = if flag then 90 else 55
		letters.TextColor3 = if flag then white else ink
		letters.TextStrokeTransparency = if flag then 0.24 else 1
	end
	logo.Destroying:Once(Mode.Watch(render))
	logo.Parent = parent
	return logo
end

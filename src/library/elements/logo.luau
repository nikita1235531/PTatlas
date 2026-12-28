const Motion = require("@s/library/motion")
const FADE = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const Mode = require("@s/library/elements/logo_mode")
const white = Color3.new(1,1,1)
const ink = Color3.fromRGB(12,12,12)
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
	logo.Name = "Universe"
	logo.BackgroundColor3 = white
	logo.BorderSizePixel = 0
	logo.Size = UDim2.fromOffset(size, size)
	const corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.25, 0)
	corner.Parent = logo
	-- ColorSequence cannot be tweened. Blend a second surface under the letters.
	const overlay = Instance.new("Frame")
	overlay.Name = "Tricolor"
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BorderSizePixel = 0
	overlay.BackgroundColor3 = white
	overlay.BackgroundTransparency = if Mode.Active() then 0 else 1
	overlay.Interactable = false
	corner:Clone().Parent = overlay
	const flagGradient = Instance.new("UIGradient")
	flagGradient.Color = stripes
	flagGradient.Rotation = 90
	flagGradient.Parent = overlay
	overlay.Parent = logo

	const dot = Instance.new("Frame")
	dot.Name = "Satellite"
	dot.BorderSizePixel = 0
	dot.BackgroundColor3 = ink
	dot.AnchorPoint = Vector2.new(0.5, 0.5)
	dot.Size = UDim2.fromScale(0.105, 0.105)
	dot.Position = UDim2.fromScale(0.8, 0.17)
	const round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = dot
	dot.Parent = logo

	const letters = Instance.new("TextLabel")
	letters.BackgroundTransparency = 1
	letters.Size = UDim2.fromScale(1,1)
	letters.Text = "U"
	letters.TextSize = math.round(size * 0.74)
	letters.Font = Enum.Font.BuilderSansBold
	letters.TextStrokeColor3 = ink
	letters.Parent = logo
	local flag = Mode.Active()
	letters.TextColor3 = if flag then white else ink
	letters.TextStrokeTransparency = if flag then 0.24 else 1
	const function render()
		if flag == Mode.Active() then return end
		flag = Mode.Active()
		Motion.Play(overlay, FADE, { BackgroundTransparency = if flag then 0 else 1 })
		Motion.Play(letters, FADE, {
			TextColor3 = if flag then white else ink,
			TextStrokeTransparency = if flag then 0.24 else 1,
		})
	end
	logo.Destroying:Once(Mode.Watch(render))
	logo.Parent = parent
	return logo
end

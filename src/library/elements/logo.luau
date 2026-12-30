const FADE = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const Mode = require("@s/library/elements/logo_mode")
const white = Color3.new(1, 1, 1)
const ink = Color3.fromRGB(12, 12, 12)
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
	logo.BackgroundColor3 = white
	logo.BorderSizePixel = 0
	logo.Size = UDim2.fromOffset(size, size)
	const corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.25, 0)
	corner.Parent = logo
	local sky = Instance.new("UIGradient", logo)
	sky.Rotation = 55
	sky.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 206, 251)),
		ColorSequenceKeypoint.new(0.47, Color3.fromRGB(76, 80, 219)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(68, 22, 143)),
	})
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

	-- A narrow tilted orbit remains visible at the mobile button's 32 px size.
	local orbit = Instance.new("Frame", logo)
	orbit.Name = "Orbit"
	orbit.BackgroundTransparency = 1
	orbit.AnchorPoint = Vector2.new(0.5, 0.5)
	orbit.Position = UDim2.fromScale(0.5, 0.52)
	orbit.Size = UDim2.fromScale(0.86, 0.25)
	orbit.Rotation = -32
	Instance.new("UICorner", orbit).CornerRadius = UDim.new(1, 0)
	local ring = Instance.new("UIStroke", orbit)
	ring.Thickness = size / 30
	ring.Color = Color3.fromRGB(174, 235, 255)
	ring.Transparency = 0.25
	local satellite = Instance.new("Frame", logo)
	satellite.Name = "Satellite"
	satellite.AnchorPoint = Vector2.new(0.5, 0.5)
	satellite.Position = UDim2.fromScale(0.83, 0.26)
	satellite.Size = UDim2.fromScale(0.145, 0.145)
	satellite.BorderSizePixel = 0
	satellite.BackgroundColor3 = white
	satellite.Rotation = 45
	Instance.new("UICorner", satellite).CornerRadius = UDim.new(0.21, 0)

	const letters = Instance.new("TextLabel")
	letters.BackgroundTransparency = 1
	letters.Size = UDim2.fromScale(1, 1)
	letters.Text = "U"
	letters.TextSize = math.round(size * 0.74)
	letters.Font = Enum.Font.BuilderSansBold
	letters.TextStrokeColor3 = ink
	letters.Parent = logo
	local flag = Mode.Active()
	letters.TextColor3 = white
	letters.TextStrokeTransparency = if flag then 0.24 else 0.84
	const function render()
		if flag == Mode.Active() then
			return
		end
		flag = Mode.Active()
		local Motion = require("@s/library/motion")
		Motion.Play(overlay, FADE, { BackgroundTransparency = if flag then 0 else 1 })
		Motion.Play(letters, FADE, {

			TextStrokeTransparency = if flag then 0.24 else 0.84,
		})
	end
	logo.Destroying:Once(Mode.Watch(render))
	logo.Parent = parent
	return logo
end

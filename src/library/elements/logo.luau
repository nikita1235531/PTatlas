const bind = require("@s/library/elements/embedded_texture")
const nova = bind(require("@s/library/elements/logo_atlas"), "atlas/universe-nova.png")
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
	logo.BackgroundTransparency = 1
	logo.Size = UDim2.fromOffset(size, size)
	local art = Instance.new("ImageLabel")
	art.Name = "Nova"
	art.Size = UDim2.fromScale(1,1)
	art.BackgroundTransparency = 1
	art.ScaleType = Enum.ScaleType.Fit
	art.Parent = logo
	local loaded = nova(art)
	local flag = Mode.Active()
	if not loaded then
		art.BackgroundTransparency = 0
		art.BackgroundColor3 = Color3.fromHex("101933")
		Instance.new("UICorner",art).CornerRadius = UDim.new(0.24,0)
		local star = Instance.new("TextLabel",art)
		star.BackgroundTransparency = 1
		star.Text = "✦"
		star.TextColor3 = white
		star.TextSize = math.round(size * 0.32)
		star.Position = UDim2.fromScale(0.62,0.03)
		star.Size = UDim2.fromScale(0.32,0.32)
	end

	local overlay = Instance.new("Frame",logo)
	overlay.Name = "Tricolor"
	overlay.Size = UDim2.fromScale(1,1)
	overlay.BorderSizePixel = 0
	overlay.BackgroundColor3 = white
	overlay.BackgroundTransparency = if flag then 0 else 1
	Instance.new("UICorner",overlay).CornerRadius = UDim.new(0.24,0)
	local gradient = Instance.new("UIGradient",overlay)
	gradient.Color = stripes
	gradient.Rotation = 90

	local letters = Instance.new("TextLabel",logo)
	letters.BackgroundTransparency = 1
	letters.Size = UDim2.fromScale(1,1)
	letters.Text = "U"
	letters.TextSize = math.round(size * 0.72)
	letters.Font = Enum.Font.BuilderSansBold
	letters.TextColor3 = if loaded or flag then white else Color3.fromHex("99E8FF")
	letters.TextStrokeColor3 = ink
	letters.TextTransparency = if flag or not loaded then 0 else 1
	letters.TextStrokeTransparency = if flag then 0.24 else 1
	local function render()
		if flag == Mode.Active() then return end
		flag = Mode.Active()
		local Motion = require("@s/library/motion")
		Motion.Play(overlay, FADE, { BackgroundTransparency = if flag then 0 else 1 })
		Motion.Play(letters, FADE, {
			TextColor3 = if loaded or flag then white else Color3.fromHex("99E8FF"),
			TextTransparency = if flag or not loaded then 0 else 1,
			TextStrokeTransparency = if flag then 0.24 else 1,
		})
	end
	logo.Destroying:Once(Mode.Watch(render))
	logo.Parent = parent
	return logo
end

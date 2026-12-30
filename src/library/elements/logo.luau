const bind = require("@s/library/elements/embedded_texture")
const nova = bind(require("@s/library/elements/logo_atlas"), "atlas/universe-nova.png")
const FADE = TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const Mode = require("@s/library/elements/logo_mode")
const white = Color3.new(1, 1, 1)
const zov = bind(require("@s/library/elements/logo_zov"), "atlas/universe-nova-zov.png")
const stripes = ColorSequence.new({
	ColorSequenceKeypoint.new(0, white),
	ColorSequenceKeypoint.new(0.33, white),
	ColorSequenceKeypoint.new(0.34, Color3.fromHex("509EFF")),
	ColorSequenceKeypoint.new(0.65, Color3.fromHex("245BEB")),
	ColorSequenceKeypoint.new(0.66, Color3.fromHex("FF5561")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("EF233F")),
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
	local fallbackGradient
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
		local letter = Instance.new("TextLabel",art)
		letter.BackgroundTransparency = 1
		letter.Position = UDim2.fromScale(0,0.16)
		letter.Size = UDim2.fromScale(1,0.72)
		letter.Text = "U"
		letter.TextSize = math.round(size * 0.72)
		letter.Font = Enum.Font.BuilderSansBold
		fallbackGradient = Instance.new("UIGradient",letter)
		fallbackGradient.Rotation = 80
		fallbackGradient.Color = stripes
		letter.TextColor3 = white
	end

	-- The normal icon stays underneath, so its silhouette never fades out.
	local overlay: ImageLabel?
	local function render()
		local active = Mode.Active()
		if fallbackGradient then fallbackGradient.Enabled = active end
		if active and not overlay then
			local layer = Instance.new("ImageLabel")
			layer.Name = "NovaZOV"
			layer.BackgroundTransparency = 1
			layer.Size = UDim2.fromScale(1,1)
			layer.ScaleType = Enum.ScaleType.Fit
			layer.ImageTransparency = 1
			if not zov(layer) then layer:Destroy() return end
			layer.Parent = logo
			overlay = layer
		end
		if overlay then
			require("@s/library/motion").Play(overlay, FADE, {ImageTransparency = if active then 0 else 1})
		end
	end
	logo.Destroying:Once(Mode.Watch(render))
	logo.Parent = parent
	return logo
end

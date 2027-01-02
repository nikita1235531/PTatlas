const Config = require("@s/core/config")
const Motion = require("@s/library/motion")
const Utils = require("@s/library/utils")
const CreateLogo = require("@s/library/elements/logo")

-- A one-shot reveal over the already loaded menu. Nothing waits on it.
return function(main: Frame)
	if not Motion.Enabled() or Config.Values.perf_light or Config.Values.perf_slow then return end
	const veil = Instance.new("CanvasGroup")
	veil.Name = "Welcome"
	veil.BackgroundColor3 = Color3.new(1,1,1)
	veil.Size = UDim2.fromScale(1,1)
	veil.ZIndex = 20
	veil.Interactable = false
	Utils.AddCorner(veil, 16)
	const gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromHex("101829"),Color3.fromHex("25204B"))
	gradient.Rotation = 25
	gradient.Parent = veil

	const rise = TweenInfo.new(0.39,Enum.EasingStyle.Quart,Enum.EasingDirection.Out)
	for i, diameter in {104,154,222} do
		const ring = Instance.new("Frame")
		ring.Name = "Orbit"
		ring.BackgroundTransparency = 1
		ring.AnchorPoint = Vector2.new(0.5,0.5)
		ring.Position = UDim2.new(0.5,0,0.5,-18)
		ring.Size = UDim2.fromOffset(68,68)
		Utils.AddCorner(ring,diameter)
		const edge = Utils.AddBorder(ring,if i == 2 then Utils.Ice else Utils.Lilac)
		edge.Transparency = 0.53
		ring.Parent = veil
		Motion.Play(ring,rise,{Size = UDim2.fromOffset(diameter,diameter)})
		Motion.Play(edge,rise,{Transparency = 0.72 + i*0.07})
	end
	const mark = CreateLogo(veil,72)
	mark.AnchorPoint = Vector2.new(0.5,0.5)
	mark.Position = UDim2.new(0.5,0,0.5,-7)
	mark.Rotation = -9
	const title = Instance.new("TextLabel")
	title.Size = UDim2.new(1,0,0,31)
	title.Position = UDim2.new(0,0,0.5,38)
	title.BackgroundTransparency = 1
	title.TextColor3 = Utils.Text
	title.Font = Enum.Font.BuilderSansBold
	title.TextSize = 23
	title.TextTransparency = 1
	title.Text = "Universe OS"
	title.Parent = veil
	veil.Parent = main
	Motion.Play(mark,rise,{Position = UDim2.new(0.5,0,0.5,-18),Rotation = 0})
	Motion.Play(title,rise,{TextTransparency = 0,Position = UDim2.new(0,0,0.5,29)})
	task.delay(0.49,function()
		if not veil.Parent then return end
		const exit = Motion.Create(veil,Motion.Enter,{GroupTransparency = 1})
		exit.Completed:Once(function() veil:Destroy() end)
		exit:Play()
	end)
end
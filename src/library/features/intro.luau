const Motion = require("@s/library/motion")
const Bee = require("@s/library/elements/bee")
const Utils = require("@s/library/utils")

return function(main: Frame)
	if not Motion.Enabled() then return end
	const veil = Instance.new("CanvasGroup")
	veil.Name = "Welcome"
	veil.BackgroundColor3 = Utils.BackgroundColor
	veil.Size = UDim2.fromScale(1,1)
	veil.ZIndex = 20
	veil.Interactable = false
	Utils.AddCorner(veil, 15)
	veil.Parent = main
	const bee, sprite = Bee(veil, 68, true)
	bee.AnchorPoint = Vector2.new(0.5, 0.5)
	bee.Position = UDim2.new(0.5, -42, 0.5, -8)
	sprite.ImageTransparency = 0.25
	const title = Instance.new("TextLabel")
	title.Size = UDim2.new(1,0,0,20)
	title.Position = UDim2.new(0,0,0.5,20)
	title.BackgroundTransparency = 1
	title.TextColor3 = Utils.Ice
	title.Font = Enum.Font.BuilderSansBold
	title.TextSize = 14
	title.Text = "Universe    /    Digital Bee"
	title.Parent = veil
	Motion.Play(bee, TweenInfo.new(0.32, Enum.EasingStyle.Quart), {Position = UDim2.new(0.5,0,0.5,-22)})
	Motion.Play(sprite, Motion.Enter, {ImageTransparency = 0})
	task.delay(0.38, function()
		if not veil.Parent then return end
		const exit = Motion.Create(veil, Motion.Enter, {GroupTransparency = 1})
		exit.Completed:Once(function() veil:Destroy() end)
		exit:Play()
	end)
end

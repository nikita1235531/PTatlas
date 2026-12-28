const Model = require("@s/library/elements/digital_model")
const Motion = require("@s/library/motion")

return function(parent: GuiObject, size: number)
	const bee = Instance.new("ViewportFrame")
	bee.Name = "DigitalBee"
	bee.BackgroundTransparency = 1
	bee.Size = UDim2.fromOffset(math.floor(size * 1.5), size)
	bee.Ambient = Color3.fromRGB(158, 158, 166)
	bee.LightColor = Color3.fromRGB(255, 254, 245)
	bee.LightDirection = Vector3.new(-0.15, -0.65, -1).Unit

	const camera = Instance.new("Camera")
	camera.FieldOfView = 12
	const center = Vector3.new(0, 0.39, 0)
	const normal = CFrame.lookAt(center + Vector3.new(-16, 8, 24), center)
	const front = CFrame.lookAt(center + Vector3.new(-6, 6, 30), center)
	camera.CFrame = normal
	camera.Parent = bee
	bee.CurrentCamera = camera
	for _, item in Model do
		const part = Instance.new("Part")
		part.Name = item.name
		part.Shape = Enum.PartType[item.shape]
		part.Anchored = true
		part.CanCollide = false
		part.CastShadow = false
		part.Material = Enum.Material.SmoothPlastic
		part.Color = Color3.fromHex(item.color)
		part.Transparency = item.alpha
		part.Size = Vector3.new(item.w, item.h, item.d)
		part.CFrame = CFrame.new(item.x, item.y, item.z)
		if item.shape == "Cylinder" then part.CFrame *= CFrame.Angles(0, 0, math.pi / 2) end
		part.Parent = bee
	end

	bee.MouseEnter:Connect(function()
		if Motion.Enabled() then Motion.Play(camera, Motion.Enter, {CFrame = front}) end
	end)
	bee.MouseLeave:Connect(function()
		Motion.Play(camera, Motion.Enter, {CFrame = normal})
	end)
	bee.Parent = parent
	return bee
end

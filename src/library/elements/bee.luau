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
	camera.FieldOfViewMode = Enum.FieldOfViewMode.Vertical
	camera.FieldOfView = Model.FieldOfView
	const center = Vector3.new(table.unpack(Model.Center))
	const normal = CFrame.lookAt(center + Vector3.new(table.unpack(Model.Eye)), center)
	-- Roll around the viewing axis so the distance to the wings stays constant.
	const tilted = normal * CFrame.Angles(0, 0, -math.rad(Model.Tilt))
	camera.CFrame = normal
	camera.Parent = bee
	bee.CurrentCamera = camera
	const colors = {}
	for _, item in Model.Parts do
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
		const hover = Model.Hover[item.name]
		if hover then
			table.insert(colors, {part = part, idle = part.Color, active = Color3.fromHex(hover)})
		end
		part.Parent = bee
	end

	const function setHovered(active: boolean)
		for _, color in colors do
			color.part.Color = if active then color.active else color.idle
		end
		const pose = if active and Motion.Enabled() then tilted else normal
		Motion.Play(camera, Motion.Enter, {CFrame = pose})
	end
	bee.MouseEnter:Connect(function() setHovered(true) end)
	bee.MouseLeave:Connect(function() setHovered(false) end)
	bee.Parent = parent
	return bee
end

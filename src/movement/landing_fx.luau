-- Client-only visual. No Explosion, impulses, collisions or changes to the field.
local debris = game:GetService("Debris")
local tweens = game:GetService("TweenService")
local last = -math.huge

return function(point, light, airborne)
	local now = os.clock()
	if game:GetService("GuiService").ReducedMotionEnabled then
		return
	end
	-- Consecutive arrivals still get a visible burst, without stacking smoke.
	light = light or now - last < 0.8
	last = now
	local anchor = Instance.new("Part")
	anchor.Name = "UniverseLanding"
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.CastShadow = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = if airborne then point else point + Vector3.yAxis * 0.6
	anchor.Parent = workspace
	debris:AddItem(anchor, 1.2)

	-- Keep the effect visible even when the graphics preset suppresses particles.
	local pulse=Instance.new("Part")
	pulse.Name="ArrivalFlash"
	pulse.Shape=Enum.PartType.Ball
	pulse.Material=Enum.Material.Neon
	pulse.Anchored=true
	pulse.CanCollide=false
	pulse.CanTouch=false
	pulse.CanQuery=false
	pulse.CastShadow=false
	pulse.Color=Color3.fromRGB(255,182,79)
	pulse.Transparency=.32
	pulse.Size=Vector3.one*1.6
	pulse.Position=anchor.Position
	pulse.Parent=anchor
	tweens:Create(pulse,TweenInfo.new(.32,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),
		{Size=Vector3.one*(if light then 6 else 10),Transparency=1}):Play()
	local center = Instance.new("Attachment", anchor)
	local function burst(texture, color, size, speed, lifetime, count, angle)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Enabled = false
		emitter.Texture = "rbxasset://textures/particles/" .. texture .. ".dds"
		emitter.Color = color
		emitter.Size = size
		emitter.Speed = speed
		emitter.Lifetime = NumberRange.new(lifetime * 0.65, lifetime)
		emitter.SpreadAngle = Vector2.new(angle, angle)
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Transparency = NumberSequence.new(0.08, 1)
		emitter.LightEmission = if texture == "smoke_main" then 0 else 0.9
		emitter.Parent = center
		emitter:Emit(count)
	end
	local heat = ColorSequence.new(Color3.fromRGB(255, 244, 166), Color3.fromRGB(255, 83, 12))
	burst("fire_main", heat, NumberSequence.new(4, 7), NumberRange.new(3, 9), 0.43, if light then 3 else 8, 70)
	if light then
		return
	end
	burst("sparkles_main", heat, NumberSequence.new(0.85, 0), NumberRange.new(11, 24), 0.48, 18, 83)
	burst(
		"smoke_main",
		ColorSequence.new(Color3.fromRGB(108, 96, 88)),
		NumberSequence.new(2, 6),
		NumberRange.new(4, 7),
		0.95,
		5,
		48
	)

	local flash = Instance.new("PointLight")
	flash.Color = Color3.fromRGB(255, 162, 65)
	flash.Range = 16
	flash.Brightness = 3
	flash.Parent = anchor
	local fade = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	tweens:Create(flash, fade, { Brightness = 0 }):Play()

	if airborne then return end
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Top
	surface.CanvasSize = Vector2.new(256, 256)
	surface.LightInfluence = 0
	anchor.Size = Vector3.new(20, 0.1, 20)
	surface.Parent = anchor
	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(0.12, 0.12)
	ring.BackgroundTransparency = 1
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(255, 193, 99)
	stroke.Thickness = 7
	stroke.Parent = ring
	ring.Parent = surface
	local wave = TweenInfo.new(0.46, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	tweens:Create(ring, wave, { Size = UDim2.fromScale(0.96, 0.96) }):Play()
	tweens:Create(stroke, wave, { Thickness = 1, Transparency = 1 }):Play()
end

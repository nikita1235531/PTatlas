local Motion = require("@s/library/motion")
-- Duration, horizontal and vertical displacement, tilt, width and height factors.
-- Displacements are relative to the hit area, including in compact layouts.
local poses = {
	Standard = { -- Digital: signal pulse and recovery.
		{ 0.13, -0.02, 0, -3, 0.97, 0.96 },
		{ 0.12, 0.025, -0.02, 2, 1, 0.94 },
		{ 0.16, -0.01, 0, -1, 0.98, 1 },
		{ 0.26, 0, 0, 0, 1, 1 },
	},
	Blue = { -- Buoyant: dip, lift, drift.
		{ 0.14, 0, 0.045, 3, 0.99, 0.94 },
		{ 0.36, 0.018, -0.07, -6, 0.94, 0.92 },
		{ 0.29, -0.018, -0.038, 3, 0.97, 0.97 },
		{ 0.34, 0, 0, 0, 1, 1 },
	},
	Gummy = { -- Compress on landing and settle through two smaller bounces.
		{ 0.12, 0, 0.065, 0, 1.035, 0.84 },
		{ 0.18, 0, -0.045, -3, 0.86, 1.01 },
		{ 0.13, 0, 0.038, 2, 1.025, 0.91 },
		{ 0.14, 0, -0.02, 0, 0.97, 1.01 },
		{ 0.17, 0, 0, 0, 1, 1 },
	},
	Dark = { -- Precise: line up, fire, recoil.
		{ 0.2, -0.025, 0.012, -4, 0.94, 0.94 },
		{ 0.12, -0.025, 0.012, -4, 0.94, 0.94 },
		{ 0.07, 0.048, -0.025, 5, 0.92, 0.92 },
		{ 0.27, 0, 0, 0, 1, 1 },
	},
	["Ultra Black"] = { -- Tabby: curious tilt, pause, stretch.
		{ 0.22, -0.022, -0.01, -12, 0.94, 0.92 },
		{ 0.13, -0.022, -0.01, -12, 0.94, 0.92 },
		{ 0.27, 0.026, 0.038, 7, 1.05, 0.83 },
		{ 0.24, 0, 0, 0, 1, 1 },
	},
}

return function(bee, art, turn)
	local fades = {}
	local function fade(layer, target, duration)
		-- Reveal the incoming layer faster than the outgoing one fades to avoid a dip in opacity.
		local direction = if target == 0 then Enum.EasingDirection.Out else Enum.EasingDirection.In
		local track = Motion.Create(layer, TweenInfo.new(duration, Enum.EasingStyle.Sine, direction), {
			ImageTransparency = target,
		})
		table.insert(fades, track)
		track:Play()
	end
	local generation, tween = 0, nil
	local accents = {}
	local function reset()
		generation += 1
		for _, track in fades do
			track:Cancel()
		end
		table.clear(fades)
		art.ImageTransparency = 0
		if turn then
			turn.ImageTransparency = 1
		end
		if tween then
			tween:Cancel()
			tween = nil
		end
		for _, part in accents do
			part:Destroy()
		end
		table.clear(accents)
	end
	local function accent(x, y, w, h, angle, color, dx, dy, duration)
		local part = Instance.new("Frame")
		part.Name = "BeeAccent"
		part.AnchorPoint = Vector2.new(0.5, 0.5)
		part.Position = UDim2.fromScale(x, y)
		part.Size = UDim2.fromScale(w, h)
		part.Rotation = angle
		part.BorderSizePixel = 0
		part.BackgroundColor3 = Color3.fromHex(color)
		part.BackgroundTransparency = 0.1
		part.ZIndex = art.ZIndex + 1
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = part
		part.Parent = bee
		table.insert(accents, part)
		Motion.Play(part, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Position = UDim2.fromScale(x + dx, y + dy),
			BackgroundTransparency = 1,
		})
	end
	local function effects(name, index)
		if name == "Standard" and index == 2 then
			for i, y in { 0.35, 0.51, 0.67 } do
				local side = if i == 2 then -1 else 1
				accent(
					0.5 + 0.16 * side,
					y,
					0.32,
					0.025,
					0,
					if i == 2 then "FF82E8" else "70FFFF",
					side * 0.16,
					0,
					0.17
				)
			end
		elseif name == "Blue" and index == 2 then
			for i, x in { 0.13, 0.82, 0.91 } do
				local d = 0.022 + i * 0.009
				accent(x, 0.77 - i * 0.06, d, d * 1.5, 0, "B9EFFF", 0.02, -0.34 - i * 0.036, 0.48 + i * 0.08)
			end
		elseif name == "Gummy" and index == 3 then
			for _, side in { -1, 1 } do
				accent(0.5 + side * 0.28, 0.76, 0.04, 0.06, 0, "FF81D8", side * 0.13, -0.16, 0.35)
				accent(0.5 + side * 0.32, 0.74, 0.025, 0.038, 0, "2ACDB4", side * 0.05, -0.26, 0.36)
			end
		elseif name == "Dark" and index == 1 then
			for _, side in { -1, 1 } do
				accent(0.59 + side * 0.21, 0.59, 0.09, 0.019, 0, "FFF1F6", -side * 0.13, 0, 0.36)
				accent(0.59, 0.59 + side * 0.32, 0.013, 0.135, 0, "FFF1F6", 0, -side * 0.2, 0.36)
			end
		elseif name == "Dark" and index == 3 then
			accent(0.28, 0.29, 0.25, 0.026, 20, "FF86E4", -0.13, -0.07, 0.14)
		elseif name == "Ultra Black" and index == 2 then
			for i = 1, 3 do
				accent(0.74 + i * 0.04, 0.13 + i * 0.055, 0.069, 0.021, -80 + i * 24, "FFFFFF", 0.04 * i, -0.085, 0.42)
			end
		end
	end
	local function play(name, base, light)
		if name and tween and Motion.Enabled() then
			return
		end
		reset()
		art.Position = UDim2.fromScale(0.5, 0.5)
		art.Rotation = 0
		art.Size = base
		if not poses[name] or not Motion.Enabled() then
			return
		end
		local ticket = generation
		local function step(i)
			if ticket ~= generation then
				return
			end
			local pose = poses[name][i]
			if not pose or not Motion.Enabled() then
				reset()
				art.Position = UDim2.fromScale(0.5, 0.5)
				art.Rotation = 0
				art.Size = base
				return
			end
			if turn and (i == 1 or i == #poses[name]) then
				local duration = if i == 1 then 0.22 else pose[1]
				fade(art, if i == 1 then 1 else 0, duration)
				fade(turn, if i == 1 then 0 else 1, duration)
			end
			if not light then
				effects(name, i)
			end
			tween = Motion.Create(art, TweenInfo.new(pose[1], Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
				Position = UDim2.fromScale(0.5 + pose[2], 0.5 + pose[3]),
				Rotation = pose[4],
				Size = UDim2.fromScale(base.X.Scale * pose[5], base.Y.Scale * pose[6]),
			})
			tween.Completed:Once(function()
				if ticket == generation then
					tween = nil
					step(i + 1)
				end
			end)
			tween:Play()
		end
		step(1)
	end
	return play, reset
end

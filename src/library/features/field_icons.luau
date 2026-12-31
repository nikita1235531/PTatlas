-- Native small icons. Keep the geometry on pooled buttons across map updates.
local Art = {}
local function shape(parent, name, x, y, w, h, color, radius, angle)
	local part = Instance.new("Frame")
	part.Name = name
	part.AnchorPoint = Vector2.new(0.5, 0.5)
	part.Position = UDim2.fromScale(x, y)
	part.Size = UDim2.fromScale(w, h)
	part.BorderSizePixel = 0
	part.BackgroundColor3 = Color3.fromHex(color)
	part.Rotation = angle or 0
	if radius then
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(radius, 0)
		corner.Parent = part
	end
	part.Parent = parent
	return part
end

function Art.Sprout(parent)
	local root = shape(parent, "Sprout", 0.5, 0.5, 1, 1, "FFFFFF")
	root.BackgroundTransparency = 1
	shape(root, "Stem", 0.5, 0.44, 0.09, 0.32, "93E878", 0.5)
	shape(root, "Leaf", 0.32, 0.26, 0.4, 0.21, "5BD890", 0.5, 32)
	shape(root, "Leaf", 0.68, 0.2, 0.44, 0.24, "C1F976", 0.5, -34)
	shape(root, "Clay", 0.5, 0.72, 0.57, 0.41, "EB8056", 0.22)
	shape(root, "Rim", 0.5, 0.55, 0.76, 0.17, "FFCB91", 0.42)
	shape(root, "Light", 0.34, 0.74, 0.08, 0.16, "FFB383", 0.5)
	return root
end

local function bubble(parent)
	local orb = shape(parent, "Bubble", 0.5, 0.5, 0.8, 0.8, "FFFFFF", 0.5)
	local rim = Instance.new("UIStroke")
	rim.Thickness = 1.25
	rim.Parent = orb
	local tint = Instance.new("UIGradient")
	tint.Rotation = 65
	tint.Parent = orb
	shape(orb, "Gleam", 0.32, 0.26, 0.33, 0.16, "FFFFFF", 0.5, -35)
	shape(orb, "Spark", 0.73, 0.71, 0.14, 0.14, "FFFFFF", 0.5)
	return orb, rim, tint
end

local blue = ColorSequence.new(Color3.fromHex("A1FCFF"), Color3.fromHex("3164DD"))
local gold = ColorSequence.new(Color3.fromHex("FFFDB4"), Color3.fromHex("F08714"))

function Art.Bubble(parent, golden)
	local orb, rim, tint = bubble(parent)
	local function update(isGold)
		rim.Color = Color3.fromHex(if isGold then "FFE36A" else "75E4FF")
		tint.Color = if isGold then gold else blue
	end
	update(golden)
	return orb, update
end

function Art.Planter(parent)
	local fallback = Art.Sprout(parent)
	local image = Instance.new("ImageLabel")
	image.Name = "PotImage"
	image.BackgroundTransparency = 1
	image.Size = UDim2.fromScale(0.88, 0.88)
	image.Position = UDim2.fromScale(0.06, 0.06)
	image.ScaleType = Enum.ScaleType.Fit
	image.Parent = parent
	local function sync()
		fallback.Visible = image.Image == "" or not image.IsLoaded
	end
	image:GetPropertyChangedSignal("IsLoaded"):Connect(sync)
	return function(uri)
		if image.Image ~= (uri or "") then
			image.Image = uri or ""
		end
		sync()
	end
end

function Art.Marker(parent)
	local orb, recolor, pot, setImage
	local last
	return function(kind, uri)
		if last ~= kind then
			if kind == "Bubble" or kind == "Gold" then
				if not orb then
					orb, recolor = Art.Bubble(parent, kind == "Gold")
				else
					recolor(kind == "Gold")
				end
			elseif kind == "Planter" and not pot then
				pot = shape(parent, "Pot", 0.5, 0.5, 1, 1, "FFFFFF")
				pot.BackgroundTransparency = 1
				setImage = Art.Planter(pot)
			end
			if orb then
				orb.Visible = kind == "Bubble" or kind == "Gold"
			end
			if pot then
				pot.Visible = kind == "Planter"
			end
			last = kind
		end
		if kind == "Planter" then
			setImage(uri)
		end
	end
end
return Art

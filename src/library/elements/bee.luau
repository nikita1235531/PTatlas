local motion = require("@s/library/motion")
local bind = require("@s/library/elements/bee_texture")
local atlas = require("@s/library/elements/bee_atlas")
local cfg = require("@s/core/config").State
local animate = require("@s/library/elements/bee_motion")

-- Column, resting Y, turning Y, height. Leave space around the wings.
local tiles = {
	Gummy = { 352, 32, 390, 112 },
	Red = { 528, 30, 385, 116 },
	Standard = { 0, 0, atlas.Height, atlas.Height, atlas.Width },
	Blue = { 352, 182, 534, 144 },
	["Ultra Black"] = { 528, 186, 534, 144 },
}

-- The intro also draws split scanlines over Digital Bee.
local function intro(bee, art)
	if not motion.Enabled() or cfg.perf_light then
		return
	end
	local strips = {}
	for i, band in { { 63, 8, 0.028 }, { 107, 13, -0.037 }, { 149, 6, 0.022 } } do
		local strip = Instance.new("ImageLabel")
		strip.BackgroundTransparency = 1
		strip.Name = "Scanline"
		strip.Size = UDim2.fromScale(1, band[2] / atlas.Height)
		strip.Position = UDim2.fromScale(band[3], band[1] / atlas.Height)
		strip.ImageRectSize = Vector2.new(atlas.Width, band[2])
		strip.ImageRectOffset = Vector2.new(0, atlas.Height + band[1])
		strip.ImageTransparency = 0.16
		strip.ImageColor3 = Color3.fromHex(if i == 2 then "FFA2F3" else "89FFFF")
		strip.ZIndex = art.ZIndex + 1
		bind(strip)
		strip.Parent = art
		strips[i] = strip
	end
	task.delay(0.065, function()
		if not bee.Parent then
			return
		end
		art.ImageRectOffset = Vector2.new(0, atlas.Height)
		for _, strip in strips do
			strip:Destroy()
		end
	end)
end

return function(parent: GuiObject, size: number, isIntro: boolean?)
	local bee = Instance.new("Frame")
	bee.Name = "DigitalBee"
	bee.BackgroundTransparency = 1
	bee.Active = not isIntro
	bee.Size = UDim2.fromOffset(math.floor(size * 1.5), size)
	local art = Instance.new("ImageLabel")
	art.Name = "Sprite"
	art.BackgroundTransparency = 1
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromScale(0.5, 0.5)
	art.Size = UDim2.fromScale(0.96, 0.9)
	art.ImageRectSize = Vector2.new(atlas.Width, atlas.Height)
	art.Parent = bee
	bee.Parent = parent
	if not bind(art) then
		return bee, art
	end
	if isIntro then
		intro(bee, art)
		return bee, art
	end

	-- The turn layer inherits the sprite's size and rotation and shares its texture.
	local turn = Instance.new("ImageLabel")
	turn.Name = "Turning"
	turn.BackgroundTransparency = 1
	turn.ImageTransparency = 1
	turn.Size = UDim2.fromScale(1, 1)
	if not bind(turn) then
		turn:Destroy()
		turn = nil
	else
		turn.Parent = art
	end
	local play, reset = animate(bee, art, turn)
	local name, base, incoming
	local function stopFade()
		if incoming then
			incoming:Cancel()
			incoming = nil
		end
	end
	local function replay()
		stopFade()
		play(name, base, cfg.perf_light)
	end
	local function refresh()
		local nextName = bee:GetAttribute("BeeTheme") or cfg.theme or "Standard"
		if nextName == "Dark" then nextName = "Red" end
		if not tiles[nextName] then nextName = "Standard" end
		stopFade()
		local previous
		if name and name ~= nextName and motion.Enabled() then
			local visible = if turn and turn.ImageTransparency < art.ImageTransparency then turn else art
			local layer = Instance.new("ImageLabel")
			layer.Name = "PreviousBee"
			layer.BackgroundTransparency = 1
			layer.AnchorPoint = art.AnchorPoint
			layer.Position = art.Position
			layer.Size = art.Size
			layer.Rotation = art.Rotation
			layer.ImageRectSize = visible.ImageRectSize
			layer.ImageRectOffset = visible.ImageRectOffset
			layer.ImageTransparency = visible.ImageTransparency
			if bind(layer) then
				layer.Parent = bee
				previous = layer
			else
				layer:Destroy()
			end
		end
		name = nextName
		local tile = tiles[name] or tiles.Standard
		art.ImageRectOffset = Vector2.new(tile[1], tile[2])
		local width = tile[5] or 176
		art.ImageRectSize = Vector2.new(width, tile[4])
		if turn then
			turn.ImageRectOffset = Vector2.new(tile[1], tile[3])
			turn.ImageRectSize = art.ImageRectSize
		end
		local height = math.min(0.91, 1.39 * tile[4] / width)
		base = UDim2.fromScale(height * width / (1.5 * tile[4]), height)
		play(nil, base, false)
		if previous then
			local duration = if cfg.perf_light then 0.18 else 0.32
			local outgoing = motion.Create(
				previous,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In),
				{ ImageTransparency = 1 }
			)
			outgoing.Completed:Once(function()
				previous:Destroy()
			end)
			art.ImageTransparency = 1
			incoming = motion.Create(
				art,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
				{ ImageTransparency = 0 }
			)
			outgoing:Play()
			incoming:Play()
		end
	end
	bee:GetAttributeChangedSignal("BeeTheme"):Connect(refresh)
	bee.MouseEnter:Connect(replay)
	bee.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.MouseMovement then
			replay()
		end
	end)
	bee.Destroying:Once(reset)
	refresh()
	return bee, art
end

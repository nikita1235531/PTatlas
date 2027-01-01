const Config = require("@s/core/config")
const Services = require("@s/services")
const Utils = require("@s/library/utils")

const INSTANT = TweenInfo.new(0)
const ENTER = TweenInfo.new(0.21, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
const RIPPLE = TweenInfo.new(0.36, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

const function enabled(): boolean
	return Config.Values.reduce_motion ~= true and not Services.GuiService.ReducedMotionEnabled
end

-- TweenService replaces the previous tween on the same property. Even instant
-- changes use this path so an earlier animation cannot overwrite a new value.
local transform
const function create(target: Instance, info: TweenInfo, goals: { [string]: any }): Tween
	local track
	if transform then goals,track=transform(target,goals) end
	local tween=Services.TweenService:Create(target, if enabled() then info else INSTANT, goals)
	if track then track(tween) end
	return tween
end

const function play(target: Instance, info: TweenInfo, goals: { [string]: any })
	create(target, info, goals):Play()
end

-- The shell lays out the viewport. Only its inner frame moves, preserving
-- the position of both scrollbars and any active search target.
const function reveal(stage: Frame, horizontal: boolean?)
	if not enabled() then
		return
	end

	local cfg = Config.State
	local distance = cfg.fx_distance or 10
	local direction = cfg.fx_direction or "Auto"
	if direction == "Auto" then direction = if horizontal then "Right" else "Down" end
	local x = if direction=="Left" then -distance elseif direction=="Right" then distance else 0
	local y = if direction=="Up" then -distance elseif direction=="Down" then distance else 0
	local easing = ({Quart=Enum.EasingStyle.Quart,Sine=Enum.EasingStyle.Sine,Back=Enum.EasingStyle.Back,Linear=Enum.EasingStyle.Linear})[cfg.fx_curve] or Enum.EasingStyle.Quart
	local timing = TweenInfo.new(math.clamp(cfg.fx_duration or 210,60,900)/1000,easing,Enum.EasingDirection.Out)
	stage.Position = UDim2.fromOffset(x, y)
	play(stage, timing, { Position = UDim2.new() })
	if Config.Values.perf_light then return end

	local veil = stage:FindFirstChild("Transition")
	if not veil then
		const frame = Instance.new("Frame")
		frame.Name = "Transition"
		frame.BackgroundColor3 = Utils.BackgroundColor
		frame.BorderSizePixel = 0
		frame.Size = UDim2.fromScale(1, 1)
		frame.ZIndex = 8
		frame.Interactable = false
		frame.Parent = stage
		veil = frame
	end
	if veil:IsA("Frame") then
		veil.BackgroundTransparency = 1 - math.clamp(cfg.fx_fade or 45,0,100)/100
		play(veil, timing, { BackgroundTransparency = 1 })
	end
end

const function focus(box: TextBox, surface: GuiObject)
	const ring = Utils.AddBorder(surface, Utils.MainColor())
	ring.Transparency = 1
	box.Focused:Connect(function()
		ring.Color = Utils.MainColor()
		play(ring, Utils.Tween16, { Transparency = 0.08 })
	end)
	box.FocusLost:Connect(function()
		play(ring, Utils.Tween16, { Transparency = 1 })
	end)
end

const function button(target: GuiButton)
	target.AutoButtonColor = false
	target.ClipsDescendants = true
	const ring = Utils.AddBorder(target, Utils.Lilac)
	ring.Transparency = 0.87
	target.MouseEnter:Connect(function()
		if target.Interactable then
			play(ring, Utils.Tween12, { Transparency = 0.56 })
		end
	end)
	target.MouseLeave:Connect(function()
		play(ring, Utils.Tween16, { Transparency = 0.87 })
	end)

	target.Activated:Connect(function(input: InputObject?)
		if not enabled() or Config.Values.perf_light then
			return
		end

		const size = target.AbsoluteSize
		local x, y = size.X / 2, size.Y / 2
		if
			input
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			x = math.clamp(input.Position.X - target.AbsolutePosition.X, 0, size.X)
			y = math.clamp(input.Position.Y - target.AbsolutePosition.Y, 0, size.Y)
		end

		const wave = Instance.new("Frame")
		wave.Name = "Ripple"
		wave.AnchorPoint = Vector2.new(0.5, 0.5)
		wave.Position = UDim2.fromOffset(x, y)
		wave.Size = UDim2.new()
		wave.BackgroundColor3 = Color3.new(1, 1, 1)
		wave.BackgroundTransparency = 0.7
		wave.BorderSizePixel = 0
		wave.Interactable = false
		const diameter = 2 * math.max(size.X, size.Y)
		Utils.AddCorner(wave, diameter)
		wave.Parent = target
		const tween = create(wave, RIPPLE, {
			Size = UDim2.fromOffset(diameter, diameter),
			BackgroundTransparency = 1,
		})
		tween.Completed:Once(function()
			wave:Destroy()
		end)
		tween:Play()
	end)
end

return {
	SetPalette=function(fn) transform=fn end,
	Enabled = enabled,
	Create = create,
	Play = play,
	Reveal = reveal,
	Focus = focus,
	Button = button,
	Enter = ENTER,
}

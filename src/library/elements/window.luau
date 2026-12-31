const Scale = require("@s/library/features/scale")
const Bounds = require("@s/library/elements/bounds")
const Motion = require("@s/library/motion")
const CreateBar = require("@s/library/elements/bar")
const Utils = require("@s/library/utils")

const OPEN = TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
const CLOSE = TweenInfo.new(0.26, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

const function clamp_size(viewport: Vector2, minimum_size: Vector2, size: Vector2): Vector2
	const max_width = math.max(120, viewport.X - 16)
	const max_height = math.max(120, viewport.Y - 16)
	const min_width = math.min(minimum_size.X, max_width)
	const min_height = math.min(minimum_size.Y, max_height)

	-- stylua: ignore
	return Vector2.new(
		math.clamp(math.round(size.X), min_width, max_width),
		math.clamp(math.round(size.Y), min_height, max_height)
	)
end

type Options = {
	HeaderHeight: number?,
	CompactWidth: number?,
	Opacity: (() -> number)?,
	OnCollapsed: ((boolean) -> ())?,
	OnSizeChanged: ((Vector2) -> ())?,
	OnResizeEnd: ((Vector2) -> ())?,
}

return function(
	window: GuiObject,
	title: string,
	viewport: ScreenGui,
	initial_size: Vector2,
	minimum_size: Vector2,
	options: Options?
)
	local zoom = Instance.new("UIScale",window)
	zoom.Name = "UniverseScale"
	zoom.Scale = Scale.Fit(viewport.AbsoluteSize,minimum_size)
	local preferred = initial_size
	local function available()
		local v = viewport.AbsoluteSize
		return Vector2.new(math.max(0,v.X-16), math.max(0,v.Y-16))/zoom.Scale + Vector2.new(16,16)
	end
	local expanded_size = clamp_size(available(), minimum_size, initial_size)
	local collapsed = false
	const header_height = if options and options.HeaderHeight then options.HeaderHeight else 25

	const function window_size(): UDim2
		const width = if collapsed and options and options.CompactWidth then math.min(expanded_size.X, options.CompactWidth) else expanded_size.X
		return UDim2.fromOffset(width, if collapsed then header_height else expanded_size.Y)
	end

	const on_size_changed = if options then options.OnSizeChanged else nil
	window.Size = window_size()

	const resize = Instance.new("Frame")
	resize.Name = "ResizeHandle"
	resize.Active = true
	resize.AnchorPoint = Vector2.new(1, 1)
	resize.BackgroundTransparency = 1
	resize.Position = UDim2.fromScale(1, 1)
	resize.Size = UDim2.fromOffset(26, 26)
	resize.ZIndex = 5
	resize.Parent = window
	for row = 1, 3 do
		for col = 1, row do
			const dot = Instance.new("Frame")
			dot.BorderSizePixel = 0
			dot.BackgroundColor3 = Utils.Ice
			dot.BackgroundTransparency = 0.12
			dot.Size = UDim2.fromOffset(3, 3)
			dot.Position = UDim2.fromOffset(23 - 5 * col, 3 + 5 * row)
			Utils.AddCorner(dot, 2)
			dot.Parent = resize
		end
	end

	const sizeLabel = Instance.new("TextLabel")
	sizeLabel.Name = "Dimensions"
	sizeLabel.AnchorPoint = Vector2.new(1, 1)
	sizeLabel.Position = UDim2.new(1, -28, 1, -5)
	sizeLabel.Size = UDim2.fromOffset(104, 22)
	sizeLabel.BackgroundColor3 = Utils.ObjectLightColor
	sizeLabel.TextColor3 = Utils.Ice
	sizeLabel.Font = Enum.Font.BuilderSansBold
	sizeLabel.TextSize = 12
	sizeLabel.BorderSizePixel = 0
	sizeLabel.ZIndex = 9
	sizeLabel.Visible = false
	Utils.AddCorner(sizeLabel, 5)
	sizeLabel.Parent = window

	local dragging = false
	local resizing: Tween?
	local dock: UDim2? = nil
	const pill = options and options.CompactWidth ~= nil
	const function opacity()
		if collapsed then return 0.18 end
		return if options and options.Opacity then options.Opacity() else 0.09
	end
	const corner = window:FindFirstChildOfClass("UICorner")
	const radius = if corner then corner.CornerRadius else UDim.new()
	local destination: UDim2? = nil

	const function fit(position: UDim2, target: UDim2): UDim2
		const screen = viewport.AbsoluteSize
		const x, y = Bounds(position.X.Offset, position.Y.Offset, target.X.Offset*zoom.Scale, target.Y.Offset*zoom.Scale, screen.X, screen.Y, 8)
		return UDim2.fromOffset(x, y)
	end

	const function animate(position: UDim2)
		if resizing then resizing:Cancel() end
		const info = if pill then (if collapsed then CLOSE else OPEN) else Motion.Enter
		const tween = Motion.Create(window, info, {
			Size = window_size(),
			Position = position,
			BackgroundTransparency = if pill then opacity() else window.BackgroundTransparency,
		})
		resizing = tween
		destination = position
		tween.Completed:Once(function()
			if resizing == tween then
				if pill then window.BackgroundTransparency = opacity() end
				resizing = nil
				destination = nil
			end
		end)
		tween:Play()
		return tween
	end

	-- Finish the transition before taking the drag origin, so the tween and
	-- the pointer never write to Position at the same time.
	const function settle()
		const position = destination
		if not position or not resizing then return end
		resizing:Cancel()
		resizing = nil
		destination = nil
		window.Size = window_size()
		window.Position = position
		if pill then window.BackgroundTransparency = opacity() end
	end

	const function present()
		if not pill or collapsed then return end
		settle()
		const position = fit(window.Position, window_size())
		window.Position = position
		if not Motion.Enabled() then return end
		const dx = math.round(expanded_size.X * 0.035)
		const dy = math.round(expanded_size.Y * 0.035)
		window.Size = UDim2.fromOffset(expanded_size.X - 2 * dx, expanded_size.Y - 2 * dy)
		window.Position = UDim2.fromOffset(position.X.Offset + dx, position.Y.Offset + dy)
		window.BackgroundTransparency = 0.4
		animate(position)
	end

	const Bar, SetCollapsed = CreateBar(window, title, function(is_collapsed)
		collapsed = is_collapsed
		resize.Visible = not collapsed
		dragging = false
		sizeLabel.Visible = false
		local origin = destination or window.Position
		if pill then
			if not collapsed then dock = origin end
			if collapsed and dock then origin = dock end
			if corner then
				Motion.Play(corner, Motion.Enter, {
					CornerRadius = if collapsed then UDim.new(0, header_height / 2) else radius,
				})
			end
		end
		if options and options.OnCollapsed then options.OnCollapsed(collapsed) end
		return animate(fit(origin, window_size()))
	end, viewport, settle, pill == true)

	const function SetSize(width: number, height: number): Vector2
		settle()
		preferred = Vector2.new(width,height)
		expanded_size = clamp_size(available(), minimum_size, preferred)
		const target = window_size()
		window.Size = target
		window.Position = fit(window.Position, target)

		-- stylua: ignore
		if on_size_changed then on_size_changed(expanded_size) end
		return expanded_size
	end

	const drag = Instance.new("UIDragDetector")
	drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	drag.Parent = resize

	local drag_start: Vector2
	local size_start: Vector2

	const function show_size()
		sizeLabel.Text = `{expanded_size.X} × {expanded_size.Y}`
		sizeLabel.Visible = true
	end

	resize.MouseEnter:Connect(show_size)
	resize.MouseLeave:Connect(function()
		if not dragging then sizeLabel.Visible = false end
	end)

	drag.DragStart:Connect(function(position: Vector2)
		settle()
		dragging = true
		drag_start = position
		size_start = expanded_size
		show_size()
	end)

	const function resize_to(position: Vector2)
		if not dragging then return end
		const size = size_start + (position - drag_start)/zoom.Scale
		SetSize(size.X, size.Y)
		show_size()
	end

	drag.DragContinue:Connect(resize_to)
	drag.DragEnd:Connect(function(position: Vector2)
		if not dragging then return end
		resize_to(position)
		dragging = false
		sizeLabel.Visible = false
		if options and options.OnResizeEnd and expanded_size ~= size_start then
			options.OnResizeEnd(expanded_size)
		end
	end)

	local function refit()
		zoom.Scale = Scale.Fit(viewport.AbsoluteSize, minimum_size)
		SetSize(preferred.X,preferred.Y)
	end
	-- Layout callbacks are created after SetupWindow returns.
	local ready = false
	Scale.Bind(window,viewport,function()
		if ready then refit() end
	end)
	ready = true

	const function GetExpandedSize(): Vector2
		return expanded_size
	end

	return {
		Bar = Bar,
		SetCollapsed = SetCollapsed,

		Present = present,
		SetSize = SetSize,
		GetExpandedSize = GetExpandedSize,
		GetPhysicalSize = function() return expanded_size * zoom.Scale end,
	}
end

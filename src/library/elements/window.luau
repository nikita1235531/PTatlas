const Bounds = require("@s/library/elements/bounds")
const Motion = require("@s/library/motion")
const CreateBar = require("@s/library/elements/bar")
const Utils = require("@s/library/utils")

const function clamp_size(viewport: Vector2, minimum_size: Vector2, size: Vector2): Vector2
	const max_width = math.max(120, viewport.X - 16)
	const max_height = math.max(120, viewport.Y - 16)
	const min_width = math.min(minimum_size.X, max_width)
	const min_height = math.min(minimum_size.Y, max_height)

	-- stylua: ignore
	return Vector2.new(
		math.clamp(size.X, min_width, max_width),
		math.clamp(size.Y, min_height, max_height)
	)
end

type Options = {
	HeaderHeight: number?,
	CompactWidth: number?,
	OnCollapsed: ((boolean) -> ())?,
	OnSizeChanged: ((Vector2) -> ())?,
}

return function(
	window: GuiObject,
	title: string,
	viewport: ScreenGui,
	initial_size: Vector2,
	minimum_size: Vector2,
	options: Options?
)
	local expanded_size = clamp_size(viewport.AbsoluteSize, minimum_size, initial_size)
	local collapsed = false
	const header_height = if options and options.HeaderHeight then options.HeaderHeight else 25

	const function window_size(): UDim2
		const width = if collapsed and options and options.CompactWidth then math.min(expanded_size.X, options.CompactWidth) else expanded_size.X
		return UDim2.fromOffset(width, if collapsed then header_height else expanded_size.Y)
	end

	const on_size_changed = if options then options.OnSizeChanged else nil
	window.Size = window_size()

	const resize = Instance.new("Frame")
	resize.AnchorPoint = Vector2.new(1, 1)
	resize.BackgroundTransparency = 1
	resize.Position = UDim2.fromScale(1, 1)
	resize.Size = UDim2.fromOffset(20, 20)
	resize.ZIndex = 5
	resize.Parent = window
	for row = 1, 3 do
		for col = 1, row do
			const dot = Instance.new("Frame")
			dot.BorderSizePixel = 0
			dot.BackgroundColor3 = Utils.Muted
			dot.BackgroundTransparency = 0.4
			dot.Size = UDim2.fromOffset(2, 2)
			dot.Position = UDim2.fromOffset(19 - 4 * col, 3 + 4 * row)
			dot.Parent = resize
		end
	end

	local resizing: Tween?
	local dock: Vector2? = nil
	const pill = options and options.CompactWidth ~= nil
	const Bar, SetCollapsed = CreateBar(window, title, function(is_collapsed)
		if resizing then resizing:Cancel() end
		collapsed = is_collapsed
		resize.Visible = not collapsed
		const target = window_size()
		local position = window.Position
		if pill then
			if not collapsed then dock = window.AbsolutePosition end
			const origin = if collapsed and dock then dock else window.AbsolutePosition
			const screen = viewport.AbsoluteSize
			const x, y = Bounds(origin.X, origin.Y, target.X.Offset, target.Y.Offset, screen.X, screen.Y)
			position = UDim2.fromOffset(x, y)
			const corner = window:FindFirstChildOfClass("UICorner")
			if corner then
				Motion.Play(corner, Motion.Enter, {CornerRadius = UDim.new(0, if collapsed then header_height / 2 else 10)})
			end
		end
		if options and options.OnCollapsed then options.OnCollapsed(collapsed) end
		const info = if pill then TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out) else Motion.Enter
		const tween = Motion.Create(window, info, {
			Size = target,
			Position = position,
			BackgroundTransparency = if pill then (if collapsed then 0.18 else 0.09) else window.BackgroundTransparency,
		})
		resizing = tween
		tween:Play()
		return tween
	end, if pill then viewport else nil)

	const function SetSize(width: number, height: number): Vector2
		if resizing then
			resizing:Cancel()
			resizing = nil
		end
		expanded_size = clamp_size(viewport.AbsoluteSize, minimum_size, Vector2.new(width, height))
		window.Size = window_size()

		-- stylua: ignore
		if on_size_changed then on_size_changed(expanded_size) end
		return expanded_size
	end

	const drag = Instance.new("UIDragDetector")
	drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
	drag.Parent = resize

	local drag_start: Vector2
	local size_start: Vector2

	drag.DragStart:Connect(function(position: Vector2)
		drag_start = position
		size_start = window.AbsoluteSize
	end)

	drag.DragContinue:Connect(function(position: Vector2)
		const size = size_start + (position - drag_start)
		SetSize(size.X, size.Y)
	end)

	const function GetExpandedSize(): Vector2
		return expanded_size
	end

	return {
		Bar = Bar,
		SetCollapsed = SetCollapsed,

		SetSize = SetSize,
		GetExpandedSize = GetExpandedSize,
	}
end

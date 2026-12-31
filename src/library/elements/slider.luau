const Prefs = require("@s/library/preferences")
const Motion = require("@s/library/motion")
const Types = require("@s/types")
const Config = require("@s/core/config")
const GetSliderValue = Config.GetSliderValue

const ShowIf = require("@s/library/show_if")
const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner

const TEXT_BOX_WIDTH = 56
local slider_instance: Frame?

const function clone_slider()
	if not slider_instance then
		const frame = Instance.new("Frame")
		slider_instance = frame

		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		frame.Size = UDim2.new(1, -11, 0, 34)


		const indicator = Instance.new("Frame")
		indicator.BackgroundColor3 = Utils.ObjectLightColor
		indicator.BorderSizePixel = 0
		indicator.Position = UDim2.fromOffset(0, 25)
		indicator.Size = UDim2.fromOffset(0, 4)
		AddCorner(indicator, 4)
		const track = Instance.new("Frame")
		track.Name = "Track"
		track.BorderSizePixel = 0
		track.BackgroundColor3 = Utils.ObjectLightColor
		track.Position = indicator.Position
		track.Size = UDim2.new(1, 0, 0, 4)
		AddCorner(track, 2)
		track.Parent = frame
		indicator.Parent = frame
		const thumb = Instance.new("Frame")
		thumb.Name = "Thumb"
		thumb.BorderSizePixel = 0
		thumb.BackgroundColor3 = Utils.Lilac
		thumb.Size = UDim2.fromOffset(10, 10)
		thumb.AnchorPoint = Vector2.new(0.5, 0.5)
		thumb.Position = UDim2.fromScale(1, 0.5)
		AddCorner(thumb, 5)
		thumb.Parent = indicator

		const title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.BuilderSansMedium
		title.TextColor3 = Utils.Text
		title.TextSize = 13
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Position = UDim2.fromOffset(1, 0)
		title.Size = UDim2.new(1, -54, 0, 20)
		title.TextTruncate = Enum.TextTruncate.AtEnd
		title.Parent = frame

		const value = title:Clone()
		value.Name = "Value"
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.Text = "0"
		value.Font = Enum.Font.BuilderSansBold
		value.TextSize = 12
		value.TextColor3 = Utils.Lilac
		value.Position = UDim2.new(1, -47, 0, 0)
		value.Size = UDim2.fromOffset(45, 20)
		value.Parent = frame

		const drag_frame = Instance.new("Frame")
		drag_frame.Name = "Drag"
		drag_frame.BackgroundTransparency = 1
		drag_frame.Size = UDim2.fromScale(1, 1)
		drag_frame.Parent = frame

		const drag = Instance.new("UIDragDetector")
		drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		drag.DragStyle = Enum.UIDragDetectorDragStyle.TranslateLine
		drag.Parent = drag_frame

		const input = Instance.new("TextBox")
		input.BackgroundColor3 = Utils.ObjectLightColor
		input.BorderSizePixel = 0
		input.ClearTextOnFocus = false
		input.Visible = false
		input.Font = title.Font
		input.TextColor3 = title.TextColor3
		input.TextSize = title.TextSize
		input.Size = UDim2.fromOffset(TEXT_BOX_WIDTH - 4, 20)
		input.Position = UDim2.new(1, -TEXT_BOX_WIDTH + 2, 0, 0)
		AddCorner(input, 4)
		input.Parent = frame
	end

	return (slider_instance :: Frame & {
		read Track: Frame,
		read Drag: Frame & {
			read UIDragDetector: UIDragDetector,
		},
		read Frame: Frame & {
			read Thumb: Frame,
			read UICorner: UICorner,
		},
		read Title: TextLabel,
		read Value: TextLabel,
		read TextBox: TextBox,
	}):Clone()
end

return function(
	parent: Instance,
	title: string,
	id: string,
	min: number,
	max: number,
	initial_value: number,
	on_changed: ((string, number, boolean?) -> ())?,
	options: Types.SliderOptions?
)
	const instance = clone_slider()
	const indicator = instance.Frame
	Utils.BindMainColor(indicator)
	indicator.BackgroundTransparency = 0
	const value_label = instance.Value

	const drag_frame = instance.Drag
	const text_box = instance.TextBox

	const title_label = instance.Title
	Prefs.Watch(title_label, function() title_label.Text = Prefs.Text(title) end)

	const indent = if options then options.Indent else nil
	const step = if options then options.Step else nil

	local current_value: number? = nil
	local current_ratio = 0

	const function apply_indicator_size()
		indicator.Size = UDim2.new(current_ratio, drag_frame.Size.X.Offset * current_ratio, 0, 4)
	end

	const function set_value(value: number, notify: boolean?)
		-- stylua: ignore start
		const rounded = GetSliderValue(value, min, max, step)
		if rounded == current_value then return end
		-- stylua: ignore end

		current_value = rounded
		value_label.Text = tostring(rounded)
		text_box.Text = value_label.Text

		const ratio = if rounded == max then 1 else math.clamp((rounded - min) / (max - min), 0, 1)
		current_ratio = ratio
		apply_indicator_size()

		if notify and on_changed then
			on_changed(id, rounded)
		end
	end

	const drag = drag_frame.UIDragDetector
	local drag_start, size_start

	drag.DragStart:Connect(function()
		Motion.Play(indicator.Thumb, Utils.Tween12, { Size = UDim2.fromOffset(13,13) })
		drag_start = drag_frame.AbsolutePosition.X
		size_start = drag_frame.AbsoluteSize.X
	end)

	drag.DragContinue:Connect(function(position: Vector2)
		if drag_start and size_start and size_start > 0 then
			const progress = math.clamp((position.X - drag_start) / size_start, 0, 1)
			set_value(min + progress * (max - min), true)
		end
	end)

	drag.DragEnd:Connect(function()
		drag_start, size_start = nil, nil
		Motion.Play(indicator.Thumb, Utils.Tween16, { Size = UDim2.fromOffset(10,10) })
	end)

	text_box.FocusLost:Connect(function()
		const value = tonumber(text_box.Text)
		if value and math.abs(value) < math.huge then
			set_value(value, true)
		end
		text_box.Text = value_label.Text
	end)

	set_value(initial_value)

	if not (options and options.NoTextBox) then
		const function update_textbox(new_value)
			const show = new_value == true
			instance.Track.Size = UDim2.new(1, if show then -TEXT_BOX_WIDTH - 2 else 0, 0, 4)
			drag_frame.Size = UDim2.new(1, if show then -TEXT_BOX_WIDTH - 2 else 0, 1, 0)

			title_label.Size = UDim2.new(1, if show then -TEXT_BOX_WIDTH - 5 else -54, 0, 20)
			value_label.Visible = not show
			text_box.Visible = show
			apply_indicator_size()
		end

		update_textbox(Config.State.slider_text_boxes)
		instance.Destroying:Once(Config.Subscribe("slider_text_boxes", update_textbox))
	end

	Config.BindUpdate(instance, id, function(new_value)
		if type(new_value) == "number" then
			set_value(new_value)
		end
	end)

	local row: Frame = instance
	if indent then
		row = Instance.new("Frame")
		row.BackgroundTransparency = 1
		row.Size = instance.Size

		const icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 5)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = row

		instance.Position = UDim2.fromOffset(22, 0)
		instance.Size = UDim2.new(1, -22, 1, 0)
		instance.Parent = row
	end

	ShowIf.Bind(row, options and options.ShowIf)
	row.Parent = parent
	return row
end

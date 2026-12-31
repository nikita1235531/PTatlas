const Prefs = require("@s/library/preferences")
const Types = require("@s/types")
const Config = require("@s/core/config")

const Services = require("@s/services")
const Motion = require("@s/library/motion")

const ShowIf = require("@s/library/show_if")
const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

local dropdown_instance: Frame?
local option_instance: TextButton?

const ROW_HEIGHT = 28
const LIST_TOP = ROW_HEIGHT + 4
const SELECTED_ICON = `  {utf8.char(10003)}  `

const Icons = require("@s/library/icons")
const TextService = Services.TextService

const function clone_dropdown()
	if not dropdown_instance then
		const frame = Instance.new("Frame")
		dropdown_instance = frame

		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = true
		frame.Size = UDim2.fromOffset(200, ROW_HEIGHT)

		const button = Instance.new("TextButton")
		button.AutoButtonColor = false
		button.BackgroundColor3 = Utils.ObjectColor
		button.BorderSizePixel = 0
		button.Font = Enum.Font.BuilderSansMedium
		button.TextColor3 = Utils.Text
		button.TextSize = 13
		button.TextXAlignment = Enum.TextXAlignment.Left
		button.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
		AddCorner(button, 7)
		button.Parent = frame

		const indicator = Instance.new("ImageLabel")
		indicator.BackgroundTransparency = 1
		indicator.Image = Utils.Indicator
		indicator.Rotation = 180
		indicator.Position = UDim2.new(1, -18, 0, 8)
		indicator.Size = UDim2.fromOffset(11, 11)
		indicator.ImageTransparency = 0.45
		indicator.Parent = button

		button.Text = ""
		const caption = Instance.new("TextLabel")
		caption.Name = "Caption"
		caption.BackgroundTransparency = 1
		caption.Font = Enum.Font.BuilderSansMedium
		caption.TextColor3 = Utils.Text
		caption.TextSize = 13
		caption.TextXAlignment = Enum.TextXAlignment.Left
		caption.TextTruncate = Enum.TextTruncate.AtEnd
		caption.Position = UDim2.fromOffset(8, 0)
		caption.Parent = button

		const value = caption:Clone()
		value.Name = "Value"
		value.AnchorPoint = Vector2.new(1, 0)
		value.Font = Enum.Font.BuilderSansBold
		value.TextColor3 = Utils.Lilac
		value.TextSize = 12
		value.TextXAlignment = Enum.TextXAlignment.Right
		value.Position = UDim2.new(1, -23, 0, 0)
		value.Parent = button

		const box = Instance.new("Frame")
		box.BackgroundColor3 = Utils.ObjectColor
		box.Visible = false
		box.BorderSizePixel = 0
		box.Position = UDim2.fromOffset(0, LIST_TOP)
		box.Size = UDim2.new(1, 0, 1, -LIST_TOP)
		AddCorner(box, 7)
		box.Parent = frame

		const search_box = Instance.new("TextBox")
		search_box.BackgroundColor3 = Utils.ObjectLightColor
		search_box.BorderSizePixel = 0
		search_box.Font = Enum.Font.BuilderSansMedium
		search_box.PlaceholderColor3 = Utils.Muted
		search_box.PlaceholderText = "Search..."
		search_box.TextColor3 = Utils.Text
		search_box.TextSize = 13
		search_box.TextXAlignment = Enum.TextXAlignment.Left
		search_box.Text = ""
		search_box.Position = UDim2.fromOffset(4, 4)
		search_box.Size = UDim2.new(1, -8, 0, ROW_HEIGHT)
		search_box.Visible = false
		AddCorner(search_box, 7)
		AddPadding(search_box, { Left = 7 })
		search_box.Parent = box

		const list = Instance.new("ScrollingFrame")
		list.BackgroundTransparency = 1
		list.BorderSizePixel = 0
		list.CanvasSize = UDim2.new()
		list.ScrollBarThickness = 6
		list.ScrollingDirection = Enum.ScrollingDirection.Y
		list.ScrollingEnabled = false
		list.Size = UDim2.fromScale(1, 1)
		list.Visible = false
		AddCorner(list, 7)
		AddListLayout(list, 0)
		list.Parent = box
	end

	return (dropdown_instance :: Frame & {
		read TextButton: TextButton & {
			read UICorner: UICorner,
			read ImageLabel: ImageLabel,
			read Caption: TextLabel,
			read Value: TextLabel,
		},
		read Frame: Frame & {
			read UICorner: UICorner,
			read TextBox: TextBox,
			read ScrollingFrame: ScrollingFrame & {
				read UICorner: UICorner,
				read UIListLayout: UIListLayout,
			},
		},
	}):Clone()
end

const function clone_option()
	if option_instance then
		return option_instance:Clone()
	end

	const button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.BackgroundTransparency = 1
	button.BorderSizePixel = 0
	button.Font = Enum.Font.BuilderSansMedium
	button.TextColor3 = Utils.Text
	button.TextSize = 13
	button.TextXAlignment = Enum.TextXAlignment.Left
	button.Size = UDim2.new(1, 0, 0, ROW_HEIGHT)
	button.TextTruncate = Enum.TextTruncate.AtEnd
	AddCorner(button, 7)

	option_instance = button
	return button:Clone()
end

const function get_values(values: unknown, start_value: string?): { string }
	const seen: { [string]: boolean? } = {}
	const result = {}

	if type(values) == "table" then
		const is_array = #values > 0

		for key, value in values do
			const choice = if is_array then value else key
			if type(choice) == "string" and not seen[choice] then
				seen[choice] = true
				table.insert(result, choice)
			end
		end

		if not is_array then
			table.sort(result)
		end
	end

	if start_value and not seen[start_value] then
		table.insert(result, 1, start_value)
	end

	return result
end

return function(
	parent: Instance,
	title: string,
	id: string,
	values: unknown,
	initial_value: Types.ConfigValue?,
	on_changed: ((string, Types.ConfigValue, boolean?) -> ())?,
	options: Types.DropdownOptions?,
	on_height_changed: ((height: number) -> ())?
)
	const settings: Types.DropdownOptions = options or {}
	local choices = get_values(values, settings.Start)

	if #choices == (settings.Start and 1 or 0) and settings.Values then
		choices = get_values(settings.Values(), settings.Start)
	end

	const itemHeight = if settings.Field then 44 else ROW_HEIGHT
	const indent = settings.Indent == true
	const multiple = settings.Multiple == true or settings.Blacklist == true
	const blacklist = settings.Blacklist == true
	const clear = settings.Clear == true

	const instance = clone_dropdown()
	ShowIf.Bind(instance, settings.ShowIf)

	const button = instance.TextButton
	const indicator = button.ImageLabel
	const caption = button.Caption
	Prefs.Bind(caption, title)
	const value_label = button.Value
	local desired_width = 0
	const function layout()
		const available = math.max(0, button.AbsoluteSize.X / require("@s/library/features/scale").Of(button) - 36)
		const width = math.min(desired_width, available * 0.62)
		caption.Size = UDim2.new(1, -36 - width, 1, 0)
		value_label.Size = UDim2.new(0, width, 1, 0)
	end
	button:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

	const box = instance.Frame
	const list = box.ScrollingFrame

	const search_box = box.TextBox

	if settings.Full or on_height_changed then
		instance.Size = UDim2.new(1, if indent then -33 else -11, 0, ROW_HEIGHT)
	elseif settings.Width then
		instance.Size = UDim2.fromOffset(settings.Width, ROW_HEIGHT)
	end

	if indent then
		const icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 8)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = instance

		box.Position = UDim2.fromOffset(22, LIST_TOP)
		button.Position = UDim2.fromOffset(22, 0)
	end

	local is_open = false
	local search_query = ""
	local current_value = if clear then nil else initial_value

	const option_buttons: { TextButton } = {}
	const search_labels: { string } = {}

	const function is_selected(value: string): boolean
		if multiple then
			const selected = type(current_value) == "table" and current_value[value] == true
			return if blacklist then not selected else selected
		end

		return current_value == value
	end

	const function render()
		if multiple then
			local count = 0
			for _, value in choices do
				if is_selected(value) then
					count += 1
				end
			end

			value_label.Text = if count == 0 then Prefs.Text("None") elseif count == #choices then Prefs.Text("All") else `{count} {Prefs.Text("of")} {#choices}`
		else
			value_label.Text = if type(current_value) == "string" then current_value else ""
		end
		const measured = TextService:GetTextSize(value_label.Text, 12, Enum.Font.BuilderSansBold, Vector2.new(1000, ROW_HEIGHT))
		desired_width = if value_label.Text == "" then 0 else math.max(58, measured.X + 6)
		layout()

		for _, option_btn in option_buttons do
			const value = option_btn.Name
			const selected = is_selected(value)
			option_btn.BackgroundTransparency = if selected then 0.62 else 1
			const icon = option_btn:FindFirstChildOfClass("ImageLabel")

			if icon then
				option_btn.Text = if selected then SELECTED_ICON else ""
				continue
			end
			option_btn.Text = (if selected then SELECTED_ICON else "      ") .. value
		end
	end

	local visible_count = 0
	const function apply_filter()
		visible_count = 0

		for index, option_btn in option_buttons do
			const show = search_query == "" or string.find(search_labels[index], search_query, 1, true) ~= nil
			option_btn.Visible = show

			if show then
				visible_count += 1
			end
		end
	end

	const function update_scroll(content_height: number, viewport_height: number)
		const max_scroll = math.max(0, content_height - viewport_height)
		list.CanvasSize = UDim2.fromOffset(0, content_height)
		list.ScrollingEnabled = max_scroll > 0
		list.CanvasPosition = Vector2.new(0, math.clamp(list.CanvasPosition.Y, 0, max_scroll))
	end

	const function set_open(open: boolean)
		-- stylua: ignore
		if is_open == open then return end
		is_open = open

		if not open then
			search_query = ""
			search_box.Text = ""

			if search_box:IsFocused() then
				search_box:ReleaseFocus()
			end
		end

		Motion.Play(indicator, Utils.LayoutTween, {
			Rotation = if open then 90 else 180,
		})

		-- Clip the full list while the row animates. Keep it painted until the
		-- close completes, and ignore clicks on the retiring options.
		local target_height = ROW_HEIGHT
		box.Interactable = open
		if open then
			const has_search = #choices > 8
			const content_height = visible_count * itemHeight
			const list_height = math.min(content_height, (if settings.Field then 5 else 7) * itemHeight)
			const offset = if has_search then ROW_HEIGHT + 8 else 0
			list.Size = UDim2.new(1, 0, 0, list_height)
			list.Position = UDim2.fromOffset(0, offset)
			list.Visible = true
			search_box.Visible = has_search
			box.Size = UDim2.new(1, 0, 0, offset + list_height)
			box.Visible = true
			update_scroll(content_height, list_height)
			target_height = LIST_TOP + offset + list_height
		end

		if on_height_changed then
			on_height_changed(target_height)
		end

		const tween = Motion.Create(instance, Utils.LayoutTween, {
			Size = UDim2.new(instance.Size.X.Scale, instance.Size.X.Offset, 0, target_height),
		})
		if not open then
			tween.Completed:Once(function(state)
				if state == Enum.PlaybackState.Completed and not is_open then
					box.Visible = false
				end
			end)
		end
		tween:Play()
	end

	const function set_value(value: Types.ConfigValue, notify: boolean?)
		if current_value ~= value then
			current_value = value
			render()
		end

		if notify and on_changed then
			on_changed(id, value)
		end
	end

	const function select_option(value: string)
		const selected = is_selected(value)

		if multiple then
			const next_value = if type(current_value) == "table" then table.clone(current_value) else {}
			next_value[value] = if blacklist == selected then true else nil
			set_value(next_value, true)
		else
			set_open(false)

			if clear then
				if on_changed then
					on_changed(id, value)
				end
			elseif not selected then
				set_value(value, true)
			end
		end
	end

	if settings.Values or #choices > 8 then
		Motion.Focus(search_box, search_box)
		search_box:GetPropertyChangedSignal("Text"):Connect(function()
			if is_open then
				search_query = string.lower(search_box.Text)
				apply_filter()
				update_scroll(visible_count * itemHeight, list.Size.Y.Offset)
			end
		end)

		search_box.FocusLost:Connect(function(entered)
			if entered and is_open and not multiple then
				for index, option_btn in option_buttons do
					if option_btn.Visible then
						select_option(choices[index])
						break
					end
				end
			end
		end)
	end

	Prefs.Watch(instance, function()
		search_box.PlaceholderText = Prefs.Text("Search...")
		render()
	end)
	local refresh_options = true

	button.Activated:Connect(function()
		if is_open then
			set_open(false)
			return
		end

		if settings.Values then
			const values = settings.Values()
			const new_choices = get_values(values, settings.Start)

			local changed = #new_choices ~= #choices
			if not changed then
				for index, value in new_choices do
					if choices[index] ~= value then
						changed = true
						break
					end
				end
			end

			if changed then
				choices = new_choices
				refresh_options = true
			end
		end

		if refresh_options then
			const has_search = #choices > 8
			const existing: { [string]: TextButton? } = {}

			for _, option_btn in option_buttons do
				existing[option_btn.Name] = option_btn
			end

			table.clear(option_buttons)
			table.clear(search_labels)

			for index, value in choices do
				if has_search then
					search_labels[index] = string.lower(value)
				end

				const old_option_btn = existing[value]
				if old_option_btn then
					old_option_btn.LayoutOrder = index
					option_buttons[index] = old_option_btn
					existing[value] = nil
				else
					const option_btn = clone_option()
					option_buttons[index] = option_btn

					option_btn.Name = value
					option_btn.Size = UDim2.new(1,0,0,itemHeight)
					Utils.BindMainColor(option_btn)
					option_btn.LayoutOrder = index
					option_btn.Parent = list

					if settings.Field or settings.Planter or settings.Drives then
						-- stylua: ignore
						const image = if settings.Field then Icons.Fields[value]
							elseif settings.Planter then Icons.Planters[value]
							else Icons.Drives[value]

						if image then
							const icon = Instance.new("ImageLabel")
							icon.BackgroundTransparency = 1
							icon.Image = image
							icon.Position = UDim2.new(0, 21, 0.5, if settings.Planter then -9 else -7.5)
							icon.Size = if settings.Planter then UDim2.fromOffset(18, 18) else UDim2.fromOffset(15, 15)
							icon.ZIndex = 2
							do
								if settings.Field then
									require("@s/library/elements/field_cover")(option_btn,icon,value)
								elseif settings.Planter then icon.ScaleType = Enum.ScaleType.Fit end
								const name = Instance.new("TextLabel")
								name.BackgroundTransparency = 1
								const left = if settings.Field then 89 else 48
								name.Position = UDim2.fromOffset(left,0)
								name.Size = UDim2.new(1,-left-8,1,0)
								name.Font = option_btn.Font
								name.TextSize = option_btn.TextSize
								name.TextColor3 = option_btn.TextColor3
								name.TextXAlignment = Enum.TextXAlignment.Left
								name.TextTruncate = Enum.TextTruncate.AtEnd
								name.Text = value
								name.ZIndex = 2
								name.Parent = option_btn
							end
							icon.Parent = option_btn
						end
					end

					option_btn.MouseEnter:Connect(function()
						Motion.Play(option_btn, Utils.Tween10, { BackgroundTransparency = 0.36 })
					end)
					option_btn.MouseLeave:Connect(function()
						Motion.Play(option_btn, Utils.Tween16, { BackgroundTransparency = if is_selected(value) then 0.62 else 1 })
					end)

					option_btn.Activated:Connect(function()
						select_option(value)
					end)
				end
			end

			-- stylua: ignore
			for _, option_btn in existing do option_btn:Destroy() end
			refresh_options = false
			render()
		end

		if #choices > 0 then
			apply_filter()
			set_open(true)
		end
	end)

	const events_map = Config.GetEvents(id)

	events_map.Update = function(new_value)
		if not clear then
			set_value(new_value)
		end
	end
	events_map.DropdownClose = function()
		set_open(false)
	end

	instance.Parent = parent
	return instance
end

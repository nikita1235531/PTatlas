const Prefs = require("@s/library/preferences")
const Types = require("@s/types")
const State = require("@s/state")
const Cache = require("@s/remotes").Cache
const Motion = require("@s/library/motion")

const Config = require("@s/core/config")
const StateConfig = Config.State

const CreateConfirm = require("@s/library/features/confirm")
const ShowIf = require("@s/library/show_if")
const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner

const GROUP_ID = 3982592
const CHECK_IN = TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local switch_instance: Frame?

const function clone_switch()
	if not switch_instance then
		const frame = Instance.new("Frame")
		switch_instance = frame

		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, -11, 0, 24)

		const switch = Instance.new("TextButton")
		switch.AutoButtonColor = false
		switch.BackgroundTransparency = 1
		switch.BorderSizePixel = 0
		switch.Text = ""
		switch.Size = UDim2.new(1, 0, 0, 24)
		switch.Parent = frame

		const check = Instance.new("Frame")
		check.Name = "Check"
		check.BorderSizePixel = 0
		check.BackgroundColor3 = Utils.ObjectLightColor
		check.AnchorPoint = Vector2.new(1, 0.5)
		check.Position = UDim2.new(1, -1, 0.5, 0)
		check.Size = UDim2.fromOffset(32, 18)
		AddCorner(check, 9)
		check.Parent = switch

		const fill = Instance.new("Frame")
		fill.Name = "Fill"
		fill.BorderSizePixel = 0
		fill.Size = UDim2.fromScale(1, 1)
		AddCorner(fill, 9)
		fill.Parent = check

		const knob = Instance.new("Frame")
		knob.Name = "Knob"
		knob.BorderSizePixel = 0
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Size = UDim2.fromOffset(12, 12)
		AddCorner(knob, 6)
		knob.Parent = check

		const label = Instance.new("TextLabel")
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.BuilderSansMedium
		label.TextColor3 = Utils.Text
		label.TextSize = 13
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Position = UDim2.fromOffset(1, 0)
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.Size = UDim2.new(1, -41, 0, 24)
		label.Parent = switch
	end

	return (switch_instance :: Frame & {
		read TextButton: TextButton & {
			read Check: Frame & { read Fill: Frame, read Knob: Frame },
			read TextLabel: TextLabel,
		},
	}):Clone()
end

return function(
	parent: Instance,
	title: string,
	id: string,
	initial_value: boolean?,
	on_changed: ((string, boolean, boolean?) -> ())?,
	options: Types.SwitchOptions?
)
	const instance = clone_switch()
	local enabled = initial_value == true

	const confirm_msg = if options then options.Confirm else nil
	const confirm_on = if options then options.ConfirmOn else nil
	const confirm = if confirm_msg then CreateConfirm(title, confirm_msg, confirm_on) else nil

	const text_btn = instance.TextButton
	const check = text_btn.Check
	const fill, knob = check.Fill, check.Knob
	Utils.BindMainColor(fill)

	const text_label = text_btn.TextLabel
	Prefs.Bind(text_label, title)

	const indent = if options then options.Indent else nil
	const tooltip = if options then options.Tooltip else nil
	const settings_action = if options then options.Settings else nil

	if indent then
		const icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 6)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = instance
		text_btn.Position = UDim2.fromOffset(22, 0)
	end

	if tooltip then
		const indicator = Instance.new("ImageButton")
		indicator.AutoButtonColor = false
		indicator.BackgroundTransparency = 1
		indicator.Image = "rbxassetid://10723415903"
		indicator.ImageTransparency = 0.5
		indicator.Position = UDim2.new(1, if settings_action then -79 else -55, 0, 4.5)
		indicator.Size = UDim2.fromOffset(15, 15)
		indicator.ZIndex = 2
		indicator.Parent = instance

		indicator.Activated:Connect(function()
			const notify = assert(State.Notify)
			notify(title, tooltip)
		end)
	end

	-- Keep the switch as a small visual target, but make the entire caption clickable.
	const inset = if indent then 22 else 0
	const reserved = (if tooltip then 20 else 0) + (if settings_action then 24 else 0)
	text_btn.Size = UDim2.new(1, -inset, 0, 24)
	text_label.Size = UDim2.new(1, -41 - reserved, 1, 0)

	if settings_action then
		const button = Instance.new("TextButton")
		button.AutoButtonColor = false
		button.BackgroundColor3 = Utils.ObjectColor
		button.BackgroundTransparency = 0.35
		button.BorderSizePixel = 0
		button.Text = ""
		button.Position = UDim2.new(1, -60, 0, 2)
		button.Size = UDim2.fromOffset(20, 20)
		AddCorner(button, 4)
		button.ZIndex = 2
		button.Parent = instance

		const image = Instance.new("ImageLabel")
		image.BackgroundTransparency = 1
		image.Image = Utils.SettingsIcon
		image.ImageColor3 = Utils.Muted
		image.ZIndex = 2
		image.Position = UDim2.fromOffset(3, 3)
		image.Size = UDim2.fromOffset(14, 14)
		image.Parent = button

		button.Activated:Connect(function()
			Config.RunAction(settings_action)
		end)

		button.MouseEnter:Connect(function()
			if Motion.Enabled() then
				Motion.Play(image, Motion.Enter, { Rotation = 36 })
			end
			Motion.Play(button, Utils.Tween16, {
				BackgroundColor3 = Utils.ObjectLightColor,
				BackgroundTransparency = 0,
			})
		end)

		button.MouseLeave:Connect(function()
			Motion.Play(image, Motion.Enter, { Rotation = 0 })
			Motion.Play(button, Utils.Tween16, {
				BackgroundColor3 = Utils.ObjectColor,
				BackgroundTransparency = 0.35,
			})
		end)
	end

	const function position()
		return UDim2.new(0, if enabled then 23 else 9, 0.5, 0)
	end
	const function color()
		return if enabled then Color3.new(1, 1, 1) else Utils.Muted
	end
	fill.BackgroundTransparency = if enabled then 0 else 1
	knob.Position = position()
	knob.BackgroundColor3 = color()
	const function render(pressed: boolean?)
		Motion.Play(knob, if pressed then CHECK_IN else Utils.Tween12, { Position = position() })
		Motion.Play(knob, Utils.Tween12, { BackgroundColor3 = color() })
		Motion.Play(fill, Utils.Tween12, { BackgroundTransparency = if enabled then 0 else 1 })
	end

	const function can_enable(): boolean
		if not options then
			return true
		end

		local message: string?

		if options.Cannon and not StateConfig.cannon then
			message = "You must enable the red cannon"
		elseif options.Bee then
			--todo hive features
			--[[ const bees = Config.State.hive_bee
			if type(bees) ~= "table" or not next(bees) then
				message = "No bee selected"
			end ]]
		elseif options.Group then
			local joined

			for _, group in Cache().Groups do
				if group == GROUP_ID then
					joined = true
					break
				end
			end

			if not joined then
				message = "You must join the bss group"
			end
		end

		if message then
			const notify = assert(State.Notify)
			notify(title, message, { Type = "warning" })
			return false
		end

		return true
	end

	const function set_value(value: boolean, notify: boolean?)
		if enabled == value or value and notify and not can_enable() then
			return
		end

		enabled = value
		render(notify)

		if notify and on_changed then
			on_changed(id, enabled)
		end
	end

	const function toggle()
		const value = not enabled
		if not confirm or confirm(value) then
			set_value(value, true)
		end
	end
	text_btn.Activated:Connect(toggle)

	Config.BindUpdate(instance, id, function(new_value)
		if type(new_value) == "boolean" then
			set_value(new_value)
		end
	end)

	ShowIf.Bind(instance, options and options.ShowIf)
	instance.Parent = parent
	return instance
end

const Prefs = require("@s/library/preferences")
const Motion = require("@s/library/motion")
const Prefabs = require("@s/library/features/notification/prefabs")
const RunService = require("@s/services").RunService
const Utils = require("@s/library/utils")

const COLORS = {
	info = Utils.OriginalColor,
	success = Color3.fromHex("7DE6BF"),
	warning = Color3.fromHex("FFCC76"),
	error = Color3.fromHex("FF869C"),
}

export type NotificationOptions = {
	read Type: string?,
	read Icon: string?,
	read Count: number?,
	read Duration: number?,
	read Persistent: boolean?,
	read Actions: {
		read [number]: {
			read Text: string,
			read Callback: () -> (),
		},
	}?,
}

-- stylua: ignore
export type Notify = (
	title: string,
	description: string,
	options: NotificationOptions?
) -> () -> ()

return function(parent: ScreenGui): Notify
	const groups = {}
	const queue = {}
	const container = Instance.new("Frame")
	container.ZIndex = 5
	container.AnchorPoint = Vector2.new(0, 1)
	container.BackgroundTransparency = 1
	container.Position = UDim2.new(0, 12, 1, -12)
	container.Size = UDim2.new(1, -24, 1, -24)
	container.Parent = parent

	const size_limit = Instance.new("UISizeConstraint")
	size_limit.MaxSize = Vector2.new(390, math.huge)
	size_limit.Parent = container
	const Scale = require("@s/library/features/scale")
	const zoom = Instance.new("UIScale",container)
	Scale.Bind(container,parent,function()
		zoom.Scale = Scale.Factor()
		container.Size = UDim2.new(1/zoom.Scale,-24/zoom.Scale,1/zoom.Scale,-24/zoom.Scale)
	end)

	const layout = Instance.new("UIListLayout")
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, 8)
	layout.Parent = container

	--- `options`: `Type` (`"info" | "success" | "warning" | "error"`), `Duration` (`number`), `Persistent` (`boolean`), `Actions` (`{ { Text: string, Callback: () -> () } }`)
	const function notify(title: string, description: string, options: NotificationOptions?): () -> ()
		const icon = if options and options.Icon and options.Icon ~= "" then options.Icon else nil
		const count = math.max(1,math.floor((options and options.Count) or 1))
		const group = if icon and options and not options.Actions and not options.Persistent
			and (options.Duration or 4) > 0 and (options.Duration or 4) < math.huge
			then table.concat({title,description,icon,options.Type or "info"},"\0") else nil
		if group and groups[group] then
			groups[group].Add(count)
			return groups[group].Dismiss
		end
		const notification = Prefabs.CloneNotification()
		const progress = notification.Progress
		const fill = progress.Fill

		const type_name = (options and options.Type) or "info"
		fill.BackgroundColor3 = COLORS[type_name] or COLORS.info

		const actions = if options then options.Actions else nil
		const action_count = if actions then #actions else 0
		notification.Actions.Visible = action_count > 0

		const duration = (options and options.Duration) or 4
		const timed = not (options and options.Persistent) and duration > 0 and duration < math.huge
		progress.Visible = timed

		const message = notification.Message
		Prefs.Bind(message.Description, description)
		message.Description.Visible = description ~= ""

		const header = message.Header
		const prefix = if type_name == "warning" or type_name == "error" then "!  " elseif type_name == "success" then "✓  " else ""
		local quantity = count
		const function refresh()
			header.Title.Text = if icon then `{Prefs.Text(title)}   ×{quantity}` else prefix .. Prefs.Text(title)
		end
		Prefs.Watch(header,refresh)
		if icon then
			const portrait = Instance.new("ImageLabel")
			portrait.Name = "ItemIcon"
			portrait.Image = icon
			portrait.ScaleType = Enum.ScaleType.Fit
			portrait.BackgroundColor3 = Utils.ObjectColor
			portrait.BorderSizePixel = 0
			portrait.Size = UDim2.fromOffset(34,34)
			portrait.Position = UDim2.fromOffset(0,0)
			Utils.AddCorner(portrait,9)
			portrait.Parent = header
			header.Title.Position = UDim2.fromOffset(43,0)
			Utils.AddPadding(message.Description,{Left=43})
			if description == "" then header.Size = UDim2.new(1,0,0,34) end
		end
		header.Title.Size = UDim2.new(1, (if timed then -84 else -23) - (if icon then 43 else 0), 0, 18)
		header.Countdown.Visible = timed

		const function dismiss()
			if notification.Parent then
				if group then groups[group]=nil end
				notification:Destroy()
			end
		end

		if actions then
			for i, action in actions do
				const button = Prefabs.CreateAction(Prefs.Text(action.Text), i, action_count)
				button.Parent = notification.Actions

				button.Activated:Once(function()
					dismiss()
					const ok, err = pcall(action.Callback)

					if not ok then
						notify("Action Failed", `Notification action failed: {err}`, { Type = "error" })
					end
				end)
			end
		end

		if timed then
			local end_time = os.clock() + duration
			if group then
				const entry = {Dismiss=dismiss, Add=function(amount)
					quantity += amount
					end_time = os.clock()+duration
					refresh()
					header.Title.TextTransparency = 0.4
					Motion.Play(header.Title,Motion.Enter,{TextTransparency=0})
				end}
				groups[group]=entry
				table.insert(queue,entry)
				notification.Destroying:Once(function()
					if groups[group] == entry then groups[group]=nil end
					const index=table.find(queue,entry)
					if index then table.remove(queue,index) end
				end)
				if #queue > 3 then
					const first = table.remove(queue,1)
					first.Dismiss()
				end
			end
			local seconds = math.ceil(duration)
			header.Countdown.Text = `{seconds}s`

			const timer = RunService.Heartbeat:Connect(function()
				const remaining = end_time - os.clock()
				if remaining <= 0 then
					dismiss()
					return
				end

				fill.Size = UDim2.fromScale(remaining / duration, 1)
				const next_seconds = math.ceil(remaining)

				if next_seconds ~= seconds then
					seconds = next_seconds
					header.Countdown.Text = `{seconds}s`
				end
			end)

			notification.Destroying:Once(function()
				timer:Disconnect()
			end)
		end

		header.ImageButton.Activated:Once(dismiss)
		const scale = Instance.new("UIScale")
		scale.Scale = if Motion.Enabled() then 0.86 else 1
		scale.Parent = notification
		notification.Parent = container
		Motion.Play(scale, Motion.Enter, {Scale = 1})
		return dismiss
	end

	return notify
end

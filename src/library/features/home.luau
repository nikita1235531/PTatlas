const Ru = require("@s/library/ru")
const Motion = require("@s/library/motion")
const CreateLogo = require("@s/library/elements/bee")
const Types = require("@s/types")
const Config = require("@s/core/config")
const Utils = require("@s/library/utils")
const Icons = require("@s/library/icons")
const Highlight = require("@s/library/features/search/highlight")
const Overview = require("@s/library/features/overview")

const WHITE = Color3.fromRGB(250, 250, 250)
const SUBTLE = Color3.fromRGB(218, 218, 218)
const SHINE = TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const POP = TweenInfo.new(0.46, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
const FILL = TweenInfo.new(0.38, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

const function block(parent: Instance, color: Color3, radius: number)
	const frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	Utils.AddCorner(frame, radius)
	frame.Parent = parent
	return frame
end

const function tint(frame: GuiObject, a: string, b: string)
	const gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromHex(a), Color3.fromHex(b))
	gradient.Rotation = 18
	gradient.Parent = frame
end

const function card(parent: Instance, name: string, a: string, b: string)
	const frame = block(parent, Color3.new(1, 1, 1), 9)
	frame.Name = name
	frame.ClipsDescendants = true
	const border = Utils.AddBorder(frame, WHITE)
	border.Transparency = 0.87
	frame.MouseEnter:Connect(function()
		Motion.Play(border, Motion.Enter, { Transparency = 0.46 })
	end)
	frame.MouseLeave:Connect(function()
		Motion.Play(border, Motion.Enter, { Transparency = 0.87 })
	end)
	tint(frame, a, b)
	return frame
end

-- One short sweep behind the text on entry. Its edges are fully transparent
-- at rest and the gradient never runs a background loop.
const function add_shine(hero: Frame)
	const light = block(hero, WHITE, 9)
	light.Name = "Shine"
	light.Interactable = false
	light.Size = UDim2.fromScale(1, 1)
	const streak = Instance.new("UIGradient")
	streak.Rotation = 16
	streak.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.36, 1),
		NumberSequenceKeypoint.new(0.5, 0.86),
		NumberSequenceKeypoint.new(0.64, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	streak.Offset = Vector2.new(1, 0)
	streak.Parent = light
	return streak
end

const function text(parent: Instance, value: string, x: number, y: number, width: number, size: number, bold: boolean?)
	const label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Font = if bold then Enum.Font.GothamBold else Enum.Font.GothamMedium
	label.TextColor3 = if bold then WHITE else SUBTLE
	label.TextSize = size
	label.Text = Ru(value)
	label.Position = UDim2.fromOffset(x, y)
	label.Size = UDim2.fromOffset(width, size + 5)
	label.Parent = parent
	return label
end

const function image(parent: Instance, x: number, y: number, size: number)
	const icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.fromOffset(x, y)
	icon.Size = UDim2.fromOffset(size, size)
	icon.Parent = parent
	return icon
end

const function bind(label: TextLabel, id: string)
	Config.BindUpdate(label, id, function(value)
		label.Text = tostring(value)
	end)
	return label
end

const function action(parent: Instance, title: string, x: number, y: number, width: number, fn: () -> ())
	const button = Instance.new("TextButton")
	button.BackgroundColor3 = WHITE
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = Color3.fromRGB(35, 35, 35)
	button.TextSize = 11
	button.Text = title
	button.Position = UDim2.fromOffset(x, y)
	button.Size = UDim2.fromOffset(width, 24)
	Utils.AddCorner(button, 6)
	tint(button, "FFFFFF", "DDDDDD")
	Motion.Button(button)
	button.Activated:Connect(fn)
	button.Parent = parent
	return button
end

-- Layered tiles use native UI shapes so the art scales without remote image downloads.
const function illustration(parent: Frame, chart: boolean)
	const tile = block(parent, WHITE, 18)
	tile.Name = if chart then "Chart" else "Chat"
	const bars: { Frame } = {}
	tile.AnchorPoint = Vector2.new(1, 0.5)
	tile.Position = UDim2.new(1, -22, 0.5, 0)
	tile.Size = UDim2.fromOffset(83, 83)
	tile.Rotation = 15
	tint(tile, if chart then "EAEAEA" else "AAAAAA", if chart then "575757" else "353535")
	Utils.AddBorder(tile, WHITE).Transparency = 0.32
	const rim = block(tile, WHITE, 21)
	rim.Size = UDim2.new(1, 10, 1, 10)
	rim.Position = UDim2.fromOffset(-5, -5)
	rim.BackgroundTransparency = 1
	rim.Rotation = -8
	Utils.AddBorder(rim, WHITE).Transparency = 0.58
	if chart then
		for i = 1, 4 do
			const bar = block(tile, WHITE, 5)
			const height = 6 + 11 * i
			bar.AnchorPoint = Vector2.new(0, 1)
			bar.Position = UDim2.fromOffset(4 + 13 * i, 65)
			bar.Size = UDim2.fromOffset(9, height)
			bars[i] = bar
		end
	else
		const bubble = block(tile, WHITE, 14)
		bubble.Size = UDim2.fromOffset(54, 39)
		bubble.Position = UDim2.fromOffset(15, 20)
		const tail = block(bubble, WHITE, 2)
		tail.Rotation = 45
		tail.Position = UDim2.fromOffset(10, 31)
		tail.Size = UDim2.fromOffset(12, 12)
		for i = 1, 3 do
			const dot = block(bubble, Color3.fromRGB(105, 105, 105), 4)
			dot.Position = UDim2.fromOffset(12 * i, 16)
			dot.Size = UDim2.fromOffset(7, 7)
		end
	end
	const function hover(active: boolean)
		const lift = active and Motion.Enabled()
		Motion.Play(tile, Motion.Enter, {
			Rotation = if lift then 8 else 15,
			Position = UDim2.new(1, -22, 0.5, if lift then -4 else 0),
		})
	end
	parent.MouseEnter:Connect(function()
		hover(true)
	end)
	parent.MouseLeave:Connect(function()
		hover(false)
	end)
	return tile, bars
end

return function(tab: Types.Tab, items: { Types.SearchItem })
	const page = tab.Left
	const root = block(page.Frame, WHITE, 0)
	root.Name = "Overview"
	root.BackgroundTransparency = 1
	const function index(name: string, target: GuiObject, kind: Types.SearchKind)
		table.insert(items, {
			Title = name,
			Path = "Home",
			Kind = kind,
			IsAvailable = function()
				return true
			end,
			NavigateTo = function()
				tab.Select()
				task.defer(function()
					const top = target.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y
					page.CanvasPosition = Vector2.new(0, math.max(0, top - 8))
					Highlight(target)
				end)
			end,
		})
	end

	const hero = card(root, "Session", "101010", "505050")
	const shine = add_shine(hero)
	const mark = CreateLogo(hero, 76)
	mark.AnchorPoint = Vector2.new(0.5, 0.5)
	mark.Position = UDim2.new(1, -52, 0, 50)
	const stats = {}
	for i, entry in { { "Session Honey", "session_honey" }, { "Honey per Hour", "honey_per_hour" } } do
		const x = 16 + (i - 1) * 131
		text(hero, entry[1], x, 9, 126, 11)
		bind(text(hero, "—", x, 25, 128, 24, true), entry[2])
		index(entry[1], hero, "Section")
	end
	for i, entry in { { "Uptime", "uptime" }, { "Server Uptime", "server_uptime" }, { "Last hour", "honey_last_hour" } } do
		const row = block(hero, WHITE, 0)
		row.Size = UDim2.fromOffset(166, 18)
		row.BackgroundTransparency = 1
		text(row, entry[1], 0, 0, 88, 10)
		const value = bind(text(row, "—", 88, 0, 74, 11, true), entry[2])
		value.TextXAlignment = Enum.TextXAlignment.Right
		stats[i] = row
	end
	const stop = action(hero, "Stop farm", 16, 65, 70, function()
		Config.Set("autofarm", not Config.State.autofarm)
	end)
	const function show_stop(value: Types.ConfigValue)
		stop.Text = if value == true then "Стоп" else "Старт"
		stop.Interactable = true
		stop.BackgroundTransparency = if value == true then 0 else 0.35
	end
	show_stop(Config.State.autofarm)
	stop.Destroying:Once(Config.Subscribe("autofarm", show_stop))
	const travel = action(hero, "Tween", 92, 65, 88, function()
		Config.Set("route_tween", not Config.State.route_tween)
	end)
	const function show_mode(value: Types.ConfigValue)
		travel.Text = if value == true then "Tween · вкл" else "Tween · выкл"
	end
	show_mode(Config.State.route_tween)
	travel.Destroying:Once(Config.Subscribe("route_tween", show_mode))
	index("Tween", travel, "Button")
	const reset = action(hero, "Сброс", 186, 65, 72, function()
		Config.RunAction("reset_stats")
	end)
	reset.BackgroundColor3 = Color3.fromRGB(69, 69, 69)
	reset.TextColor3 = WHITE
	index("Stop farm", stop, "Button")
	index("Reset stats", reset, "Button")
	index("Uptime", hero, "Section")
	index("Server Uptime", hero, "Section")
	index("Honey Last Hour", hero, "Section")

	const now = card(root, "Now", "292929", "141414")
	text(now, "Сейчас", 12, 4, 90, 11, true)
	const field_icon = image(now, 10, 23, 24)
	const field = text(now, "—", 40, 19, 132, 11, true)
	field.Size = UDim2.new(1, -154, 0, 16)
	Config.BindUpdate(field, "home_field", function(value)
		field.Text = tostring(value)
		field_icon.Image = Icons.Fields[field.Text] or Icons.Fields.None
	end)
	bind(text(now, "—", 40, 35, 108, 10), "home_status")
	const bag = text(now, "Рюкзак    —", 0, 19, 98, 10)
	bag.Position = UDim2.new(1, -110, 0, 19)
	bag.TextXAlignment = Enum.TextXAlignment.Right
	const track = block(now, Color3.fromRGB(35, 35, 35), 3)
	track.Size = UDim2.fromOffset(94, 5)
	track.Position = UDim2.new(1, -106, 0, 39)
	const fill = block(track, Color3.fromRGB(200, 200, 200), 3)
	fill.Size = UDim2.fromScale(0, 1)
	local last_fill = 0
	Config.BindUpdate(track, "home_backpack", function(value)
		if type(value) ~= "number" then
			return
		end
		bag.Text = if value < 0 then "Рюкзак   —" else `Рюкзак   {math.round(100 * value)}%`
		const width = math.clamp(value, 0, 1)
		if last_fill ~= width then
			last_fill = width
			Motion.Play(fill, FILL, { Size = UDim2.fromScale(width, 1) })
		end
	end)
	index("Backpack", now, "Section")
	index("Current field", now, "Section")

	const bosses = card(root, "Bosses", "121212", "323232")
	text(bosses, "Boss Timers", 12, 5, 160, 12, true)
	for i, boss in Overview.Bosses do
		const y = 24 + 18 * (i - 1)
		const dot = block(bosses, Color3.fromRGB(200, 200, 200), 3)
		dot.Position = UDim2.fromOffset(13, y + 5)
		dot.Size = UDim2.fromOffset(5, 5)
		text(bosses, boss[1], 26, y, 139, 11)
		const value = bind(text(bosses, "—", 0, y, 97, 11, true), `home_boss_{i}`)
		value.Position = UDim2.new(1, -109, 0, y)
		value.TextXAlignment = Enum.TextXAlignment.Right
	end
	index("Boss Timers", bosses, "Section")

	const pots = card(root, "Planters", "292929", "171717")
	text(pots, "Planters", 12, 4, 140, 12, true)
	for i = 1, 3 do
		const y = 23 + (i - 1) * 18
		const icon = image(pots, 11, y, 15)
		const name = text(pots, "—", 30, y, 112, 10)
		const zone = bind(text(pots, "", 0, y, 97, 10), `home_zone_{i}`)
		zone.Position = UDim2.new(0.5, 0, 0, y)
		zone.Size = UDim2.new(0.5, -59, 0, 15)
		const growth = bind(text(pots, "", 0, y, 49, 10, true), `home_growth_{i}`)
		growth.Position = UDim2.new(1, -60, 0, y)
		growth.TextXAlignment = Enum.TextXAlignment.Right
		Config.BindUpdate(name, `home_pot_{i}`, function(value)
			name.Text = if value == "" then "Пусто" else tostring(value)
			icon.Image = Icons.Planters[tostring(value)] or ""
		end)
		name.Size = UDim2.new(0.5, -33, 0, 15)
	end
	index("Planter growth", pots, "Section")

	const dashboard = card(root, "Dashboard", "181818", "414141")
	const discord = card(root, "Discord", "303030", "101010")
	const charts, bars = illustration(dashboard, true)
	const chat = illustration(discord, false)
	text(dashboard, "Dashboard", 13, 11, 132, 15, true)
	text(dashboard, "История сеансов", 13, 37, 135, 11)
	text(dashboard, "на Gumtune", 13, 52, 126, 11)
	text(dashboard, "от rosegoldisntgay", 13, 71, 134, 10)
	const copy_link = action(dashboard, "Ссылка", 13, 98, 90, function()
		Config.RunAction("dashboard_copy")
	end)
	text(discord, "Discord", 13, 11, 125, 15, true)
	text(discord, "Сообщество Atlas", 13, 37, 132, 11)
	text(discord, "и поддержка", 13, 52, 132, 11)
	text(discord, "Atlas от chris12089", 13, 71, 137, 10)
	const copy_discord = action(discord, "Приглашение", 13, 98, 110, function()
		Config.RunAction("discord_copy")
	end)
	index("Dashboard · Copy link", copy_link, "Button")
	index("Copy Discord", copy_discord, "Button")

	const function layout()
		const width = root.AbsoluteSize.X
		const wide = width >= 522
		const height = if wide then 100 else 154
		const body = height + 10
		const left = if wide then math.floor((width - 10) * 0.52) else width
		const right = if wide then left + 10 else 0
		const top = if wide then body else body + 290
		root.Size = UDim2.new(1, 0, 0, top + 280)
		hero.Size = UDim2.new(1, 0, 0, height)
		mark.Visible = width >= 540 or (not wide and width >= 355)
		for i, row in stats do
			row.Position = if wide
				then UDim2.fromOffset(282, 18 + 22 * (i - 1))
				else UDim2.fromOffset(16, 95 + 18 * (i - 1))
		end
		now.Position = UDim2.fromOffset(0, body)
		now.Size = UDim2.fromOffset(left, 56)
		bosses.Position = UDim2.fromOffset(0, body + 66)
		bosses.Size = UDim2.fromOffset(left, 122)
		pots.Position = UDim2.fromOffset(0, body + 198)
		pots.Size = UDim2.fromOffset(left, 82)
		dashboard.Position = UDim2.fromOffset(right, top)
		discord.Position = UDim2.fromOffset(right, top + 145)
		dashboard.Size = UDim2.new(1, -right, 0, 135)
		discord.Size = dashboard.Size
		charts.Visible = width - right >= 249
		chat.Visible = charts.Visible
	end
	const function enter()
		if not page.Visible or not Motion.Enabled() then
			return
		end

		shine.Offset = Vector2.new(-1, 0)
		Motion.Play(shine, SHINE, { Offset = Vector2.new(1, 0) })
		mark.Size = UDim2.fromOffset(57, 57)
		mark.Rotation = -14
		Motion.Play(mark, POP, { Size = UDim2.fromOffset(76, 76), Rotation = 0 })

		for i, bar in bars do
			bar.Size = UDim2.fromOffset(9, 5)
			const rise = TweenInfo.new(0.36, Enum.EasingStyle.Quart, Enum.EasingDirection.Out, 0, false, 0.055 * i)
			Motion.Play(bar, rise, { Size = UDim2.fromOffset(9, 6 + 11 * i) })
		end
	end

	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	page:GetPropertyChangedSignal("Visible"):Connect(enter)
	layout()
	enter()
end

const HomeLayout = require("@s/library/features/home_layout")
const Prefs = require("@s/library/preferences")
const Metrics = require("@s/library/features/metrics")
const FormatNum = require("@s/utils/format").FormatNum
const Grid = require("@s/library/elements/digital_grid")
const Smiley = require("@s/library/elements/smiley")
const Motion = require("@s/library/motion")
const DigitalBee = require("@s/library/elements/bee")
const Types = require("@s/types")
const Config = require("@s/core/config")
const Utils = require("@s/library/utils")
const Icons = require("@s/library/icons")
const Highlight = require("@s/library/features/search/highlight")
const Overview = require("@s/library/features/overview")

const WHITE = Color3.fromRGB(250, 250, 250)
const SUBTLE = Color3.fromHex("C3D4EF")
const SHINE = TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
const FILL = TweenInfo.new(0.38, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out)

const function block(parent: Instance, color: Color3, radius: number)
	const frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = color
	Utils.AddCorner(frame, radius)
	frame.Parent = parent
	return frame
end

const function tint(frame: GuiObject, a: string, b: string, vertical: boolean?)
	const gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromHex(a), Color3.fromHex(b))
	gradient.Rotation = if vertical then 90 else 18
	gradient.Parent = frame
end

const function card(parent: Instance, name: string, a: string, b: string)
	const frame = block(parent, Color3.new(1, 1, 1), 11)
	frame.Name = name
	frame.ClipsDescendants = true
	const border = Utils.AddBorder(frame, Utils.Ice)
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
	const light = block(hero, WHITE, 11)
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
	label.Font = if bold then Enum.Font.BuilderSansBold else Enum.Font.BuilderSansMedium
	label.TextColor3 = if bold then WHITE else SUBTLE
	label.TextSize = size
	if value == "—" or value == "" then
		label.Text = value
	else
		Prefs.Bind(label, value)
	end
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
	button.Font = Enum.Font.BuilderSansBold
	button.TextColor3 = Color3.fromHex("101938")
	button.TextSize = 12
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Text = title
	button.Position = UDim2.fromOffset(x, y)
	button.Size = UDim2.fromOffset(width, 24)
	Utils.AddCorner(button, 6)
	tint(button, "FFFFFF", "D6E8FF")
	Motion.Button(button)
	button.Activated:Connect(fn)
	button.Parent = parent
	return button
end

return function(tab: Types.Tab, items: { Types.SearchItem }, openSearch: () -> ())
	const page = tab.Left
	const host = page.Frame
	const root = block(host, WHITE, 0)
	root.Size = UDim2.fromScale(1, 0)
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

	const hero = card(root, "Session", "101D40", "2638CA")
	const pattern = Grid(hero)
	const shine = add_shine(hero)
	const mark = DigitalBee(hero, 96)
	mark.AnchorPoint = Vector2.new(0.5, 0.5)
	const totals = {}
	const stats = {}
	for i, entry in { { "Session Honey", "session_honey" }, { "Honey per Hour", "honey_per_hour" } } do
		const x = 16 + (i - 1) * 131
		const caption = text(hero, entry[1], x, 9, 126, 11)
		const total = bind(text(hero, "—", x, 25, 128, 24, true), entry[2])
		if i == 2 then total.TextColor3 = Utils.Ice end
		totals[i] = {caption,total}
		index(entry[1], hero, "Section")
	end
	for i, entry in { { "Uptime", "uptime" }, { "Server Uptime", "server_uptime" }, { "Last hour", "honey_last_hour" } } do
		const row = block(hero, WHITE, 0)
		row.Size = UDim2.fromOffset(166, 18)
		row.BackgroundTransparency = 1
		text(row, entry[1], 0, 0, 88, 11)
		const value = bind(text(row, "—", 88, 0, 74, 11, true), entry[2])
		value.TextXAlignment = Enum.TextXAlignment.Right
		stats[i] = row
	end
	const stop = action(hero, "Stop farm", 16, 65, 70, function()
		Config.Set("autofarm", not Config.State.autofarm)
	end)
	const function show_stop(value: Types.ConfigValue)
		stop.Text = Prefs.Text(if value == true then "Stop" else "Start")
		stop.Interactable = true
		stop.BackgroundColor3 = if value == true then WHITE else Utils.Ice
	end
	Prefs.Watch(stop, function() show_stop(Config.State.autofarm) end)
	stop.Destroying:Once(Config.Subscribe("autofarm", show_stop))
	const travel = action(hero, "Tween", 92, 65, 88, function()
		Config.Set("route_tween", not Config.State.route_tween)
	end)
	const function show_mode(value: Types.ConfigValue)
		travel.BackgroundColor3 = if value == true then Utils.Ice else Color3.fromHex("273B86")
		travel.TextColor3 = if value == true then Utils.BackgroundColor else WHITE
		travel.Text = "Tween · " .. Prefs.Text(if value == true then "On" else "Off")
	end
	Prefs.Watch(travel, function() show_mode(Config.State.route_tween) end)
	travel.Destroying:Once(Config.Subscribe("route_tween", show_mode))
	index("Tween", travel, "Button")
	const reset = action(hero, "Reset", 186, 65, 72, function()
		Config.RunAction("reset_stats")
	end)
	Prefs.Bind(reset, "Reset")
	reset.BackgroundColor3 = Color3.fromHex("293A69")
	reset.TextColor3 = WHITE
	index("Start / Stop", stop, "Button")
	index("Reset stats", reset, "Button")
	index("Uptime", hero, "Section")
	index("Server Uptime", hero, "Section")
	index("Honey Last Hour", hero, "Section")

	const now = card(root, "Now", "192C52", "121C36")
	text(now, "Now", 32, 4, 90, 11, true)
	const mood = Smiley(now)
	local full = false
	const function updateMood()
		mood(Config.State.autofarm, full)
	end
	updateMood()
	now.Destroying:Once(Config.Subscribe("autofarm", updateMood))
	const field_icon = image(now, 10, 23, 24)
	const field = text(now, "—", 40, 19, 132, 11, true)
	field.Size = UDim2.new(1, -154, 0, 16)
	Config.BindUpdate(field, "home_field", function(value)
		field.Text = tostring(value)
		field_icon.Image = Icons.Fields[field.Text] or Icons.Fields.None
	end)
	const status = bind(text(now, "—", 40, 35, 108, 10), "home_status")
	status.Size = UDim2.new(1, -154, 0, 15)
	const bag = text(now, "—", 0, 19, 98, 10)
	bag.Position = UDim2.new(1, -110, 0, 19)
	bag.TextXAlignment = Enum.TextXAlignment.Right
	const track = block(now, Color3.fromHex("101938"), 3)
	track.Size = UDim2.fromOffset(94, 5)
	track.Position = UDim2.new(1, -106, 0, 39)
	const fill = block(track, Utils.Ice, 3)
	fill.Size = UDim2.fromScale(0, 1)
	local last_fill = 0
	Config.BindUpdate(track, "home_backpack", function(value)
		if type(value) ~= "number" then
			return
		end
		bag.Text = Prefs.Text("Backpack") .. (if value < 0 then "   —" else `   {math.round(100 * value)}%`)
		full = value >= 1
		updateMood()
		fill.BackgroundColor3 = if full then Color3.fromHex("FF4756") else Utils.Ice
		const width = math.clamp(value, 0, 1)
		if last_fill ~= width then
			last_fill = width
			Motion.Play(fill, FILL, { Size = UDim2.fromScale(width, 1) })
		end
	end)
	index("Backpack", now, "Section")
	index("Current field", now, "Section")

	const bosses = card(root, "Bosses", "101933", "19274A")
	text(bosses, "Boss Timers", 12, 5, 160, 12, true)
	for i, boss in Overview.Bosses do
		const y = 24 + 18 * (i - 1)
		require("@s/library/elements/boss_icon")(bosses, i, 11, y + 2)
		const bossTitle = text(bosses, boss[1], 31, y, 139, 11)
		bossTitle.Size = UDim2.new(1, -127, 0, 16)
		const value = bind(text(bosses, "—", 0, y, 80, 11, true), `home_boss_{i}`)
		value.Position = UDim2.new(1, -92, 0, y)
		value.TextXAlignment = Enum.TextXAlignment.Right
	end
	index("Boss Timers", bosses, "Section")

	const pots = card(root, "Planters", "18284A", "101A34")
	text(pots, "Planters", 12, 4, 140, 12, true)
	for i = 1, 3 do
		const y = 23 + (i - 1) * 18
		const icon = image(pots, 11, y, 15)
		const name = text(pots, "—", 30, y, 112, 10)
		const zone = bind(text(pots, "", 0, y, 97, 10), `home_zone_{i}`)
		zone.Position = UDim2.new(0.5, 0, 0, y)
		zone.Size = UDim2.new(0.5, -65, 0, 15)
		const growth = bind(text(pots, "", 0, y, 49, 10, true), `home_growth_{i}`)
		growth.Position = UDim2.new(1, -60, 0, y)
		growth.TextXAlignment = Enum.TextXAlignment.Right
		Config.BindUpdate(name, `home_pot_{i}`, function(value)
			name.Text = if value == "" then Prefs.Text("Empty slot") else tostring(value)
			icon.Image = Icons.Planters[tostring(value)] or ""
		end)
		name.Size = UDim2.new(0.5, -37, 0, 15)
	end
	index("Planter growth", pots, "Section")

	const graph = card(root, "HoneyHistory", "172950", "0D1630")
	const graphTitle = text(graph, "Honey · 60 min", 12, 8, 128, 12, true)
	const peak = text(graph, "—", 0, 9, 77, 10)
	peak.Position = UDim2.new(1, -89, 0, 9)
	peak.TextXAlignment = Enum.TextXAlignment.Right
	const plot = block(graph, WHITE, 0)
	plot.BackgroundTransparency = 1
	plot.Position = UDim2.fromOffset(12, 33)
	plot.Size = UDim2.new(1, -24, 0, 65)
	for y = 0, 2 do
		const line = block(plot, WHITE, 0)
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.fromScale(0, y / 2)
		line.BackgroundTransparency = 0.9
	end
	const columns: {Frame} = {}
	for i = 1, 30 do
		const bar = block(plot, WHITE, 2)
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.fromScale((i - 1) / 30, 1)
		bar.Size = UDim2.new(1/30, -2, 0, 1)
		bar.BackgroundTransparency = if i == 30 then 0 else 0.26
		tint(bar, if i == 30 then "FF94F3" else "96EDFF", if i == 30 then "EE39CC" else "375AFF", true)
		columns[i] = bar
	end
	const hint = text(graph, "2 min per bar", 12, 104, 127, 10)
	const latest = text(graph, "Details  +", 0, 104, 70, 10, true)
	latest.Position = UDim2.new(1, -82, 0, 104)
	latest.TextXAlignment = Enum.TextXAlignment.Right
	local expanded = false
	local samples = table.create(30, 0)
	local elapsed, selected = 0, 0
	const details = block(graph, WHITE, 0)
	details.BackgroundTransparency = 1
	details.Size = UDim2.fromScale(1, 1)
	details.Visible = false
	const function metric(key: string, side: number)
		const title = text(details, key, 0, 37, 0, 10)
		const value = text(details, "—", 0, 52, 0, 16, true)
		title.Position = UDim2.new(side, 12, 0, 37)
		value.Position = UDim2.new(side, 12, 0, 52)
		title.Size = UDim2.new(0.5, -18, 0, 15)
		value.Size = UDim2.new(0.5, -18, 0, 21)
		return value
	end
	const total = metric("Chart total", 0)
	const maximum = metric("Peak per 2 min", 0.5)
	const interval = text(details, "—", 12, 233, 0, 11)
	interval.Name = "HoneyInterval"
	interval.Size = UDim2.new(1, -24, 0, 16)
	const amount = text(details, "—", 12, 251, 0, 16, true)
	amount.Name = "HoneyAmount"
	amount.Size = UDim2.new(1, -24, 0, 21)
	const rule = block(details, WHITE, 0)
	rule.BackgroundTransparency = 0.86
	rule.Position = UDim2.fromOffset(12, 225)
	rule.Size = UDim2.new(1, -24, 0, 1)
	const axis = {}
	for i = 0, 2 do
		const tick = text(details, "—", 0, 202, 62, 10)
		tick.Position = UDim2.new(i/2, 12-43*i, 0, 202)
		tick.TextXAlignment = if i==0 then Enum.TextXAlignment.Left elseif i==1 then Enum.TextXAlignment.Center else Enum.TextXAlignment.Right
		axis[i+1] = tick
	end
	const function stamp(seconds: number)
		return string.format("%02d:%02d:%02d", math.floor(seconds/3600), math.floor(seconds/60)%60, math.floor(seconds)%60)
	end
	const marker = block(plot, WHITE, 3)
	marker.BackgroundTransparency = 0.88
	marker.Size = UDim2.fromScale(1/30, 1)
	marker.Visible = false
	const function inspect(i: number)
		const start = (math.floor(elapsed/120) + i - 30)*120
		if start < 0 then return end
		if selected > 0 then columns[selected].BackgroundTransparency = 0.35 end
		selected = i
		marker.Position = UDim2.fromScale((i-1)/30, 0)
		columns[i].BackgroundTransparency = 0
		interval.Text = Prefs.Text("Session time") .. "   " .. stamp(start) .. " – " .. stamp(math.min(elapsed, start+120))
		amount.Text = "+" .. string.format("%.0f", samples[i]) .. "  " .. Prefs.Text("Honey")
	end
	const function hit(parent: Instance, name: string)
		const button = Instance.new("TextButton")
		button.Name = name
		button.Text = ""
		button.BackgroundTransparency = 1
		button.Size = UDim2.fromScale(1, 1)
		button.ZIndex = 3
		button.Parent = parent
		return button
	end
	const expand = hit(graph, "ExpandHoney")
	local toggle: () -> ()
	const close = action(details, "×", 0, 5, 32, function() toggle() end)
	close.Name = "CloseHoney"
	close.Position = UDim2.new(1, -44, 0, 5)
	const targets = block(details, WHITE, 0)
	targets.BackgroundTransparency = 1
	targets.Position = UDim2.fromOffset(12, 80)
	targets.Size = UDim2.new(1, -24, 0, 122)
	for i = 1, 30 do
		const target = hit(targets, "Bucket" .. i)
		target.Position = UDim2.fromScale((i-1)/30, 0)
		target.Size = UDim2.fromScale(1/30, 1)
		target.MouseEnter:Connect(function() inspect(i) end)
		target.Activated:Connect(function() inspect(i) end)
	end
	const function draw()
		const high = math.max(table.unpack(samples))
		peak.Text = "↑ " .. FormatNum(high)
		local sum = 0
		for i, value in samples do
			sum += value
			const h = math.max(1, math.round((if expanded then 112 else 65) * value / math.max(1, high)))
			if columns[i].Size.Y.Offset ~= h then
				Motion.Play(columns[i], FILL, {Size = UDim2.new(1/30, -2, 0, h)})
			end
		end
		if not expanded then return end
		total.Text = FormatNum(sum)
		maximum.Text = FormatNum(high)
		const base = math.floor(elapsed/120)*120
		axis[1].Text = if base >= 3480 then stamp(base-3480) else ""
		axis[2].Text = if base >= 1680 then stamp(base-1680) else ""
		axis[3].Text = stamp(elapsed)
		inspect(if selected > 0 then selected else 30)
	end
	Metrics.Bind(graph, function(values, _, _, _, seconds)
		const shift = math.floor(seconds/120) - math.floor(elapsed/120)
		if selected < 30 and selected > 0 and shift ~= 0 then
			columns[selected].BackgroundTransparency = 0.35
			selected = if shift < 0 then 0 else math.max(0, selected-shift)
		end
		samples, elapsed = values, seconds
		draw()
	end)
	index("Honey · 60 min", graph, "Section")

	const favorites = card(root, "Favorites", "111B37", "192549")
	text(favorites, "Favorites", 12, 6, 115, 12, true)
	const tip = text(favorites, "☆  Ctrl K", 0, 6, 70, 11)
	tip.TextColor3 = Utils.Ice
	tip.Position = UDim2.new(1, -84, 0, 6)
	tip.TextXAlignment = Enum.TextXAlignment.Right
	const shortcuts: {TextButton} = {}
	const function lookup(slot: number)
		const id = Prefs.Pins[slot]
		if id then
			for _, entry in items do
				if entry.ID == id then return entry end
			end
		end
		return nil
	end
	const function refreshPins()
		for i, shortcut in shortcuts do
			const entry = lookup(i)
			shortcut.Text = if entry then "★   " .. Prefs.Text(entry.Title) else "+   " .. Prefs.Text("Pin from search")
			shortcut.TextColor3 = if entry then WHITE else Utils.Muted
		end
	end
	for i = 1, 3 do
		const shortcut = action(favorites, "", 10, 26 + 25 * (i-1), 100, function()
			const entry = lookup(i)
			if entry and entry.IsAvailable() then
				entry.NavigateTo()
			else
				openSearch()
			end
		end)
		shortcut.BackgroundColor3 = Color3.fromHex("223562")
		shortcut.Size = UDim2.new(1, -20, 0, 22)
		shortcut.TextXAlignment = Enum.TextXAlignment.Left
		shortcut.TextTruncate = Enum.TextTruncate.AtEnd
		Utils.AddPadding(shortcut, {Left = 8, Right = 6})
		shortcuts[i] = shortcut
	end
	Prefs.Watch(favorites, refreshPins, true)
	task.defer(refreshPins)
	index("Favorites", favorites, "Section")
	const copy_link = action(root, "", 0, 0, 100, function() Config.RunAction("dashboard_copy") end)
	Prefs.Bind(copy_link, "Dashboard link")
	const copy_discord = action(root, "Discord ↗", 0, 0, 100, function() Config.RunAction("discord_copy") end)
	for _, link in {copy_link, copy_discord} do
		link.TextColor3 = WHITE
		link.BackgroundColor3 = Color3.fromHex("1D3056")
	end
	index("Dashboard · Copy link", copy_link, "Button")
	index("Copy Discord", copy_discord, "Button")

	-- The host owns the width. Overview starts with zero height and cannot
	-- provide its own initial measurements while the tab is detached.
	local lastWidth = 0
	const function layout()
		const width = math.floor(host.AbsoluteSize.X / require("@s/library/features/scale").Of(host) + 0.5)
		if width <= 0 or width == lastWidth then return end
		lastWidth = width
		const dims = HomeLayout(width)
		for i, pair in totals do
			const x = dims.Inset + dims.Span * (i-1)
			pair[1].Position = UDim2.fromOffset(x, 9)
			pair[1].Size = UDim2.fromOffset(dims.Span-3, 16)
			pair[2].Position = UDim2.fromOffset(x, 25)
			pair[2].TextSize = dims.Font
			pair[2].Size = UDim2.fromOffset(dims.Span-3, 29)
		end
		stop.Position = UDim2.fromOffset(dims.StartX, 65)
		stop.Size = UDim2.fromOffset(dims.StartWidth, 24)
		travel.Position = UDim2.fromOffset(dims.TravelX, 65)
		reset.Position = UDim2.fromOffset(dims.ResetX, 65)
		reset.Size = UDim2.fromOffset(dims.ResetWidth, 24)
		graphTitle.Size = UDim2.fromOffset(dims.ChartTitle, 17)
		const wide, height = dims.Wide, dims.Height
		const origin = height + 10
		const body = origin + (if wide and expanded then 292 else 0)
		const left, right = dims.Left, dims.Right
		const top = if wide then body else body + 290
		const below = if not expanded then top+136 elseif wide then body else top+292
		root.Size = UDim2.new(1, 0, 0, math.max(body+280, below+144))
		hero.Size = UDim2.new(1, 0, 0, height)
		mark.Size = UDim2.fromOffset(dims.BeeWidth, dims.BeeHeight)
		mark.Position = UDim2.new(1, -8 - dims.BeeWidth / 2, 0, dims.BeeY)
		pattern.Visible = dims.BeeHeight >= 56 and dims.BeeY == 50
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
		graph.Position = if expanded then UDim2.fromOffset(0, if wide then origin else top) else UDim2.fromOffset(right, top)
		graph.Size = if expanded then UDim2.new(1, 0, 0, 282) else UDim2.new(1, -right, 0, 126)
		favorites.Position = UDim2.fromOffset(right, below)
		favorites.Size = UDim2.new(1, -right, 0, 110)
		const half = math.floor((width - right - 8) / 2)
		copy_link.Position = UDim2.fromOffset(right, below + 120)
		copy_discord.Position = UDim2.fromOffset(right + half + 8, below + 120)
		copy_link.Size = UDim2.fromOffset(half, 24)
		copy_discord.Size = copy_link.Size
	end
	toggle = function()
		expanded = not expanded
		marker.Visible = expanded
		expand.Visible, details.Visible = not expanded, expanded
		hint.Visible, latest.Visible, peak.Visible = not expanded, not expanded, not expanded
		plot.Position = UDim2.fromOffset(12, if expanded then 84 else 33)
		plot.Size = UDim2.new(1, -24, 0, if expanded then 112 else 65)
		selected = 0
		for i, bar in columns do
			bar.BackgroundTransparency = if expanded then 0.35 elseif i==30 then 0 else 0.26
		end
		lastWidth = 0
		layout()
		draw()
	end
	expand.Activated:Connect(toggle)
	const function enter()
		if not page.Visible then return end
		layout()
		if not Motion.Enabled() or Config.State.perf_light then return end

		shine.Offset = Vector2.new(-1, 0)
		Motion.Play(shine, SHINE, { Offset = Vector2.new(1, 0) })
	end

	host:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	page:GetPropertyChangedSignal("Visible"):Connect(enter)
	enter()
end

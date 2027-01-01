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
const SUBTLE = Color3.fromHex("BFC7E4")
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
	const frame = block(parent, Color3.new(1, 1, 1), 13)
	frame.Name = name
	frame.ClipsDescendants = true
	const border = Utils.AddBorder(frame, Utils.Ice)
	border.Transparency = 0.89
	frame.MouseEnter:Connect(function()
		Motion.Play(border, Motion.Enter, { Transparency = 0.58 })
	end)
	frame.MouseLeave:Connect(function()
		Motion.Play(border, Motion.Enter, { Transparency = 0.89 })
	end)
	tint(frame, a, b)
	require("@s/library/features/liquid").Bind(frame)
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
	button.TextColor3 = Color3.fromHex("101425")
	button.TextSize = 12
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Text = title
	button.Position = UDim2.fromOffset(x, y)
	button.Size = UDim2.fromOffset(width, 24)
	Utils.AddCorner(button, 8)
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

	const hero = card(root, "Session", "192640", "5042A2")
	const divider = block(hero, WHITE, 1)
	divider.BackgroundTransparency = 0.85
	divider.Position = UDim2.fromOffset(269,16)
	divider.Size = UDim2.fromOffset(1,68)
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
		stop.BackgroundColor3 = if value == true then Color3.fromHex("FFC5CB") else Color3.fromHex("9CEED6")
	end
	Prefs.Watch(stop, function() show_stop(Config.State.autofarm) end)
	stop.Destroying:Once(Config.Subscribe("autofarm", show_stop))
	const travel = action(hero, "Tween", 92, 65, 88, function()
		Config.Set("route_tween", not Config.State.route_tween)
	end)
	const function show_mode(value: Types.ConfigValue)
		travel.BackgroundColor3 = if value == true then Utils.Ice else Color3.fromHex("3F4982")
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
	reset.BackgroundColor3 = Color3.fromHex("373F67")
	reset.TextColor3 = WHITE
	index("Start / Stop", stop, "Button")
	index("Reset stats", reset, "Button")
	index("Uptime", hero, "Section")
	index("Server Uptime", hero, "Section")
	index("Honey Last Hour", hero, "Section")

	const now = card(root, "Now", "21283D", "181C2C")
	text(now, "Now", 32, 4, 90, 11, true)
	const mood = Smiley(now)
	local full = false
	const function updateMood()
		mood(Config.State.autofarm, full)
	end
	updateMood()
	now.Destroying:Once(Config.Subscribe("autofarm", updateMood))
	const fieldTile = block(now, Utils.ObjectColor, 8)
	fieldTile.Position = UDim2.fromOffset(9,22)
	fieldTile.Size = UDim2.fromOffset(28,28)
	Utils.AddBorder(fieldTile, Utils.Line).Transparency = 0.4
	const symbol = text(fieldTile, "", 0, 0, 28, 17)
	symbol.Name = "FieldFallback"
	symbol.Size = UDim2.fromScale(1,1)
	symbol.TextXAlignment = Enum.TextXAlignment.Center
	const field_icon = image(fieldTile,2,2,24)
	field_icon.Name = "CurrentFieldIcon"
	field_icon.ScaleType = Enum.ScaleType.Fit
	const function showField()
		symbol.Visible = not field_icon.IsLoaded or field_icon.Image == ""
	end
	field_icon:GetPropertyChangedSignal("IsLoaded"):Connect(showField)
	const fallback = {
		["Pine Tree Forest"]="🌲", ["Sunflower Field"]="🌻", ["Mushroom Field"]="🍄",
		["Clover Field"]="🍀", ["Dandelion Field"]="🌼", ["Pumpkin Patch"]="🎃",
		["Rose Field"]="🌹", ["Blue Flower Field"]="🪻", ["Bamboo Field"]="🎋",
		["Pineapple Patch"]="🍍", ["Coconut Field"]="🥥", ["Pepper Patch"]="🌶",
		["Spider Field"]="🕷", ["Stump Field"]="🪵", ["Strawberry Field"]="🍓",
		["Cactus Field"]="🌵", ["Mountain Top Field"]="⛰",
	}
	const field = text(now, "—", 40, 19, 132, 11, true)
	field.Size = UDim2.new(1, -154, 0, 16)
	Config.BindUpdate(field, "home_field", function(value)
		field.Text = tostring(value)
		symbol.Text = fallback[field.Text] or "◇"
		const asset = Icons.Fields[field.Text] or Icons.Fields.None
		if field_icon.Image ~= asset then field_icon.Image = asset end
		showField()
	end)
	const status = bind(text(now, "—", 40, 35, 108, 10), "home_status")
	status.Size = UDim2.new(1, -154, 0, 15)
	const bag = text(now, "—", 0, 19, 98, 10)
	bag.Position = UDim2.new(1, -110, 0, 19)
	bag.TextXAlignment = Enum.TextXAlignment.Right
	const track = block(now, Color3.fromHex("101425"), 3)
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

	const bosses = card(root, "Bosses", "1B2032", "171B29")
	text(bosses, "Boss Timers", 12, 7, 160, 13, true)
	for i, boss in Overview.Bosses do
		const y = 29 + 22 * (i - 1)
		require("@s/library/elements/boss_icon")(bosses, i, 9, y - 2)
		const bossTitle = text(bosses, boss[1], 36, y, 139, 12)
		bossTitle.Size = UDim2.new(1, -131, 0, 16)
		const value = bind(text(bosses, "—", 0, y, 80, 12, true), `home_boss_{i}`)
		value.Position = UDim2.new(1, -92, 0, y)
		value:GetPropertyChangedSignal("Text"):Connect(function()
			value.TextColor3 = if value.Text == Prefs.Text("Ready") then Color3.fromHex("82EAC5") else Utils.Lilac
		end)
		value.TextXAlignment = Enum.TextXAlignment.Right
		require("@s/library/features/boss_ring")(bosses,value,y)
	end
	index("Boss Timers", bosses, "Section")

	const pots = card(root, "Planters", "1C2134", "161B2A")
	text(pots, "Planters", 12, 7, 140, 13, true)
	for i = 1, 3 do
		const y = 28 + (i - 1) * 22
		const icon = image(pots, 11, y, 15)
		const name = text(pots, "—", 30, y, 112, 11)
		const zone = bind(text(pots, "", 0, y, 97, 11), `home_zone_{i}`)
		zone.Position = UDim2.new(0.5, 0, 0, y)
		zone.Size = UDim2.new(0.5, -65, 0, 15)
		const growth = text(pots, "", 0, y, 49, 11, true)
		const meter = block(pots, Utils.ObjectLightColor, 1)
		meter.Visible = false
		meter.Position = UDim2.new(1,-55,0,y+16)
		meter.Size = UDim2.fromOffset(44,2)
		const progress = block(meter, Utils.Ice, 1)
		Config.BindUpdate(growth, `home_growth_{i}`, function(value)
			growth.Text = tostring(value)
			const amount = tonumber(growth.Text:match("[%d.]+") or "")
			meter.Visible = amount ~= nil
			progress.Size = UDim2.fromScale(math.clamp((amount or 0) / 100,0,1),1)
			progress.BackgroundColor3 = if amount and amount >= 100 then Color3.fromHex("82EAC5") else Utils.Ice
			growth.TextColor3 = progress.BackgroundColor3
		end)
		growth.TextColor3 = Utils.Ice
		growth.Position = UDim2.new(1, -60, 0, y)
		growth.TextXAlignment = Enum.TextXAlignment.Right
		Config.BindUpdate(name, `home_pot_{i}`, function(value)
			name.Text = if value == "" then Prefs.Text("Empty slot") else tostring(value)
			icon.Image = Icons.Planters[tostring(value)] or ""
		end)
		name.Size = UDim2.new(0.5, -37, 0, 15)
	end
	index("Planter growth", pots, "Section")

	const graph = card(root, "HoneyHistory", "20253C", "151A29")
	const graphTitle = text(graph, "Honey · 60 min", 12, 8, 128, 13, true)
	const peak = text(graph, "—", 0, 9, 77, 10)
	peak.Position = UDim2.new(1, -89, 0, 9)
	peak.TextXAlignment = Enum.TextXAlignment.Right
	const plot = block(graph, WHITE, 0)
	plot.BackgroundTransparency = 1
	plot.Position = UDim2.fromOffset(12, 33)
	plot.Size = UDim2.new(1, -24, 0, 81)
	for y = 0, 2 do
		const line = block(plot, WHITE, 0)
		line.Size = UDim2.new(1, 0, 0, 1)
		line.Position = UDim2.fromScale(0, y / 2)
		line.BackgroundTransparency = 0.9
	end
	const columns: {Frame} = {}
	const legend = text(graph, "", 12, 120, 134, 10)
	local hovered: number? = nil
	local samples = table.create(30, 0)
	local high = 0
	const function preview(slot: number?)
		if slot ~= hovered then
			if hovered then columns[hovered].BackgroundTransparency = if hovered == 30 then 0 else 0.26 end
			if slot then columns[slot].BackgroundTransparency = 0 end
		end
		hovered = slot
		legend.Text = if slot then `−{(31-slot)*2} … {if slot == 30 then "0" else "−" .. tostring((30-slot)*2)} {if Prefs.English() then "min" else "мин"}` else Prefs.Text("2 min per bar")
		peak.Text = if slot then FormatNum(samples[slot] or 0) else "↑ " .. FormatNum(high)
		peak.TextColor3 = if slot then Utils.Ice else SUBTLE
	end
	for i = 1, 30 do
		const bar = block(plot, WHITE, 2)
		bar.AnchorPoint = Vector2.new(0, 1)
		bar.Position = UDim2.fromScale((i - 1) / 30, 1)
		bar.Size = UDim2.new(1/30, -2, 0, 1)
		bar.BackgroundTransparency = if i == 30 then 0 else 0.26
		tint(bar, if i == 30 then "A2FADB" else "ABB7FF", if i == 30 then "32BB9D" else "5961DC", true)
		columns[i] = bar
	end
	const hint = legend
	const latest = text(graph, "Details  +", 0, 120, 70, 10, true)
	latest.Position = UDim2.new(1, -82, 0, 120)
	latest.TextXAlignment = Enum.TextXAlignment.Right
	local expanded = false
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
	const hover = hit(graph, "InspectHistory")
	hover.Position, hover.Size = plot.Position, plot.Size
	hover.ZIndex = 4
	hover.MouseMoved:Connect(function(x)
		const width = hover.AbsoluteSize.X
		if width > 0 and not expanded then
			const slot = math.clamp(1 + math.floor((x - hover.AbsolutePosition.X)*30/width),1,30)
			if slot ~= hovered then preview(slot) end
		end
	end)
	hover.MouseLeave:Connect(function() if not expanded then preview(nil) end end)
	hover.Activated:Connect(function() if not expanded then toggle() end end)
	Prefs.Watch(legend, function() if not expanded then preview(hovered) end end)
	const function draw()
		high = math.max(table.unpack(samples))
		if not expanded then preview(hovered) end
		local sum = 0
		for i, value in samples do
			sum += value
			const h = math.max(1, math.round((if expanded then 112 else 81) * value / math.max(1, high)))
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

	const favorites = card(root, "Favorites", "1C2031", "171B2A")
	text(favorites, "Favorites", 12, 7, 115, 13, true)
	const tip = text(favorites, "☆  Ctrl K", 0, 6, 70, 11)
	tip.TextColor3 = Utils.Ice
	tip.Position = UDim2.new(1, -84, 0, 6)
	tip.TextXAlignment = Enum.TextXAlignment.Right
	const shortcuts: {TextButton} = {}
	local pinPage=0
	local nextPage=action(favorites,"›",0,3,24,function() end)
	nextPage.Position=UDim2.new(1,-34,0,3)
	nextPage.Size=UDim2.fromOffset(24,22)
	tip.Position=UDim2.new(1,-111,0,6)
	const function lookup(slot: number)
		slot+=pinPage*3
		const id = Prefs.Pins[slot]
		if id then
			for _, entry in items do
				if entry.ID == id then return entry end
			end
		end
		return nil
	end
	const function refreshPins()
		local pages=math.max(1,math.ceil(#Prefs.Pins/3))
		pinPage=math.min(pinPage,pages-1)
		nextPage.Visible=pages>1
		tip.Text=if pages>1 then tostring(pinPage+1).." / "..pages else "☆  Ctrl K"
		for i, shortcut in shortcuts do
			const entry = lookup(i)
			shortcut.Text = if entry then "★   " .. Prefs.Text(entry.Title) else "+   " .. Prefs.Text("Pin from search")
			shortcut.TextColor3 = if entry then WHITE else Utils.Muted
		end
	end
	for i = 1, 3 do
		const shortcut = action(favorites, "", 10, 31 + 32 * (i-1), 100, function()
			const entry = lookup(i)
			if entry and entry.IsAvailable() then
				entry.NavigateTo()
			else
				openSearch()
			end
		end)
		shortcut.BackgroundColor3 = Color3.fromHex("293149")
		shortcut.Size = UDim2.new(1, -20, 0, 27)
		shortcut.TextXAlignment = Enum.TextXAlignment.Left
		shortcut.TextTruncate = Enum.TextTruncate.AtEnd
		Utils.AddPadding(shortcut, {Left = 8, Right = 6})
		shortcuts[i] = shortcut
	end
	nextPage.Activated:Connect(function()
		pinPage=(pinPage+1)%math.max(1,math.ceil(#Prefs.Pins/3))
		refreshPins()
	end)
	Prefs.Watch(favorites, refreshPins, true)
	task.defer(refreshPins)
	index("Favorites", favorites, "Section")
	const copy_link = action(root, "", 0, 0, 100, function() Config.RunAction("dashboard_copy") end)
	Prefs.Bind(copy_link, "Dashboard link")
	const copy_discord = action(root, "Discord ↗", 0, 0, 100, function() Config.RunAction("discord_copy") end)
	for _, link in {copy_link, copy_discord} do
		link.TextColor3 = WHITE
		link.BackgroundColor3 = Color3.fromHex("293149")
	end
	index("Dashboard · Copy link", copy_link, "Button")
	index("Copy Discord", copy_discord, "Button")

	-- The host owns the width. Overview starts with zero height and cannot
	-- provide its own initial measurements while the tab is detached.
	local lastWidth = 0
	local arrange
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
		divider.Visible = wide
		const origin = height + 10
		const body = origin + (if wide and expanded then 292 else 0)
		const left, right = dims.Left, dims.Right
		const top = if wide then body else body + 332
		const below = if not expanded then top+152 elseif wide then body else top+292
		root.Size = UDim2.new(1, 0, 0, math.max(body+322, below+170))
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
		bosses.Size = UDim2.fromOffset(left, 146)
		pots.Position = UDim2.fromOffset(0, body + 222)
		pots.Size = UDim2.fromOffset(left, 100)
		graph.Position = if expanded then UDim2.fromOffset(0, if wide then origin else top) else UDim2.fromOffset(right, top)
		graph.Size = if expanded then UDim2.new(1, 0, 0, 282) else UDim2.new(1, -right, 0, 142)
		favorites.Position = UDim2.fromOffset(right, below)
		favorites.Size = UDim2.new(1, -right, 0, 132)
		const half = math.floor((width - right - 8) / 2)
		copy_link.Position = UDim2.fromOffset(right, below + 142)
		copy_discord.Position = UDim2.fromOffset(right + half + 8, below + 142)
		copy_link.Size = UDim2.fromOffset(half, 28)
		copy_discord.Size = copy_link.Size
		if arrange then arrange(dims,body,expanded,copy_link,copy_discord) end
	end
	arrange=require("@s/library/features/card_order")(root,{now,bosses,pots,graph,favorites},function() lastWidth=0 layout() end)
	toggle = function()
		hovered = nil
		expanded = not expanded
		hover.Visible = not expanded
		marker.Visible = expanded
		expand.Visible, details.Visible = not expanded, expanded
		hint.Visible, latest.Visible, peak.Visible = not expanded, not expanded, not expanded
		plot.Position = UDim2.fromOffset(12, if expanded then 84 else 33)
		plot.Size = UDim2.new(1, -24, 0, if expanded then 112 else 81)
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

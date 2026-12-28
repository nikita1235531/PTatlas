const Config = require("@s/core/config")
const Session = require("@s/features/ai/session")
const State = require("@s/state")
const Prefs = require("@s/library/preferences")
const Utils = require("@s/library/utils")
const Services = require("@s/services")
const Format = require("@s/utils/format").FormatNum

const function publish(id: string, value: string)
	const update = Config.GetUpdateEvent(id)
	if update then
		update(value)
	end
end

return function(ui, folder)
	const map = Instance.new("Frame")
	map.Name = "RouteMap"
	map.Size = UDim2.new(1, -11, 0, 105)
	map.BorderSizePixel = 0
	map.BackgroundColor3 = Utils.ObjectColor
	Utils.AddCorner(map, 7)
	map.Parent = folder.Box
	const function shape(color, size, z)
		const node = Instance.new("Frame")
		node.AnchorPoint = Vector2.new(0.5, 0.5)
		node.BackgroundColor3 = color
		node.BorderSizePixel = 0
		node.Size = UDim2.fromOffset(size, size)
		node.ZIndex = z
		node.Visible = false
		Utils.AddCorner(node, size / 2)
		node.Parent = map
		return node
	end
	for i = 1, 3 do
		const line = shape(Utils.Muted, 1, 1)
		line.Position = UDim2.fromScale(i / 4, 0.5)
		line.Size = UDim2.new(0, 1, 1, -12)
		line.BackgroundTransparency = 0.85
		line.Visible = true
	end
	const player = shape(Color3.new(1, 1, 1), 7, 4)
	const dots, lines = {}, {}
	for i = 1, 7 do
		dots[i] = shape(if i == 1 then Utils.Pink else Utils.Ice, if i == 1 then 9 else 6, 3)
		lines[i] = shape(Utils.Ice, 2, 2)
		lines[i].BackgroundTransparency = 0.35
	end

	const function preview()
		require("@s/library/show_if").SetVisible(map, Config.State.perf_preview, false)
	end
	map.Destroying:Once(Config.Subscribe("perf_preview", preview))
	preview()
	local nextUpdate = 0
	const connection = Services.RunService.PreRender:Connect(function(dt)
		const cfg = Config.State
		if Session.Frame(dt, cfg) and ui.Main.Visible and State.SelectedTab and State.SelectedTab.Name == "AI" then
			publish(
				"perf_status",
				`{Session.Performance.FPS} FPS · {Prefs.Text(
					if Session.Limited(cfg) then "Reduced load" else "Normal load"
				)}`
			)
		end
		const now = os.clock()
		if now < nextUpdate then
			return
		end
		nextUpdate = now + cfg.perf_map / 1000 * (if Session.Limited(cfg) then 2 else 1)
		if
			not ui.Main.Visible
			or not folder.Box.Visible
			or not folder.Instance.Visible
			or not map:IsDescendantOf(ui.Screen)
		then
			return
		end
		const stats = Session.Stats
		const center, size = State.FieldPosition, State.FieldSize
		const points = stats.Route
		const live = Config.State.autofarm and now - stats.Updated < 2.5 and points[1] ~= nil
		const pct = if stats.Attempts == 0 then "—" else `{math.round(100 * stats.Pickups / stats.Attempts)}%`
		publish(
			"ai_target",
			if live
				then `{Prefs.Text(stats.Kind)}  ·  {math.round((points[1] - State.Root.Position).Magnitude)}  ·  {#points} {Prefs.Text(
					"points"
				)}`
				else Prefs.Text("Waiting for target")
		)
		publish("ai_success", `{Prefs.Text("Pickups")}   {stats.Pickups}/{stats.Attempts}   {pct}`)
		publish("ai_hpm", `{Prefs.Text("Honey per minute")}   {Format(stats.Rate)}`)
		publish("ai_detours", `{Prefs.Text("Detours")}   {stats.Detours}`)
		if not map.Visible then
			return
		end
		local last = Vector2.zero
		const function project(pos)
			const w, h = map.AbsoluteSize.X - 20, map.AbsoluteSize.Y - 20
			return Vector2.new(
				10 + w * math.clamp(0.5 + (pos.X - center.X) / size.X, 0, 1),
				10 + h * math.clamp(0.5 + (pos.Z - center.Z) / size.Z, 0, 1)
			)
		end
		player.Visible = center ~= nil and size ~= nil
		if player.Visible then
			last = project(State.Root.Position)
			player.Position = UDim2.fromOffset(last.X, last.Y)
		end
		for i, dot in dots do
			const line = lines[i]
			dot.Visible = player.Visible and live and points[i] ~= nil
			line.Visible = dot.Visible
			if dot.Visible then
				const point = project(points[i])
				const delta = point - last
				dot.Position = UDim2.fromOffset(point.X, point.Y)
				line.Position = UDim2.fromOffset((last.X + point.X) / 2, (last.Y + point.Y) / 2)
				line.Size = UDim2.fromOffset(delta.Magnitude, 2)
				line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
				last = point
			end
		end
	end)
	map.Destroying:Once(function()
		connection:Disconnect()
	end)
end

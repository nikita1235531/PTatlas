const Config = require("@s/core/config")
const Session = require("@s/features/ai/session")
const Study = require("@s/features/ai/study")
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
	const panel = Instance.new("Frame")
	panel.Name = "RoutePanel"
	panel.Size = UDim2.new(1, -11, 0, 248)
	panel.BackgroundTransparency = 1
	panel.Parent = folder.Box
	local nextUpdate, nextResources = 0, 0
	const map = Instance.new("Frame")
	map.Name = "RouteMap"
	map.Size = UDim2.new(1, 0, 0, 214)
	map.ClipsDescendants = true
	map.BorderSizePixel = 0
	map.BackgroundColor3 = Utils.ObjectColor
	Utils.AddCorner(map, 7)
	map.Parent = panel
	const zoom = require("@s/library/features/map_zoom")(panel, map, function() nextUpdate = 0 end)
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
	const fieldView = require("@s/library/features/field_view")(map, publish)
	const tools = require("@s/library/features/map_tools")(ui,map,panel)
	const heat = {}
	const player = shape(Color3.new(1, 1, 1), 8, 9)
	Utils.AddBorder(player, Utils.BackgroundColor).Thickness = 2
	const dots, lines = {}, {}
	for i = 1, 10 do
		dots[i] = shape(if i == 1 then Utils.Pink else Utils.Ice, if i == 1 then 9 else 6, 8)
		lines[i] = shape(Utils.Ice, 2, 3)
		lines[i].BackgroundTransparency = 0.35
	end

	const function preview()
		require("@s/library/show_if").SetVisible(panel, Config.State.perf_preview, false)
		if not Config.State.perf_preview then publish("map_info", "") end
	end
	map.Destroying:Once(Config.Subscribe("perf_preview", preview))
	preview()
	local elapsed=0
 local showing=false
 local memoryStart, peak, nextMemory = nil,0,0
	const connection = Services.RunService.PreRender:Connect(function(dt)
		const cfg = Config.State
		local sample = Session.Frame(dt,cfg)
		if sample then
			require("@s/features/ai/monitor").update(cfg,State,require("@s/core/manager"),Services,publish,Prefs.Text,require("@s/utils/format").FormatTime,require("@s/remotes"),Format)
		end
		if sample and os.clock() >= nextMemory then
			nextMemory = os.clock()+10
			pcall(function()
				local mb = math.round(game:GetService("Stats"):GetTotalMemoryUsageMb())
				memoryStart = memoryStart or mb
				peak = math.max(peak,mb)
				publish("perf_memory",string.format("RAM   %+d MB   ·   %s %d MB",mb-memoryStart,Prefs.Text("Peak"),peak))
			end)
		end
		if sample and ui.Screen.Enabled and ui.Main.Visible and State.SelectedTab and State.SelectedTab.Name == "AI" then
			if os.clock() >= nextResources then
				nextResources = os.clock() + 3
				local ping, memory = "—", "—"
				pcall(function() ping = tostring(math.round(Services.LocalPlayer:GetNetworkPing() * 1000)) end)
				pcall(function() memory = tostring(math.round(game:GetService("Stats"):GetTotalMemoryUsageMb())) end)
				publish("perf_resources", "Ping   " .. ping .. " ms     RAM   " .. memory .. " MB")
				const slot = require("@s/core/storage").Slot
				publish("perf_instance", Config.State.perf_mode .. (if slot ~= "" then "  ·  " .. slot else ""))
			end
			publish(
				"perf_status",
				`{Session.Performance.FPS} FPS · {Prefs.Text(
					if Session.Limited(cfg) then "Reduced load" else "Normal load"
				)}`
			)
		end
		const now = os.clock()
		local active = ui.Screen.Enabled and ui.Main.Visible and State.SelectedTab and State.SelectedTab.Name=="AI"
			and folder.Box.Visible and folder.Instance.Visible
		local visible = active and panel.Visible and cfg.perf_preview
		if showing and not visible then zoom(nil) elapsed=0 end
		if visible then elapsed+=dt end
		showing=visible
		if not active or now < nextUpdate then return end
		nextUpdate = now + (if visible then cfg.perf_map/1000 else 1) * (if Session.Limited(cfg) then 2 else 1)
		if not map:IsDescendantOf(ui.Screen) then return end
		const stats = Session.Stats
		local frame,trail,offset,total,playing
		if visible then frame,trail,offset,total,playing=Study.Replay(elapsed) end
		elapsed=0
		const outside=frame and not frame.field
		const field = if frame then frame.field or "Outside field" else State.PotView or (if cfg.autofarm and State.FieldName then State.FieldName else cfg.field)
		const zone = visible and field and workspace.FlowerZones:FindFirstChild(field)
		const points = trail or stats.Route
		const live = frame~=nil or State.Root and field==State.FieldName and Config.State.autofarm and now - stats.Updated < 2.5 and points[1] ~= nil
		if frame then
			publish("replay_info",(if playing then "▶ " else "Ⅱ ")..offset.." / "..total.."s · "..Prefs.Text(frame.field or "Outside field"))
		end
		const pct = if stats.Attempts == 0 then "—" else `{math.round(100 * stats.Pickups / stats.Attempts)}%`
		publish(
			"ai_target",
			if frame then Prefs.Text("AI Replay") elseif live
				then `{Prefs.Text(stats.Kind)}  ·  {math.round((points[1] - State.Root.Position).Magnitude)}  ·  {#points} {Prefs.Text(
					"points"
				)}`
				else Prefs.Text("Waiting for target")
		)
		publish("ai_success", `{Prefs.Text("Pickups")}   {stats.Pickups}/{stats.Attempts}   {pct}`)
		publish("ai_hpm", `{Prefs.Text("Honey per minute")}   {Format(stats.Rate)}`)
		publish("ai_detours", `{Prefs.Text("Detours")}   {stats.Detours}`)
		if not visible or (not frame and not State.Root) or (not outside and (not zone or not zone:IsA("BasePart"))) or map.AbsoluteSize.X < 25 then
			return
		end
		const center = if outside then Study.Center else zone.Position
		const size = if outside then Study.Size+Vector3.new(20,0,20) else zone.Size
		const coords, scale = fieldView(field, center, size, now, cfg, zoom(field),frame~=nil)
		tools(field,center,size,coords,scale,cfg,frame,playing)
		const function project(pos)
			return Vector2.new(coords(pos))
		end
		const pos = if frame then frame.pos else State.Root.Position
		player.Visible = math.abs(pos.X-center.X) <= size.X/2 + 5 and math.abs(pos.Z-center.Z) <= size.Z/2 + 5
		local last = project(pos)
		player.Position = UDim2.fromOffset(last.X, last.Y)
		for _, tile in heat do tile.Visible = false end
		if cfg.smart_heat and not cfg.flower_heat and not frame then
			const cells, peak = Session.Heat(field, now, cfg)
			for i = 1, math.min(#cells, 80) do
				const cell = cells[i]
				const tile = heat[i] or shape(Utils.Ice, 12, 2)
				heat[i] = tile
				const at = project(cell.pos)
				tile.Position = UDim2.fromOffset(at.X, at.Y)
				tile.Size = UDim2.fromOffset(15 * scale, 15 * scale)
				tile.BackgroundColor3 = Color3.fromRGB(57, 98, 197):Lerp(Color3.fromRGB(255, 158, 54), cell.rate / math.max(1, peak))
				tile.BackgroundTransparency = 0.58
				tile.Visible = true
			end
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

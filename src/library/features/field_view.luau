local Plot = require("@s/features/ai/field_plot")
local Items = require("@s/listeners/state").Items
local Catalog = require("@s/utils/constants/priority_tokens")
local Utils = require("@s/library/utils")
local Text = require("@s/library/preferences").Text

return function(map, publish)
	local flowers = Instance.new("Frame")
	flowers.Name = "Flowers"
	flowers.Size = UDim2.fromScale(1,1)
	flowers.BackgroundTransparency = 1
	flowers.ZIndex = 1
	flowers.Parent = map
	local tiles, cells, active, free = {}, {}, {}, {}
	local cached, source, bounds, rendered, refresh = nil, nil, nil, 0, 0
	local focus, hover, pinnedUntil = nil, nil, 0
	local function describe()
		local now = os.clock()
		if now >= pinnedUntil then focus = nil end
		local marker = focus or hover
		if map.Visible == false then return end
		if marker and marker.token and marker.token.End > now then
			publish("map_info", marker.name .. "   ·   " .. math.ceil(marker.token.End - now) .. Text(" sec"))
		else
			publish("map_info", Text(cached or "—") .. "   ·   " .. #cells .. " " .. Text("flowers"))
		end
	end
	local function create()
		local icon = Instance.new("ImageButton")
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.BackgroundColor3 = Color3.fromRGB(11, 20, 39)
		icon.BorderSizePixel = 0
		icon.Size = UDim2.fromOffset(15, 15)
		Utils.AddCorner(icon, 8)
		local border = Utils.AddBorder(icon, Utils.Ice)
		icon.Parent = map
		local marker = { icon = icon, border = border }
		icon.MouseEnter:Connect(function()
			hover = marker
			describe()
		end)
		icon.MouseLeave:Connect(function()
			if hover == marker then hover = nil end
			describe()
		end)
		icon.Activated:Connect(function()
			-- Repeated taps cycle through pickups that overlap on a small map.
			local near = {}
			for _, other in active do
				if (marker.icon.AbsolutePosition - other.icon.AbsolutePosition).Magnitude <= 10 then
					table.insert(near, other)
				end
			end
			table.sort(near, function(a,b)
				return a.name < b.name or a.name == b.name and a.token.End < b.token.End
			end)
			local previous = if os.clock() < pinnedUntil then table.find(near, focus) else nil
			focus = if previous then near[previous % #near + 1] else marker
			pinnedUntil = os.clock() + 3
			describe()
		end)
		return marker
	end
	local function release(token, marker)
		if hover == marker then hover = nil end
		if focus == marker then focus, pinnedUntil = nil, 0 end
		marker.icon.Visible = false
		marker.token = nil
		active[token] = nil
		table.insert(free, marker)
	end
	local painted,nextPaint,version,threshold,paintedCount=nil,0,0,0,0
	local function update(field, center, size, now, cfg, view, replay)
		local dimensions = map.AbsoluteSize / require("@s/library/features/scale").Of(map)
		local base, scale = Plot.Layout(center, size, dimensions.X, dimensions.Y)
		local zoom = if view then view.zoom else 1
		local dx = dimensions.X * (1-zoom)/2 + (if view then view.x else 0)
		local dy = dimensions.Y * (1-zoom)/2 + (if view then view.y else 0)
		flowers.Position = UDim2.fromOffset(dx, dy)
		flowers.Size = UDim2.fromScale(zoom, zoom)
		local function project(pos)
			local x, y = base(pos)
			return dx + x*zoom, dy + y*zoom
		end
		local root = workspace:FindFirstChild("Flowers")
		if cached ~= field or source ~= root or bounds ~= dimensions or now >= refresh then
			painted=nil
			local rescan = cached ~= field or source ~= root or now >= refresh
			if rescan then
				cells = if field=="Outside field" then {} else Plot.Flowers(root, center, size)
				refresh = if #cells == 0 then now + 3 elseif root then now + 30 else math.huge
			end
			if cached ~= field or source ~= root or bounds ~= dimensions then
				for _, tile in tiles do tile.Visible = false end
			end
			for i = #cells + 1, #tiles do tiles[i].Visible = false end
			cached, source, bounds, rendered = field, root, dimensions, 0
		end
		-- Reuse the same image pool across fields. No per-flower event listeners.
		for i = rendered+1, math.min(#cells, rendered + (if cfg.perf_slow then 90 else 160)) do
			local cell = cells[i]
			local tile = tiles[i]
			if not tile then
				tile = Instance.new("ImageLabel")
				tile.AnchorPoint = Vector2.new(0.5,0.5)
				tile.BorderSizePixel = 0
				tile.ImageTransparency = 0.24
				tile.BackgroundTransparency = 0.42
				tile.Parent = flowers
				tiles[i] = tile
			end
			local x, y = base(cell.pos)
			tile.Position = UDim2.fromScale(x/dimensions.X, y/dimensions.Y)
			tile.Size = UDim2.fromScale(math.max(2, cell.width*scale - 0.5)/dimensions.X, math.max(2, cell.depth*scale - 0.5)/dimensions.Y)
			tile.Image = cell.image
			tile.ImageColor3 = cell.tint or Color3.new(1,1,1)
			tile.BackgroundColor3 = cell.color
			tile.Visible = true
			rendered = i
		end
		local plot=if not replay and cfg.smart_heat and cfg.flower_heat then Plot.Plots[field] else nil
		if plot~=painted or (plot and now>=nextPaint and (version~=plot.version or threshold~=cfg.ai_samples or paintedCount~=rendered)) then
			painted,nextPaint=plot,now+1
			version,threshold,paintedCount=if plot then plot.version else 0,cfg.ai_samples,rendered
			local peak=1
			if plot then
				for _,row in plot.rows do if row.time>=cfg.ai_samples then peak=math.max(peak,row.rate) end end
			end
			for i=1,rendered do
				local cell,tile=cells[i],tiles[i]
				local row=plot and plot.rows[Plot.Key(cell.pos)]
				local measured=row and row.time>=cfg.ai_samples
				tile.BackgroundColor3=if measured then Color3.fromRGB(57,98,197):Lerp(Color3.fromRGB(255,158,54),row.rate/peak) else cell.color
				tile.BackgroundTransparency=if measured then 0.08 else 0.42
				tile.ImageTransparency=if measured then 0.76 else 0.24
			end
		end
		for _, marker in active do marker.live = false end
		if cfg.smart_icons and not replay then
			Plot.Tokens(Items, field, center, size, now, function(token, duplicate)
				if cfg.map_priority_only and not cfg.priority_tokens[token.PriorityName or Catalog.Identify(token.Icon)] then return end
				local marker = active[token]
				if not marker then
					marker = table.remove(free) or create()
					marker.token = token
					local id = token.Icon:match("%d+")
					marker.key = token.PriorityName or Catalog.Identify(token.Icon) or ("#" .. (id or "?"))
					local name = Catalog.Variant(token.Icon) or marker.key
					marker.name = if duplicate then "×2  " .. name else name
					marker.icon.Image = if id then "rbxassetid://" .. id else token.Icon
					marker.icon.Name = marker.name
					active[token] = marker
				end
				marker.live = true
				if cfg.map_timers and not marker.timer then
					local timer=Instance.new("TextLabel")
					timer.Size=UDim2.fromOffset(28,13)
					timer.AnchorPoint=Vector2.new(0.5,1)
					timer.Position=UDim2.fromScale(0.5,0)
					timer.Font=Enum.Font.BuilderSansBold
					timer.TextSize=11
					timer.TextColor3=Color3.new(1,1,1)
					timer.TextStrokeTransparency=0.15
					timer.BackgroundTransparency=1
					timer.ZIndex=8
					timer.Parent=marker.icon
					marker.timer=timer
				end
				if marker.timer then
					marker.timer.Visible=cfg.map_timers
					marker.timer.Text=tostring(math.ceil(token.End-now))
				end
				local priority = cfg.priority_tokens[marker.key]
				marker.icon.Position = UDim2.fromOffset(project(token.Position))
				marker.icon.ZIndex = if marker == focus then 7 elseif priority then 6 else 5
				marker.border.Color = if priority then Utils.Pink elseif duplicate then Utils.Ice else Utils.Muted
				marker.border.Thickness = if priority then 2 else 1
				marker.icon.Visible = true
			end)
		end
		for token, marker in active do
			if not marker.live then release(token, marker) end
		end
		describe()
		return project, scale * zoom
	end
	return update
end

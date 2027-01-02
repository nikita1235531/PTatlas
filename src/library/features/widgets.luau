const Config = require("@s/core/config")
const Prefs = require("@s/library/preferences")
const Scale = require("@s/library/features/scale")
const Layout = require("@s/library/features/hud_layout")
const Metrics = require("@s/library/features/metrics")
const State = require("@s/state")
const U = require("@s/library/utils")
const Motion = require("@s/library/motion")
const cfg = Config.State

local function box(parent,name,w,h,r)
	local f = Instance.new("Frame")
	f.Name = name
	f.BorderSizePixel = 0
	f.BackgroundColor3 = U.BackgroundColor
	f.Size = UDim2.fromOffset(w,h)
	U.AddCorner(f,r)
	f.Parent = parent
	return f
end

local function text(parent,x,y,w,size,color)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Text = "—"
	t.Font = Enum.Font.BuilderSansBold
	t.TextSize = size
	t.TextColor3 = color
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextTruncate = Enum.TextTruncate.AtEnd
	t.Size = UDim2.fromOffset(w,18)
	t.Position = UDim2.fromOffset(x,y)
	t.Parent = parent
	return t
end

return function(screen, quick)
	local entries, editing, selected = {}, false, 1
	local storage = Prefs.Extra
	local shade = Instance.new("TextButton")
	shade.Name = "LayoutBackdrop"
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Modal = true
	shade.Visible = false
	shade.ZIndex = 75
	shade.Size = UDim2.fromScale(1,1)
	shade.BorderSizePixel = 0
	shade.BackgroundColor3 = Color3.fromHex("060912")
	shade.BackgroundTransparency = 0.30
	shade.Parent = screen
	local bar = box(screen,"WidgetEditor",470,88,14)
	bar.Visible = false
	bar.ZIndex = 85
	bar.AnchorPoint = Vector2.new(0.5,1)
	bar.Position = UDim2.new(0.5,0,1,-10)
	local barZoom = Instance.new("UIScale",bar)
	U.AddBorder(bar,U.Line)
	local percent = text(bar,48,48,55,13,U.Ice)
	percent.TextXAlignment = Enum.TextXAlignment.Center
	percent.ZIndex = 86
	local function button(x,y,w,fn)
		local b = Instance.new("TextButton")
		b.Position = UDim2.fromOffset(x,y)
		b.Size = UDim2.fromOffset(w,31)
		b.ZIndex = 86
		b.BorderSizePixel = 0
		b.BackgroundColor3 = U.ObjectColor
		b.TextColor3 = U.Text
		b.Font = Enum.Font.BuilderSansBold
		b.TextSize = 12
		b.Text = ""
		U.AddCorner(b,8)
		Motion.Button(b)
		b.Activated:Connect(fn)
		b.Parent = bar
		return b
	end
	local function save()
		for _,e in entries do
			storage[e.key] = table.clone(e.state)
		end
		Prefs.Save()
	end
	local function layout()
		local v = screen.AbsoluteSize
		if v.X <= 0 or v.Y <= 0 then return end
		barZoom.Scale = math.min(Scale.Factor(),math.max(0.01,(v.X-8)/470),v.Y/190)
		local onTop = entries[selected] and entries[selected].state.y > 0.66
		bar.AnchorPoint = Vector2.new(0.5,if onTop then 0 else 1)
		bar.Position = UDim2.new(0.5,0,if onTop then 0 else 1,if onTop then 10 else -10)
		for i,e in entries do
			local f, s = e.node, e.state
			local w,h = f.Size.X.Offset,f.Size.Y.Offset
			local z,x,y,dx,dy = Layout.Fit(v.X,v.Y,w,h,Scale.Factor(),s)
			e.dx,e.dy = dx,dy
			e.zoom.Scale = z
			f.Position = UDim2.fromOffset(x,y)
			f.Visible = s.shown
			f.ZIndex = if editing then (if selected == i then 83 else 81) else 0
			e.cover.Visible = editing
			e.outline.Transparency = if editing and selected==i then 0 else 0.62
			e.outline.Color = if editing and selected==i then U.Ice else U.Line
			e.show.Text = if s.shown then "✓" else "○"
			e.show.TextColor3 = if s.shown then U.Ice else U.Muted
			e.tab.Text = e.name
			e.tab.BackgroundColor3 = if i==selected then U.ObjectLightColor else U.ObjectColor
			e.tab.TextColor3 = if i==selected then U.Ice else U.Text
		end
		if entries[selected] then percent.Text = tostring(entries[selected].state.scale) .. "%" end
	end
	local function setVisible(e, value)
		e.state.shown = value
		if e.key=="widgetFarm" then Config.Set("farm_hud",value) end
		layout()
		save()
	end
	local function draggable(area,i,always)
		local d = Instance.new("UIDragDetector")
		d.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		d.Parent = area
		local origin, sx, sy
		d.DragStart:Connect(function(p)
			if not editing and not always then return end
			local e = entries[i]
			if editing then selected=i layout() end
			origin,sx,sy=p,e.state.x*e.dx,e.state.y*e.dy
		end)
		d.DragContinue:Connect(function(p)
			if not origin then return end
			local e = entries[i]
			Layout.Move(e.state,sx+p.X-origin.X,sy+p.Y-origin.Y,e.dx,e.dy)
			layout()
		end)
		d.DragEnd:Connect(function()
			if origin then origin=nil save() end
		end)
	end
	local function register(f,key,name,defaults,dragArea)
		local i = #entries+1
		local s = Layout.Read(storage[key],defaults)
		if key=="widgetFarm" then
			s.scale,s.shown = cfg.hud_scale or 100,cfg.farm_hud==true
			if not storage[key] and type(storage.hudPos)=="table" then
				local p,v = storage.hudPos,screen.AbsoluteSize
				local _,_,_,dx,dy = Layout.Fit(v.X,v.Y,f.Size.X.Offset,f.Size.Y.Offset,Scale.Factor(),s)
				Layout.Move(s,p[1]*v.X+p[2]-6,p[3]*v.Y+p[4]-6,dx,dy)
			end
		end
		local cover = Instance.new("TextButton")
		cover.Name = "MoveWidget"
		cover.Text = ""
		cover.AutoButtonColor = false
		cover.Size = UDim2.fromScale(1,1)
		cover.BackgroundTransparency = 1
		cover.Visible = false
		cover.ZIndex = 84
		cover.Parent = f
		local e = {node=f,key=key,state=s,name=name,defaults=defaults,cover=cover,
			zoom=Instance.new("UIScale",f),outline=U.AddBorder(f,U.Line)}
		entries[i]=e
		e.show=button(10+(i-1)*114,9,28,function()
			selected=i
			setVisible(e,not s.shown)
		end)
		e.tab=button(40+(i-1)*114,9,78,function()
			selected=i
			if not s.shown then setVisible(e,true) else layout() end
		end)
		draggable(cover,i,false)
		if dragArea then draggable(dragArea,i,true) end
		layout()
		return e
	end

	local island=box(screen,"DynamicIsland",324,44,22)
	island.ClipsDescendants=true
	local expanded=false
	local status=require("@s/library/features/island_status")
	local dot=box(island,"Status",8,8,4)
	dot.Position=UDim2.fromOffset(15,18)
	local rate=text(island,31,12,100,14,U.Ice)
	local job=text(island,135,12,114,12,U.Text)
	local bag=text(island,250,4,55,11,U.Text)
	bag.TextXAlignment=Enum.TextXAlignment.Center
	local track=box(island,"Capacity",49,5,3)
	track.BackgroundColor3=U.ObjectLightColor
	track.Position=UDim2.fromOffset(253,26)
	local fill=box(track,"Pollen",0,5,3)
	local tap=Instance.new("TextButton")
	tap.Text=""
	tap.BackgroundTransparency=1
	tap.Size=UDim2.new(1,0,0,44)
	tap.Parent=island
	local islandEntry=register(island,"widgetIsland","Island",{x=0.5,y=0,shown=true})
	local location=text(island,16,42,235,12,U.Muted)
	local boost=text(island,16,64,292,12,U.Ice)
	local event=text(island,16,85,292,12,U.Lilac)
	local open=Instance.new("TextButton")
	open.Position=UDim2.fromOffset(254,41)
	open.Size=UDim2.fromOffset(51,22)
	open.Text="F4  ↗"
	open.Font=Enum.Font.BuilderSansBold
	open.TextSize=11
	open.TextColor3=U.Text
	open.BackgroundColor3=U.ObjectLightColor
	open.BorderSizePixel=0
	U.AddCorner(open,7)
	open.Parent=island
	local function refreshIsland()
		if expanded then location.Text,boost.Text,event.Text=status() end
	end
	local function expand(value)
		value=value and not editing and island.Visible
		if value==expanded then return end
		expanded=value
		island.Size=UDim2.fromOffset(324,if value then 114 else 44)
		for _,node in {location,boost,event,open} do node.Visible=value end
		layout()
		if value then
			refreshIsland()
			for _,node in {location,boost,event} do
				node.TextTransparency=0.8
				Motion.Play(node,Motion.Enter,{TextTransparency=0})
			end
		end
	end
	for _,node in {location,boost,event,open} do node.Visible=false end
	local touch,hovering,signature,untilTime=false,false,nil,0
	island.MouseEnter:Connect(function()
		hovering=true
		local input=require("@s/services").UserInputService
		if not touch and (not input or input:GetLastInputType()~=Enum.UserInputType.Touch) then expand(true) end
	end)
	island.MouseLeave:Connect(function()
		hovering=false
		if untilTime>os.clock() then return end
		if not touch then expand(false) end
	end)
	island:GetPropertyChangedSignal("Visible"):Connect(function()
		if not island.Visible then touch=false expand(false) end
	end)
	tap.Activated:Connect(function(input)
		if editing then return end
		touch=input~=nil and input.UserInputType==Enum.UserInputType.Touch
		if touch then expand(not expanded) else expand(false) quick() end
	end)
	open.Activated:Connect(function()
		if not editing then touch=false expand(false) quick() end
	end)

	local graph=box(screen,"HoneyChart",206,76,13)
	local title=text(graph,12,6,96,11,U.Muted)
	local total=text(graph,108,6,86,13,U.Ice)
	total.TextXAlignment=Enum.TextXAlignment.Right
	local bars={}
	for i=1,30 do
		local barNode=box(graph,"Sample",4,1,2)
		barNode.AnchorPoint=Vector2.new(0,1)
		barNode.Position=UDim2.fromOffset(14+6*(i-1),65)
		barNode.BackgroundColor3=if i==30 then U.Ice else U.Lilac
		bars[i]=barNode
	end
	register(graph,"widgetChart","Graph",{x=1,y=0.35,shown=false})
	local timer=box(screen,"SessionClock",152,48,12)
	local duration=text(timer,12,5,128,14,U.Ice)
	local progress=text(timer,12,24,128,11,U.Text)
	register(timer,"widgetClock","Session",{x=.85,y=.65,shown=false})
	Metrics.Bind(island,function(values,hourly,earned,fraction,elapsed)
		local seconds=math.floor(elapsed or 0)
		duration.Text=string.format("%02d:%02d:%02d",seconds//3600,seconds//60%60,seconds%60)
		progress.Text=earned.."  ·  "..(if fraction<0 then "—" else math.round(fraction*100).."%")
		if island.Visible then
			if cfg.island_events and not editing then
				local place,timer,line,key=status()
				if key and key~="" and key~=signature and not touch then
					untilTime=os.clock()+5
					expand(true)
				elseif untilTime>0 and os.clock()>=untilTime then
					untilTime=0
					if not hovering and not touch then expand(false) end
				end
				signature=key
				if expanded then location.Text,boost.Text,event.Text=place,timer,line end
			else
				if untilTime>0 and not hovering and not touch then expand(false) end
				untilTime=0
				refreshIsland()
			end
			local active=cfg.autofarm
			dot.BackgroundColor3=if active then Color3.fromHex("79E8BE") else U.Muted
			rate.Text=hourly .. (if Prefs.English() then " / h" else " / ч")
			local taskName=State.Task1 and State.Task1.Name
			if not taskName or taskName=="setfield" then taskName=State.Task2 and State.Task2.Name or State.Status end
			job.Text=if not active then Prefs.Text("Idle") elseif not taskName or taskName=="farm" or taskName=="flower" then Prefs.Text("Gathering") else Prefs.Text(taskName)
			bag.Text=if fraction<0 then "—" else tostring(math.round(fraction*100)).."%"
			fill.Size=UDim2.fromScale(math.clamp(fraction,0,1),1)
			fill.BackgroundColor3=if fraction>=0.95 then Color3.fromHex("FF8F9F") else U.Ice
		end
		if graph.Visible then
			title.Text=Prefs.Text("Session Honey")
			total.Text=earned
			local high=math.max(1,table.unpack(values))
			for i,value in values do bars[i].Size=UDim2.fromOffset(4,math.max(1,math.round(36*value/high))) end
		end
	end)
	local function adjust(delta)
		local e=entries[selected]
		if not e.state.shown then setVisible(e,true) end
		e.state.scale=math.clamp(e.state.scale+delta,70,160)
		if e.key=="widgetFarm" then Config.Set("hud_scale",e.state.scale) end
		layout()
	end
	button(10,44,36,function() adjust(-10) end).Text="−"
	button(105,44,36,function() adjust(10) end).Text="+"
	local reset=button(147,44,89,function()
		for _,e in entries do
			e.state.x,e.state.y,e.state.scale=e.defaults.x,e.defaults.y,100
		end
		Config.Set("hud_scale",100)
		layout()
	end)
	local function finish()
		if not editing then return false end
		editing=false
		bar.Visible=false
		shade.Visible=false
		layout()
		save()
		return true
	end
	local done=button(242,44,104,finish)
	done.Modal=true
	done.TextColor3=U.Ice
	Prefs.Watch(bar,function()
		reset.Text=Prefs.Text("Reset")
		done.Text=if Prefs.English() then "Done" else "Готово"
		entries[3].name=if Prefs.English() then "Session" else "Сессия"
		entries[2].name=if Prefs.English() then "Chart" else "График"
		layout()
	end)
	Scale.Bind(bar,screen,layout)
	return {
		Attach=function(f,area)
			local e=register(f,"widgetFarm","Farm HUD",{x=0.5,y=0.16,shown=false},area)
			f.Destroying:Once(Config.Subscribe("farm_hud",function(v) e.state.shown=v layout() end))
			f.Destroying:Once(Config.Subscribe("hud_scale",function(v) e.state.scale=v layout() end))
			f:GetPropertyChangedSignal("Size"):Connect(layout)
		end,
		Edit=function() touch=false expand(false) editing=true shade.Visible=true bar.Visible=true layout() end,
		Finish=finish, Editing=function() return editing end,
		ToggleIsland=function() touch=false expand(false) setVisible(islandEntry,not islandEntry.state.shown) end,
		IslandVisible=function() return islandEntry.state.shown end,
	}
end
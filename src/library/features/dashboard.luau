local Config=require("@s/core/config")
local cfg=Config.State
local session=require("@s/features/ai/session")
local stats=session.Stats
local State=require("@s/state")
local Field=require("@s/movement/field")
local Remotes=require("@s/remotes")
local Items=require("@s/listeners/state").Items
local Prefs=require("@s/library/preferences")
local format=require("@s/utils/format").FormatNum
local rare={["Star Treat"]=true,["Star Jelly"]=true,["Mythic Egg"]=true,["Diamond Egg"]=true,["Super Smoothie"]=true,["Turpentine"]=true,["Gifted Silver Egg"]=true}
local policy=require("@s/features/field_policy")
local function boost()
	local best
	if cfg.smart_boost and cfg.ai_enabled then
		best=policy.Boost(Field.FieldNames,Remotes.GetBuffTile,workspace:GetServerTimeNow())
	end
	if stats.ActiveBoost~=best then
		stats.ActiveBoost=best
		if cfg.autofarm and State.Task1 and State.Task1.Name=="setfield" then State.Context.Cancelled=true end
	end
end
local function bees(ui)
	local folder=workspace:FindFirstChild("Bees")
	local points=stats.Bees or {}
	table.clear(points)
	stats.Bees,stats.Prediction=points,nil
	local mapping=ui.Screen.Enabled and ui.Main.Visible and cfg.perf_preview and cfg.map_entities and State.SelectedTab and State.SelectedTab.Name=="AI"
	if not folder or not State.Root or not (cfg.autofarm and cfg.smart_bees or mapping) then return end
	local start=State.Root.Position
	local best=math.huge
	for _,bee in folder:GetChildren() do
		local part=if bee:IsA("Model") then bee.PrimaryPart elseif bee:IsA("BasePart") then bee else nil
		if not part or (start-part.Position).Magnitude>100 then continue end
		table.insert(points,part.Position)
		if not (cfg.autofarm and cfg.smart_bees) then if #points>=60 then break end continue end
		local velocity=part.AssemblyLinearVelocity
		local pos=part.Position+velocity*0.3
		local gap=(pos-start).Magnitude
		local score=gap+velocity.Magnitude*0.75
		if gap>6 and gap<20 and score<best and velocity.Magnitude<15 then
			best,stats.Prediction=score,Vector3.new(pos.X,start.Y,pos.Z)
		end
		if #points>=60 then break end
	end
end
local function publish(key,value)
	local fn=Config.GetUpdateEvent(key)
	if fn then fn(value) end
end
return function(ui)
	local screen=ui.Screen
	local extra=Prefs.Extra
	for _,id in {"theme","theme_field","ui_scale","hud_scale","farm_hud","rare_alert","hud_compact","hud_fps","hud_opacity"} do
		if id=="theme" and extra.theme=="Dark" then extra.theme="Red" end
		local value=extra[id]
		if value~=nil and type(value)==type(cfg[id]) then
			local slider=Config.Sliders[id]
			if slider and type(value)=="number" then
				value=Config.GetSliderValue(value,slider.Min,slider.Max,slider.Options and slider.Options.Step)
			end
			if not Config.Choices[id] or Config.Choices[id][value] then Config.Set(id,value,true) end
		end
		screen.Destroying:Once(Config.Subscribe(id,function(v) extra[id]=v Prefs.Save() end))
	end
	local Scale=require("@s/library/features/scale")
	local bounds=require("@s/library/elements/bounds")
	local hud=Instance.new("Frame")
	hud.Name="FarmHUD"
	hud.Position=UDim2.new(0.5,-169,0,50)
	local colors=require("@s/library/utils")
	hud.BackgroundColor3=colors.FolderColor
	hud.BorderSizePixel=0
	hud.Visible=false
	hud.Parent=screen
	colors.AddCorner(hud,12)
	colors.AddBorder(hud,colors.Line).Transparency=0.25
	local rail=Instance.new("Frame")
	rail.BorderSizePixel=0
	rail.Position=UDim2.new(0,9,0,9)
	rail.Size=UDim2.new(0,3,1,-18)
	rail.BackgroundColor3=colors.Ice
	colors.AddCorner(rail,2)
	rail.Parent=hud
	local info=Instance.new("TextLabel")
	info.Name="DragArea"
	info.BackgroundTransparency=1
	info.TextColor3=colors.Text
	info.TextXAlignment=Enum.TextXAlignment.Left
	info.Position=UDim2.fromOffset(21,0)
	info.Font=Enum.Font.BuilderSansMedium
	info.TextSize=13
	info.TextTruncate=Enum.TextTruncate.AtEnd
	info.Text=""
	info.Active=true
	info.Size=UDim2.new(1,-94,1,0)
	info.Parent=hud
	local details=Instance.new("TextLabel")
	details.BackgroundTransparency=1
	details.TextColor3=colors.Muted
	details.Font=Enum.Font.BuilderSansMedium
	details.TextSize=11
	details.Text=""
	details.TextXAlignment=Enum.TextXAlignment.Left
	details.TextTruncate=Enum.TextTruncate.AtEnd
	details.Position=UDim2.fromOffset(0,5)
	details.Size=UDim2.new(1,0,0,17)
	details.Parent=info
	local income=details:Clone()
	income.Font=Enum.Font.BuilderSansBold
	income.TextColor3=colors.Ice
	income.TextSize=14
	income.Parent=info
	require("@s/library/elements/farm_toggle")(hud)
	local scale=Instance.new("UIScale",hud)
	local function move(x,y)
		local size=hud.Size
		local v=screen.AbsoluteSize
		if v.X<=0 or v.Y<=0 then return end
		hud.Position=UDim2.fromOffset(bounds(x,y,size.X.Offset*scale.Scale,size.Y.Offset*scale.Scale,v.X,v.Y,4))
	end
	local drag=Instance.new("UIDragDetector",info)
	drag.ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset
	local origin
	drag.DragStart:Connect(function(p) origin=hud.AbsolutePosition-p end)
	drag.DragContinue:Connect(function(p)
		if origin then move(origin.X+p.X,origin.Y+p.Y) end
	end)
	drag.DragEnd:Connect(function() origin=nil end)
	local function resize()
		local width=if cfg.hud_compact then 300 else 338
		local height=if cfg.hud_compact then 40 else 54
		details.Visible=not cfg.hud_compact
		income.Position=UDim2.fromOffset(0,if cfg.hud_compact then 0 else 21)
		income.Size=UDim2.new(1,0,0,if cfg.hud_compact then 40 else 26)
		hud.Size=UDim2.fromOffset(width,height)
		local v=screen.AbsoluteSize
		scale.Scale=math.min(Scale.Factor()*(cfg.hud_scale or 100)/100,math.max(.1,(v.X-8)/width),math.max(.1,(v.Y-8)/height))
		local pos=hud.Position
		move(v.X*pos.X.Scale+pos.X.Offset,v.Y*pos.Y.Scale+pos.Y.Offset)
	end
	resize()
	local function persist(node,key)
		local v=extra[key]
		if type(v)=="table" and #v==4 then
			local dim,size,a=screen.AbsoluteSize,node.AbsoluteSize,node.AnchorPoint
			local function fit(x,w,s,b) return math.clamp(x,w*b,math.max(w*b,s-w*(1-b))) end
			node.Position=UDim2.fromOffset(fit(v[1]*dim.X+v[2],size.X,dim.X,a.X),fit(v[3]*dim.Y+v[4],size.Y,dim.Y,a.Y))
		end
		local pending=false
		node:GetPropertyChangedSignal("Position"):Connect(function()
			local p=node.Position
			extra[key]={p.X.Scale,p.X.Offset,p.Y.Scale,p.Y.Offset}
			if not pending then pending=true task.delay(0.7,function() pending=false Prefs.Save() end) end
		end)
	end
	persist(ui.Main,"mainPos")
	persist(hud,"hudPos")
	Scale.Bind(hud,screen,resize)
	for _,id in {"hud_scale","hud_compact"} do
		hud.Destroying:Once(Config.Subscribe(id,resize))
	end
	local mobile=screen:FindFirstChild("MobileToggle")
	if mobile then persist(mobile,"mobilePos") end
	local refresh=require("@s/library/features/theme")(screen)
	local announced=setmetatable({},{__mode="k"})
	local log,last={},nil
	local access = require("@s/checks/key_policy")
	local expires = access.Expires
	if expires then
		local timer = screen:FindFirstChild("UniverseKeyCountdown", true)
		local pending = false
		local function updateTime()
			local ms = DateTime.now().UnixTimestampMillis
			local now = math.floor(ms / 1000)
			local ru = not Prefs.English()
			local value = access.countdown(expires, now, ru)
			if timer then timer.Text = value end
			publish("access_status", (if ru then "Ключ · " else "Key · ") .. value)
			-- A language switch refreshes the text without starting a second timer.
			if not pending and expires > now then
				pending = true
				task.delay(1 - ms % 1000 / 1000, function()
					pending = false
					if screen.Parent then updateTime() end
				end)
			end
		end
		Prefs.Watch(screen, updateTime)
	end
	local nextTimers=0
	local function tickUI()
		if State.SelectedTab and State.SelectedTab.Name=="Toys" and os.clock()>=nextTimers then
			nextTimers=os.clock()+1
			local data=Remotes.Cache()
			local play=Remotes.StatTools.GetTotalPlaytime(data,true)
			publish("dispenser_times",require("@s/features/dispenser_times")(workspace.Toys,data,workspace:GetServerTimeNow(),play,require("@s/utils/format").FormatTime,Prefs.Text("Ready")))
		end
		refresh()
		boost()
		bees(ui)
		local ru=not Prefs.English()
		local hour=stats.Rate*60
		local target=if cfg.autofarm and os.clock()-stats.Updated<3 then Prefs.Text(stats.Kind) else "—"
		local why=if stats.ActiveBoost then "boost · "..stats.ActiveBoost elseif stats.Kind=="Field" then (if ru then "обход поля" else "sweep") else (if ru then "приоритет и время" else "priority & time")
		local pos=stats.Route[1]
		if target=="—" then why=if ru then "ожидание" else "idle"
		elseif stats.Kind=="Bear Morph" then why=if ru then "обновление морфа" else "refresh morph"
		elseif stats.Kind=="Token Link" then why=if ru then "сбор цепочкой" else "link pickups"
		elseif stats.Kind=="Detour" then why=if ru then "обход препятствия" else "obstacle"
		elseif stats.Kind=="Field" and pos and stats.ForecastTarget==pos then why=if ru then "прогноз появления" else "spawn forecast"
		elseif stats.Kind=="Field" and stats.BeeTarget==pos and pos then why=if ru then "прогноз пчёл" else "bee prediction"
		elseif stats.TargetPos==pos and pos and stats.TargetEnd then
			why=string.format("%.1f",stats.TravelSeconds or 0)..(if ru then " с в пути · " else "s ETA · ")..math.max(0,math.ceil(stats.TargetEnd-stats.Updated))..(if ru then " с до исчезновения" else "s remaining")
		end
		local line=target.." · "..why
		if last~=line then
			last=line
			table.insert(log,1,line)
			log[4]=nil
			publish("decision_log",table.concat(log,"\n"))
		end
		publish("income_forecast",format(hour)..(if ru then "/ч   " else "/h   ")..format(hour*24)..(if ru then "/сут   " else "/d   ")..format(hour*168)..(if ru then "/нед" else "/wk"))
		hud.Visible=cfg.farm_hud
		if hud.Visible then
			local compact=cfg.hud_compact
			hud.BackgroundTransparency=cfg.hud_opacity/100
			local rate=format(hour)..(if ru then " мёда/ч" else " honey/h")
			local fps=if cfg.hud_fps then "   ·   "..session.Performance.FPS.." FPS" else ""
			local job=State.Task1 and State.Task1.Name
			if job and job~="setfield" then target=job elseif State.Task2 and target=="—" then target=State.Task2.Name end
			rail.BackgroundColor3=if cfg.autofarm then Color3.fromHex("82EAC5") else colors.Muted
			if not compact then details.Text=(State.FieldName or cfg.field or "—").." · "..target end
			income.Text=rate..fps
		end
		if cfg.rare_alert and State.Notify then
			for _,t in Items.TokensIdMap do
				if t.PriorityName and (rare[t.PriorityName] or t.Rare) and not announced[t] then
					announced[t]=true
					State.Notify(t.PriorityName,t.Field or "—",{Type="success"})
				end
			end
		end
	end
	task.spawn(function()
		while screen.Parent do
			local ok,err=pcall(tickUI)
			if not ok then warn("Universe HUD",err) end
			task.wait(if not ok or not cfg.autofarm then 1.5 elseif cfg.perf_slow or session.Limited(cfg) then 1 else 0.5)
		end
	end)
end

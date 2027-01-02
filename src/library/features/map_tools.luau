local picture=require("@s/library/elements/bss_icons")
local Art=require("@s/library/features/field_icons")
local Icons=require("@s/library/icons")
local State=require("@s/state")
local Items=require("@s/listeners/state").Items
local stats=require("@s/features/ai/session").Stats
local input=require("@s/services").UserInputService
local Prefs=require("@s/library/preferences")
local Study=require("@s/features/ai/study")
local Plot=require("@s/features/ai/field_plot")
local format=require("@s/utils/format").FormatNum
return function(ui,map,panel)
	local full,selecting,start=false,false,nil
	local world,field
	local size=map.Size
	local function button(x,width,label)
		local b=Instance.new("TextButton")
		b.Size=UDim2.fromOffset(width,24)
		b.Position=UDim2.fromOffset(x,6)
		b.Text=label
		b.BackgroundColor3=Color3.fromRGB(35,40,60)
		b.TextColor3=Color3.new(1,1,1)
		b.Font=Enum.Font.BuilderSansMedium
		b.TextSize=13
		b.ZIndex=22
		b.Parent=map
		Instance.new("UICorner",b)
		return b
	end
	local expand=button(6,34,"↗")
	local pick=button(44,76,"")
	local clear=button(124,29,"×")
	Prefs.Watch(pick,function() pick.Text=if Prefs.English() then "Area" else "Участок" end)
	local pots=button(157,50,"     ›")
	local sprout=Art.Sprout(pots)
	sprout.Size=UDim2.fromOffset(17,17)
	sprout.Position=UDim2.new(0,13,0.5,0)
	local back,pause,skip,live=button(44,40,"−30"),button(88,40,"Ⅱ"),button(132,40,"+30"),button(176,40,"×")
	for _,b in {back,pause,skip,live} do b.Visible=false end
	back.Activated:Connect(function() Study.Seek(-30) end)
	skip.Activated:Connect(function() Study.Seek(30) end)
	pause.Activated:Connect(Study.Pause)
	live.Activated:Connect(function() require("@s/core/config").RunAction("replay_stop") end)
	pots.Activated:Connect(function()
		local fields={}
		for _,p in State.VisiblePots or State.MapPots or {} do
			if p.field and p.field~="" then table.insert(fields,p.field) end
		end
		table.sort(fields)
		State.PotView=fields[(table.find(fields,State.PotView) or 0)+1]
		pots.Text=if State.PotView then "     › "..table.find(fields,State.PotView) else "     ›"
	end)
	local info=button(6,205,"")
	info.Position=UDim2.new(0,6,1,-59)
	info.Visible=false
	info.Activated:Connect(function() info.Visible=false end)
	local rect=Instance.new("Frame")
	rect.BackgroundColor3=Color3.fromRGB(75,247,201)
	rect.BackgroundTransparency=0.8
	rect.BorderSizePixel=0
	rect.ZIndex=3
	rect.Visible=false
	rect.Parent=map
	Instance.new("UIStroke",rect).Color=rect.BackgroundColor3
	local function mode(on)
		selecting=on
		start=nil
		map:SetAttribute("Selecting",on)
		pick.BackgroundColor3=if on then Color3.fromRGB(26,116,94) else Color3.fromRGB(35,40,60)
	end
	local Scale=require("@s/library/features/scale")
	local zoom=Instance.new("UIScale",map)
	local function fit()
		zoom.Scale=if full then Scale.Factor() else 1
		map.Size=if full then UDim2.fromScale(1/zoom.Scale,1/zoom.Scale) else size
	end
	Scale.Bind(map,ui.Screen,fit)
	local function toggle()
		full=not full
		map.Parent=if full then ui.Screen else panel
		zoom.Name=if full then "UniverseScale" else "MapScale"
		fit()
		map.ZIndex=if full then 100 else 1
		expand.Text=if full then "↙" else "↗"
	end
	expand.Activated:Connect(toggle)
	ui.Main:GetPropertyChangedSignal("Visible"):Connect(function() if full and not ui.Main.Visible then toggle() end end)
	pick.Activated:Connect(function() mode(not selecting) end)
	clear.Activated:Connect(function() mode(false) State.FarmArea=nil rect.Visible=false end)
	local finger,tap,inspect
	local function localPoint(p)
		return (p-map.AbsolutePosition)/Scale.Of(map)
	end
	local function mouse()
		if finger then return localPoint(Vector2.new(finger.Position.X,finger.Position.Y)) end
		return localPoint(input:GetMouseLocation())
	end
	map.InputBegan:Connect(function(i)
		if inspect and not selecting and (i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1) then
			tap=localPoint(Vector2.new(i.Position.X,i.Position.Y))
		end
		if not selecting or not world or start then return end
		if i.UserInputType==Enum.UserInputType.Touch then finger=i
		elseif i.UserInputType==Enum.UserInputType.MouseButton1 then finger=nil else return end
		if mouse().Y>32 then start=mouse() end
	end)
	map.InputEnded:Connect(function(i)
		if not tap or not inspect or not world or selecting then return end
		if i.UserInputType~=Enum.UserInputType.Touch and i.UserInputType~=Enum.UserInputType.MouseButton1 then return end
		local p=localPoint(Vector2.new(i.Position.X,i.Position.Y))
		local origin=tap
		tap=nil
		if p.Y<=32 or (p-origin).Magnitude>5 then return end
		local row=Plot.Lookup(field,world(p))
		if row then
			info.Text=if row.time>0 then format(row.rate).." "..Prefs.Text("honey/min").." · "..(math.round(row.time*10)/10).."s" else "—"
			info.Visible=true
		end
	end)
	local function draw(a,b)
		rect.Position=UDim2.fromOffset(math.min(a.X,b.X),math.min(a.Y,b.Y))
		rect.Size=UDim2.fromOffset(math.abs(a.X-b.X),math.abs(a.Y-b.Y))
		rect.Visible=true
	end
	local drag=input.InputChanged:Connect(function() if start then draw(start,mouse()) end end)
	local stop=input.InputEnded:Connect(function(i)
		if not start or (finger and i~=finger) or (not finger and i.UserInputType~=Enum.UserInputType.MouseButton1) then return end
		local a,b=world(start),world(mouse())
		finger=nil
		local d=b-a
		if math.min(math.abs(d.X),math.abs(d.Z))>=8 then
			State.FarmArea={field=field,center=(a+b)/2,size=Vector3.new(math.abs(d.X),1,math.abs(d.Z))}
		end
		mode(false)
	end)
	map.Destroying:Once(function() drag:Disconnect() stop:Disconnect() end)
	local pool,trail,art={},{},{}
	return function(name,center,extent,coords,scale,cfg,replay,playing)
		inspect=not replay and cfg.smart_heat and cfg.flower_heat
		back.Visible,pause.Visible,skip.Visible,live.Visible=replay~=nil,replay~=nil,replay~=nil,replay~=nil
		pause.Text=if playing then "Ⅱ" else "▶"
		pick.Visible,clear.Visible,pots.Visible=not replay,not replay,not replay
		if replay then
			if selecting then mode(false) end
			rect.Visible,info.Visible=false,false
			for _,obj in pool do obj.Visible=false end
			table.clear(trail)
			return
		end
		if field~=name then table.clear(trail) mode(false) field=name info.Visible=false end
		local x,y=coords(center)
		world=function(p)
			return center+Vector3.new(math.clamp((p.X-x)/scale,-extent.X/2,extent.X/2),0,math.clamp((p.Y-y)/scale,-extent.Z/2,extent.Z/2))
		end
		if not start then
			local area=State.FarmArea
			rect.Visible=area~=nil and area.field==field
			if rect.Visible then draw(Vector2.new(coords(area.center-area.size/2)),Vector2.new(coords(area.center+area.size/2))) end
		end
		local n=0
		local function marker(pos,symbol,title,color,kind,uri)
			if typeof(pos)~="Vector3" or n>=140 then return end
			local d=pos-center
			if math.abs(d.X)>extent.X/2 or math.abs(d.Z)>extent.Z/2 or math.abs(d.Y)>30 then return end
			n+=1
			local b=pool[n]
			if not b then
				b=button(0,16,"")
				b.AnchorPoint=Vector2.new(0.5,0.5)
				b.ZIndex=4
				b.Activated:Connect(function() info.Text=b.Name info.Visible=true end)
				pool[n]=b
				art[n]=Art.Marker(b)
			end
			b.Name=title
			local side=if kind=="Planter" or kind=="Mob" then 22 elseif symbol=="·" then 9 else 16
			b.Size=UDim2.fromOffset(side,side)
			art[n](kind,uri)
			local mob=b:FindFirstChild("BSSPortrait")
			if kind=="Mob" and not mob then
				mob=Instance.new("ImageLabel")
				mob.Name="BSSPortrait"
				mob.BackgroundTransparency=1
				mob.Size=UDim2.fromScale(1,1)
				mob.ZIndex=5
				mob.Parent=b
			end
			if mob then mob.Visible=kind=="Mob" and picture(mob,uri) end
			b.Text=if mob and mob.Visible then "" else symbol
			b.TextColor3=Color3.fromHex(color)
			b.Position=UDim2.fromOffset(coords(pos))
			b.Visible=true
		end
		if cfg.map_bosses then
			local function boss(m,key)
				if not m or not m.Parent then return end
				local hp=m:FindFirstChildOfClass("Humanoid")
				if hp and hp.Health<=0 then return end
				local pos=m:GetPivot().Position
				local part=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if key and cfg.ai_predict and part then
					local velocity=part.AssemblyLinearVelocity
					local predicted=pos+velocity*math.min(cfg.ai_horizon/1000,10/math.max(1,velocity.Magnitude))
					local minimum=require("@s/features/battle").Orbits[key].min
					marker(predicted,"×",m.Name,"FFB551")
					for i=0,7 do
						local a=i*math.pi/4
						marker(predicted+Vector3.new(math.cos(a),0,math.sin(a))*minimum,"·",m.Name,"FF718A")
					end
				end
				marker(pos,"!",m.Name..(if hp then " · "..math.ceil(hp.Health).." HP" else ""),"FF718A","Mob",m.Name)
			end
			for key,id in {Mondo="mondo",CocoCrab="crab",KingBeetle="king_beetle",TunnelBear="tunnel_bear",StumpSnail="snail"} do boss(Items[key],id) end
			if Items.Vicious then boss(Items.Vicious.Instance,"vicious") end
			for key,id in {WindyMob="windy",Snowbear="snowbear",StickBug="stick_bug",Commando="commando"} do for m in Items[key] or {} do boss(m,id) end end
		end
		if cfg.map_trail then
			local pos=State.Root.Position
			if #trail==0 or (pos-trail[#trail]).Magnitude>3 then
				table.insert(trail,pos)
				if #trail>40 then table.remove(trail,1) end
			end
			for _,v in trail do marker(v,"·",Prefs.Text("Movement trail"),"BCADFF") end
		else table.clear(trail) end
		if cfg.map_pots or State.PotView then
			for _,p in State.VisiblePots or State.MapPots or {} do marker(p.pos,"",tostring(p.name).." "..math.floor(p.percent).."%","90FF99","Planter",Icons.Planters[p.name]) end
			end
		if cfg.map_mobs then
			for m in Items.Mob do
				local hp=m:FindFirstChildOfClass("Humanoid")
				if m.Parent and (not hp or hp.Health>0) then
					local root=m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
					local pos=m:GetPivot().Position
					marker(pos,"!",m.Name..(if hp then " · "..math.ceil(hp.Health).." HP" else ""),"FF6262","Mob",m.Name)
					if cfg.ai_predict and root then
						local future=pos+root.AssemblyLinearVelocity*(cfg.ai_horizon/1000)
						if (future-pos).Magnitude>1 then marker(future,"×",m.Name,"FFB551") end
					end
				end
			end
		end
		if cfg.map_entities then
			for _,row in {{"Bubble","","74CFFF"},{"Flame","▲","FF903A"},{"Mark","+","ECD4FF"},{"Coconut","●","CFAB83"}} do
				for key,v in Items[row[1]] or {} do
					local kind=if row[1]=="Bubble" then (if v.Gold then "Gold" else "Bubble") else nil
					marker(if typeof(key)=="Vector3" then key else v.Pos or v.Position,row[2],Prefs.Text(if kind=="Gold" then "Golden Bubble" else row[1]),row[3],kind)
				end
			end
			for _,pos in stats.Bees or {} do marker(pos,"·",Prefs.Text("Bee"),"FFF357") end
		end
		for i=n+1,#pool do pool[i].Visible=false end
	end
end

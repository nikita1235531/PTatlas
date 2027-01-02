-- The world miniature and its interactive overlays share one camera and scale.
local K = require("@s/library/features/panel_kit")
local T = K.T
local U = require("@s/library/utils")
local picture=require("@s/library/elements/bss_icons")
local Art = require("@s/library/features/field_icons")
local Icons = require("@s/library/icons")
local Data = require("@s/library/features/insight_data")
local State = require("@s/state")
local Services = require("@s/services")
local Items = require("@s/listeners/state").Items
local Config = require("@s/core/config")
local Field = require("@s/movement/field")
local Scale = require("@s/library/features/scale")
local Catalog = require("@s/utils/constants/priority_tokens")

-- Keep the preview in a small local coordinate space even on large maps.
local SCALE=1/12
local function platform(parent,cf,size,color)
	local block=Instance.new("Part")
	block.Anchored=true
	block.CanCollide=false
	block.CanQuery=false
	block.CanTouch=false
	block.CastShadow=false
	block.Material=Enum.Material.SmoothPlastic
	block.Size=size*SCALE
	block.CFrame=CFrame.new(cf.Position*SCALE)*cf.Rotation
	block.Color=Color3.fromHex(color)
	block.Parent=parent
	return block
end

return function(ui,tab)
	local page=tab.Left
	local root=K.Box(page.Frame,"WorldAtlas",0,408)
	local canvas=K.Box(root,"Terrain",42,280,U.BackgroundColor)
	canvas.ClipsDescendants=true
	local view=Instance.new("ViewportFrame")
	view.Size=UDim2.fromScale(1,1)
	view.BackgroundTransparency=1
	view.Ambient=Color3.fromRGB(178,187,224)
	view.LightColor=Color3.fromRGB(255,244,218)
	view.LightDirection=Vector3.new(-0.3,-1,-0.5)
	view.Parent=canvas
	local camera=Instance.new("Camera")
	camera.FieldOfView=44
	camera.Parent=view
	view.CurrentCamera=camera
	local geometry=Instance.new("WorldModel")
	geometry.Name="Model"
	geometry.Parent=view
	local scene=require("@s/library/features/world_scene")(geometry,SCALE)
	local zones,markers,actors={},{},{}
	local center,count=Vector3.zero,0
	local function scan()
		local folder=workspace:FindFirstChild("FlowerZones")
		if not folder then return end
		-- FlowerZones also contains distant challenge and hub parts. They must
		-- never set the overview bounds. Keep known fields across stream-outs.
		for _,part in folder:GetChildren() do
			local name=part.Name
			if not part:IsA("BasePart") or name=="None" or not Icons.Fields[name] then continue end
			local cf=part.CFrame
			local size=Vector3.new(part.Size.X,2,part.Size.Z)
			local z=zones[name]
			if z and z.cf==cf and z.size==size then continue end
			if z then z.model:Destroy() end
			local model=Instance.new("Model")
			model.Name=name
			model.Parent=geometry
			local hint=part:FindFirstChild("ColorGroup")
			local group=Field.FieldColors[name] or (hint and hint.Value)
			local color=if group=="Blue" then "438CD6" elseif group=="Red" then "D3607D" else "50B8A0"
			platform(model,cf*CFrame.new(0,-9,0),Vector3.new(size.X,10,size.Z),"283953")
			platform(model,cf*CFrame.new(0,-3,0),size,color)
			platform(model,cf*CFrame.new(0,-1.9,0),Vector3.new(math.max(1,size.X-5),0.4,math.max(1,size.Z-5)),
				if group=="Blue" then "3972B5" elseif group=="Red" then "B14968" else "338B80")
			local corners={}
			local lines=if z then z.lines else {}
			for i,pair in {{-1,-1},{1,-1},{1,1},{-1,1}} do
				corners[i]=cf:PointToWorldSpace(Vector3.new(pair[1]*size.X/2,1,pair[2]*size.Z/2))*SCALE
				if not lines[i] then
					local line=Instance.new("Frame")
					line.Name="FieldOutline"
					line.AnchorPoint=Vector2.new(.5,.5)
					line.BorderSizePixel=0
					line.Interactable=false
					line.Visible=false
					line.Parent=canvas
					lines[i]=line
				end
				lines[i].BackgroundColor3=Color3.fromHex(color)
			end
			zones[name]={model=model,cf=cf,size=size,pos=cf.Position,corners=corners,lines=lines}
		end
		local low,high
		count=0
		for _,z in zones do
			count+=1
			for _,p in z.corners do
				low=if low then low:Min(p) else p
				high=if high then high:Max(p) else p
			end
		end
		if low then center=(low+high)/2 end
	end

	-- Fit the actual projected corners, including rotated fields and elevation.
	local function fit(dir,w,h)
		local frame=CFrame.lookAt(center,center-dir)
		local focal=h/(2*math.tan(math.rad(camera.FieldOfView)/2))
		local distance=6
		for _,z in zones do
			for _,p in z.corners do
				local v=frame:PointToObjectSpace(p)
				local span=math.max(math.abs(v.X)/math.max(1,w/2-20),math.abs(v.Y)/math.max(1,h/2-20))
				distance=math.max(distance,v.Z+span*focal)
			end
		end
		return distance
	end
	-- A lightweight independent outline keeps the fields readable even on
	-- clients where the viewport texture is missing or slow to initialize.
	local function outline(z,w,h)
		local points={}
		for i,p in z.corners do
			local x,y=Data.Project(camera.CFrame:PointToObjectSpace(p),w,h,camera.FieldOfView)
			if x then points[i]=Vector2.new(x,y) end
		end
		for i,line in z.lines do
			local a,b=points[i],points[i%4+1]
			line.Visible=a~=nil and b~=nil
			if a and b then
				local d=b-a
				line.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
				line.Size=UDim2.fromOffset(d.Magnitude,2)
				line.Rotation=math.deg(math.atan2(d.Y,d.X))
			end
		end
	end

	local yaw,pitch,zoom=0.55,0.84,1
	local focus,follow=nil,false
	local layers=table.create(9,true)
	layers[0]=true
	local detail,expanded,pan=1,false,false
	local custom,objectName
	local pivot,distance=Vector3.zero,1
	local viewW,viewH=1,1
	local controls={}
	local status=K.Label(root,10,0,10,26,12,U.Ice)
	local helper=K.Label(root,10,0,10,20,11,U.Muted)
	local redraw
	local function magnify(step)
		zoom=math.clamp(zoom*step,0.45,32)
		redraw()
	end
	local function reset()
		yaw,pitch,zoom=0.55,0.84,1
		focus,follow=nil,false
		custom,objectName,pan=nil,nil,false
		redraw()
	end
	local order={1,2,3,5,6,7,8,9,0}
	local function toggle(layer)
		layers[layer]=not layers[layer]
		if focus and actors[focus] and actors[focus].kind==layer then focus=nil end
		redraw()
	end
	for _,i in order do
		controls[i]=K.Button(root,0,7,60,"",function() toggle(i) end)
	end
	local options=K.Button(root,0,0,90,"",function() expanded=not expanded redraw() end)
	local quality=K.Button(root,0,0,90,"",function() detail=detail%3+1 redraw() end)
	local mode=K.Button(root,0,0,90,"",function() pan=not pan redraw() end)
	local minus=K.Button(root,0,0,32,"−",function() magnify(0.78) end)
	local plus=K.Button(root,0,0,32,"+",function() magnify(1.28) end)
	local me=K.Button(root,0,0,65,"",function()
		follow=not follow
		focus,custom,objectName=nil,nil,nil
		zoom=if follow then math.max(zoom,3) else 1
		redraw()
	end)
	local home=K.Button(root,0,0,72,"",reset)
	local drag=Instance.new("UIDragDetector")
	drag.ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset
	drag.Parent=view
	view.Active=true
	local start,baseYaw,basePitch,basePivot,baseDistance
	drag.DragStart:Connect(function(p)
		start,baseYaw,basePitch,basePivot,baseDistance=p,yaw,pitch,pivot,distance
	end)
	drag.DragContinue:Connect(function(p)
		if not start then return end
		local dx,dy=(p.X-start.X)/Scale.Of(view),(p.Y-start.Y)/Scale.Of(view)
		if pan then
			if dx*dx+dy*dy<9 then return end
			local unit=2*baseDistance*math.tan(math.rad(camera.FieldOfView)/2)/viewH
			local right=Vector3.new(math.cos(yaw),0,-math.sin(yaw))
			local back=Vector3.new(math.sin(yaw),0,math.cos(yaw))
			custom=basePivot-(right*dx+back*dy/math.max(.35,math.sin(pitch)))*unit
			focus,follow,objectName=nil,false,nil
		else
			yaw=baseYaw-dx*.009
			pitch=math.clamp(basePitch+dy*.008,.26,1.50)
		end
		redraw()
	end)
	drag.DragEnd:Connect(function() start=nil end)
	view.InputChanged:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.MouseWheel then magnify(if input.Position.Z>0 then 1.15 else 1/1.15) end
	end)
	local press
	local function pointer(input)
		return input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch
	end
	view.InputBegan:Connect(function(input)
		if pointer(input) then press=input.Position end
	end)
	view.InputEnded:Connect(function(input)
		if not press or not pointer(input) then return end
		local delta=(input.Position-press).Magnitude
		press=nil
		if delta>5 then return end
		local factor=Scale.Of(view)
		local x=(input.Position.X-view.AbsolutePosition.X)/factor
		local y=(input.Position.Y-view.AbsolutePosition.Y)/factor
		local entry,point=scene.Pick(camera,viewW,viewH,x,y)
		if not entry then return end
		custom,objectName=point,entry.label or T("Игрок","Player")
		focus,follow=nil,false
		zoom=math.max(zoom,3)
		redraw()
	end)
	local nextScan,nextActors=0,0
	local function updateActors()
		local list={}
		local function add(id,kind,label,pos,icon)
			if typeof(pos)=="Vector3" then list[id]={kind=kind,label=label,pos=pos,icon=icon} end
		end
		for name,z in zones do add(name,0,name,z.pos,Icons.Fields[name]) end
		for _,player in Services.Players:GetPlayers() do
			local rootPart=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if rootPart then
				local self=player==Services.LocalPlayer
				local label=if self then T("Вы","You") elseif Config.State.anonymous then T("Игрок","Player") else player.DisplayName
				add(player,if self then 4 else 1,label,rootPart.Position)
			end
		end
		local function boss(m)
			if not m or not m.Parent or not (m:IsA("Model") or m:IsA("BasePart")) then return end
			local hp=m:FindFirstChildOfClass("Humanoid")
			if hp and hp.Health<=0 then return end
			add(m,2,m.Name..(if hp then " · "..math.ceil(hp.Health).." HP" else ""),m:GetPivot().Position)
		end
		for m in Items.Mob or {} do boss(m) end
		for m in Items.Aphid or {} do boss(m) end
		for _,name in {"Mondo","CocoCrab","KingBeetle","TunnelBear","StumpSnail"} do boss(Items[name]) end
		if Items.Vicious then boss(Items.Vicious.Instance) end
		for _,name in {"WindyMob","Snowbear","StickBug","Commando"} do for m in Items[name] or {} do boss(m) end end
		for _,pot in State.VisiblePots or State.MapPots or {} do
			local id="pot:"..pot.name..":"..tostring(pot.pos)
			add(id,3,pot.name.."  ·  "..math.floor(pot.percent or 0).."%",pot.pos,Icons.Planters[pot.name])
		end
		local now=os.clock()
		for _,tokens in {Items.TokensIdMap or {},Items.DupedIdMap or {}} do
			for _,token in tokens do
				if token.Collected or token.End<=now then continue end
				local icon=token.Icon or ""
				local label=token.PriorityName or Catalog.Identify(icon) or T("Токен","Token")
				if tokens==Items.DupedIdMap then label="×2  "..label end
				add(token,9,label,token.Position,icon)
			end
		end
		for id,sprout in Items.Sprout or {} do
			add(id,9,(sprout.RarityName or "").." · "..T("Росток","Sprout"),sprout.Pos,"Sprout")
		end
		actors=list
		if not list[focus] then focus=nil end
	end
	local function createMarker(id,kind)
		local b=Instance.new("TextButton")
		b.Name="MapMarker"
		b.AnchorPoint=Vector2.new(0.5,0.5)
		b.Text=""
		b.TextColor3=U.Text
		b.Font=Enum.Font.BuilderSansBold
		b.TextSize=12
		b.BorderSizePixel=0
		U.AddCorner(b,12)
		local edge=U.AddBorder(b,U.Ice)
		local art,pot
		if kind==3 then
			pot=Art.Planter(b)
		else
			art=Instance.new("ImageLabel")
			art.BackgroundTransparency=1
			art.Position=UDim2.fromOffset(2,2)
			art.Size=UDim2.new(1,-4,1,-4)
			art.ScaleType=Enum.ScaleType.Fit
			art.Parent=b
		end
		b.Activated:Connect(function()
			follow,custom,objectName=false,nil,nil
			if focus==id then focus=nil zoom=1 else focus=id zoom=math.max(zoom,if kind==9 then 5 else 2.4) end
			redraw()
		end)
		b.Parent=canvas
		markers[id]={button=b,edge=edge,art=art,pot=pot}
		return markers[id]
	end
	local function render()
		local now=os.clock()
		if now>=nextScan then scan() nextScan=now+(if count==0 then .5 else 4) nextActors=0 end
		if now>=nextActors then updateActors() nextActors=now+0.18 end
		local w=K.Width(page.Frame)
		local h=math.clamp(math.floor(w*0.55),235,410)
		local small=w<483
		local second=if small then 78 else 42
		local top=second+35+(if expanded then 70 else 0)
		local controlWidth=math.max(1,math.floor((w-(if small then 24 else 250))/3))
		local third=math.max(1,math.floor((w-24)/3))
		local labels={T("Игроки","Players"),T("Мобы и боссы","Monsters"),T("Плантеры","Planters"),
			"",T("Окружение","Scenery"),T("Здания и NPC","Buildings & NPCs"),T("Цветы","Flowers"),
			T("Пчёлы и шары","Bees & balloons"),T("Токены и лут","Tokens & loot")}
		labels[0]=T("Метки полей","Field pins")
		for n,i in order do
			local b=controls[i]
			b.Visible=n<=3 or expanded
			b.Text=labels[i]
			b.TextColor3=if layers[i] then U.Ice else U.Muted
			b.BackgroundColor3=if layers[i] then U.ObjectLightColor else U.ObjectColor
			b.TextTransparency=if layers[i] then 0 else .42
			local span=if n<=3 then controlWidth else third
			b.Size=UDim2.fromOffset(span,28)
			b.Position=UDim2.fromOffset(6+(n-1)%3*(span+6),if n<=3 then 7 else second+35*math.floor((n-1)/3))
		end
		for i,b in {options,quality,mode} do
			b.Position=UDim2.fromOffset(6+(i-1)*(third+6),second)
			b.Size=UDim2.fromOffset(third,28)
		end
		options.Text=T("Слои","Layers")..(if expanded then "  ▴" else "  ▾")
		quality.Text=({T("Детали · Авто","Detail · Auto"),T("Детали · Все","Detail · All"),T("Детали · Мало","Detail · Low")})[detail]
		mode.Text=if pan then T("Сдвиг","Pan") else T("Поворот","Orbit")
		mode.TextColor3=if pan then U.Ice else U.Text
		me.Text=T("За мной","Follow")
		me.TextColor3=if follow then U.Ice else U.Text
		home.Text=T("Сброс","Reset")
		for i,b in {minus,plus,me,home} do
			b.Position=UDim2.fromOffset(w-225+({0,38,76,147})[i],if small then 42 else 7)
		end
		root.Size=UDim2.new(1,0,0,top+h+55)
		canvas.Position=UDim2.fromOffset(0,top)
		canvas.Size=UDim2.new(1,0,0,h)
		status.Position=UDim2.fromOffset(10,top+h+2)
		helper.Position=UDim2.fromOffset(10,top+h+27)
		helper.Text=if pan then T("Перетащи карту · нажми на объект для приближения","Drag to pan · tap an object to zoom")
			else T("Перетащи для поворота · нажми на объект или метку","Drag to orbit · tap an object or marker")
		local target=if follow then actors[Services.LocalPlayer] else actors[focus]
		pivot=if target then target.pos*SCALE else custom or center
		viewW,viewH=w,h
		local dir=Vector3.new(math.sin(yaw)*math.cos(pitch),math.sin(pitch),math.cos(yaw)*math.cos(pitch))
		distance=math.max(1,fit(dir,w,h)/zoom)
		camera.CFrame=CFrame.lookAt(pivot+dir*distance,pivot)
		camera.Focus=CFrame.new(pivot)
		local cfg=Config.State
		local low=cfg.perf_light or cfg.perf_slow or cfg.perf_mode=="Ultra Low"
		local shown,loading=scene.Update(camera,w,h,layers,detail,low,now)
		for _,z in zones do outline(z,w,h) end
		local caption=if target then target.label elseif custom then objectName or T("Свободный обзор","Free view")
			elseif count==0 then T("Загрузка полей…","Loading fields…") else T("Обзор полей","All fields").." · "..count
		status.Text=string.format("%.1f×   ·   ",zoom)..caption.."    ·    "..T("Деталей ","Parts ")..shown..(if loading then " …" else "")
		local colors={U.Ice,Color3.fromHex("FF889B"),Color3.fromHex("88EDB2"),Color3.fromHex("FFE693")}
		colors[9]=Color3.fromHex("FFCD76")
		local occupied={}
		for id,m in markers do
			if not actors[id] then m.button:Destroy() markers[id]=nil end
		end
		for id,a in actors do
			local x,y=Data.Project(camera.CFrame:PointToObjectSpace(a.pos*SCALE),w,h,camera.FieldOfView)
			local visible=x~=nil and layers[a.kind]~=false
			if visible and a.kind==9 and a~=target and detail~=2 then
				local cell=if low or detail==3 then 24 else 14
				local slot=math.floor(x/cell)*10000+math.floor(y/cell)
				visible=not occupied[slot]
				occupied[slot]=true
			end
			local m=markers[id]
			if not visible then
				if m then m.button.Visible=false end
				continue
			end
			m=m or createMarker(id,a.kind)
			local b=m.button
			b.Visible=true
			local field=a.kind==0
			local side=if field then (if zoom<1.6 then 16 else 24) elseif a.kind==9 then (if zoom<2 then 7 else 17) else 20
			b.Size=UDim2.fromOffset(side,side)
			b.Position=UDim2.fromOffset(x,math.clamp(y-(if field or a.kind==9 then 0 else 10),10,h-10))
			b.ZIndex=if a==target then 9 elseif a.kind==9 then 3 else 2+a.kind
			b.BackgroundColor3=U.BackgroundColor
			b.TextColor3=colors[a.kind] or U.Text
			m.edge.Color=colors[a.kind] or U.Line
			m.edge.Thickness=if a==target then 2 else 1
			if m.pot then
				m.pot(a.icon)
				continue
			end
			if (a.kind==2 or a.kind==9 and a.icon=="Sprout") and picture(m.art,if a.kind==2 then id.Name else "Sprout") then
				b.Text=""
				continue
			end
			m.art.Image=a.icon or ""
			b.Text=if a.icon and a.icon~="" and m.art.IsLoaded then "" elseif a.kind==9 then "•" elseif field then a.label:sub(1,1) else ({"•","!","","◆"})[a.kind]
		end
	end
	redraw=K.Bind(ui,page,render,0.22,"3D Map",scene.Suspend)
end
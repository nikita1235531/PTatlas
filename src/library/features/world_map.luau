-- A private 3D viewport. Only dimensions and live positions come from the world.
local K = require("@s/library/features/panel_kit")
local T = K.T
local U = require("@s/library/utils")
local Art = require("@s/library/features/field_icons")
local Icons = require("@s/library/icons")
local Data = require("@s/library/features/insight_data")
local State = require("@s/state")
local Services = require("@s/services")
local Items = require("@s/listeners/state").Items
local Config = require("@s/core/config")
local Field = require("@s/movement/field")

local function platform(parent,cf,size,color)
	local block=Instance.new("Part")
	block.Anchored=true
	block.CanCollide=false
	block.CanQuery=false
	block.CanTouch=false
	block.CastShadow=false
	block.Material=Enum.Material.SmoothPlastic
	block.Size=size
	block.CFrame=cf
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
	local geometry=Instance.new("Model")
	geometry.Parent=view
	local zones,markers,actors={},{},{}
	local center,radius=Vector3.zero,270
	local function scan()
		local folder=workspace:FindFirstChild("FlowerZones")
		if not folder then return end
		local seen={}
		local low,high=nil,nil
		for _,part in folder:GetChildren() do
			if not part:IsA("BasePart") or part.Name=="None" then continue end
			local name=part.Name
			local cf=part.CFrame
			local size=Vector3.new(part.Size.X,2,part.Size.Z)
			local pos=part.Position
			seen[name]=true
			local z=zones[name]
			if not z or z.part~=part or z.cf~=cf or z.size~=size then
				if z then z.model:Destroy() end
				local model=Instance.new("Model")
				model.Name=name
				model.Parent=geometry
				local group=Field.FieldColors[name]
				local color=if group=="Blue" then "438CD6" elseif group=="Red" then "D3607D" else "50B8A0"
				platform(model,cf*CFrame.new(0,-6,0),Vector3.new(size.X,10,size.Z),"283953")
				platform(model,cf,size,color)
				platform(model,cf*CFrame.new(0,1.1,0),Vector3.new(math.max(1,size.X-5),0.4,math.max(1,size.Z-5)),
					if group=="Blue" then "3972B5" elseif group=="Red" then "B14968" else "338B80")
				zones[name]={model=model,part=part,cf=cf,size=size,pos=pos}
			end
			local a,b=pos-size/2,pos+size/2
			low=if low then low:Min(a) else a
			high=if high then high:Max(b) else b
		end
		for name,z in zones do
			if not seen[name] then z.model:Destroy() zones[name]=nil end
		end
		if low and high then center=(low+high)/2 radius=math.max(80,(high-low).Magnitude/2) end
	end

	local yaw,pitch,zoom=0.55,0.84,1
	local focus,follow=nil,false
	local layers={true,true,true}
	local controls={}
	local status=K.Label(root,10,0,10,26,12,U.Ice)
	local helper=K.Label(root,10,0,10,20,11,U.Muted)
	local redraw
	local function magnify(step)
		zoom=math.clamp(zoom*step,0.7,14)
		redraw()
	end
	local function reset()
		yaw,pitch,zoom=0.55,0.84,1
		focus,follow=nil,false
		redraw()
	end
	for i=1,3 do
		controls[i]=K.Button(root,0,7,60,"",function()
			layers[i]=not layers[i]
			focus=nil
			redraw()
		end)
	end
	local minus=K.Button(root,0,0,32,"−",function() magnify(0.78) end)
	local plus=K.Button(root,0,0,32,"+",function() magnify(1.28) end)
	local me=K.Button(root,0,0,65,"",function()
		follow=not follow
		focus=nil
		zoom=if follow then math.max(zoom,3) else 1
		redraw()
	end)
	local home=K.Button(root,0,0,72,"",reset)
	local drag=Instance.new("UIDragDetector")
	drag.ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset
	drag.Parent=view
	view.Active=true
	local start,baseYaw,basePitch
	drag.DragStart:Connect(function(p) start=p baseYaw=yaw basePitch=pitch end)
	drag.DragContinue:Connect(function(p)
		if not start then return end
		yaw=baseYaw-(p.X-start.X)*0.009
		pitch=math.clamp(basePitch+(p.Y-start.Y)*0.008,0.26,1.50)
		redraw()
	end)
	drag.DragEnd:Connect(function() start=nil end)
	view.InputChanged:Connect(function(input)
		if input.UserInputType==Enum.UserInputType.MouseWheel then magnify(if input.Position.Z>0 then 1.15 else 1/1.15) end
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
			if not m or not m.Parent then return end
			local hp=m:FindFirstChildOfClass("Humanoid")
			if hp and hp.Health<=0 then return end
			add(m,2,m.Name..(if hp then " · "..math.ceil(hp.Health).." HP" else ""),m:GetPivot().Position)
		end
		for _,name in {"Mondo","CocoCrab","KingBeetle","TunnelBear","StumpSnail"} do boss(Items[name]) end
		if Items.Vicious then boss(Items.Vicious.Instance) end
		for _,name in {"WindyMob","Snowbear","StickBug","Commando"} do for m in Items[name] or {} do boss(m) end end
		for _,pot in State.VisiblePots or State.MapPots or {} do
			local id="pot:"..pot.name..":"..tostring(pot.pos)
			add(id,3,pot.name.."  ·  "..math.floor(pot.percent or 0).."%",pot.pos,Icons.Planters[pot.name])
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
			follow=false
			if focus==id then focus=nil zoom=1 else focus=id zoom=math.max(zoom,2.4) end
			redraw()
		end)
		b.Parent=canvas
		markers[id]={button=b,edge=edge,art=art,pot=pot}
		return markers[id]
	end
	local function render()
		local now=os.clock()
		if now>=nextScan then scan() nextScan=now+4 nextActors=0 end
		if now>=nextActors then updateActors() nextActors=now+0.18 end
		local w=K.Width(page.Frame)
		local h=math.clamp(math.floor(w*0.55),235,410)
		local small=w<483
		local top=if small then 78 else 42
		local controlWidth=math.floor((w-(if small then 24 else 238))/3)
		local labels={T("Игроки","Players"),T("Боссы","Bosses"),T("Плантеры","Planters")}
		for i,b in controls do
			b.Text=labels[i]
			b.TextColor3=if layers[i] then U.Ice else U.Muted
			b.BackgroundColor3=if layers[i] then U.ObjectLightColor else U.ObjectColor
			b.Size=UDim2.fromOffset(controlWidth,28)
			b.Position=UDim2.fromOffset(6+(i-1)*(controlWidth+6),7)
		end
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
		helper.Text=T("Перетаскивай карту для поворота · нажми метку для приближения","Drag to orbit · select a marker to zoom in")
		local target=if follow then actors[Services.LocalPlayer] else actors[focus]
		local pivot=if target then target.pos else center
		local dist=radius*2.7*math.max(1,h/w)/zoom
		local dir=Vector3.new(math.sin(yaw)*math.cos(pitch),math.sin(pitch),math.cos(yaw)*math.cos(pitch))
		camera.CFrame=CFrame.lookAt(pivot+dir*dist,pivot)
		status.Text=string.format("%.1f×   ·   ",zoom)..(if target then target.label else T("Обзор полей","All fields"))
		local colors={U.Ice,Color3.fromHex("FF889B"),Color3.fromHex("88EDB2"),Color3.fromHex("FFE693")}
		for id,m in markers do
			if not actors[id] then m.button:Destroy() markers[id]=nil end
		end
		for id,a in actors do
			local m=markers[id] or createMarker(id,a.kind)
			local b=m.button
			local x,y=Data.Project(camera.CFrame:PointToObjectSpace(a.pos),w,h,camera.FieldOfView)
			b.Visible=x~=nil and layers[a.kind]~=false
			if not b.Visible then continue end
			local field=a.kind==0
			local side=if field then (if zoom<1.6 then 16 else 24) else 20
			b.Size=UDim2.fromOffset(side,side)
			b.Position=UDim2.fromOffset(x,math.clamp(y-(if field then 0 else 10),10,h-10))
			b.ZIndex=if a==target then 9 else 2+a.kind
			b.BackgroundColor3=U.BackgroundColor
			b.TextColor3=colors[a.kind] or U.Text
			m.edge.Color=colors[a.kind] or U.Line
			m.edge.Thickness=if a==target then 2 else 1
			if m.pot then
				m.pot(a.icon)
				continue
			end
			m.art.Image=a.icon or ""
			b.Text=if a.icon and m.art.IsLoaded then "" elseif field then a.label:sub(1,1) else ({"•","!","","◆"})[a.kind]
		end
	end
	redraw=K.Bind(ui,page,render,0.22,"3D Map")
end
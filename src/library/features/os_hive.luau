local K=require("@s/library/features/panel_kit")
local U=require("@s/library/utils")
local Bee=require("@s/library/features/bee_portraits")
local Data=require("@s/library/features/insight_data")
local Cache=require("@s/remotes").Cache
local Scale=require("@s/library/features/scale")

return function(parent)
	local view=Instance.new("ViewportFrame")
	view.Size=UDim2.fromScale(1,1)
	view.BackgroundColor3=U.BackgroundColor
	view.Ambient=Color3.fromRGB(205,211,242)
	view.Parent=parent
	view.Active=true
	local camera=Instance.new("Camera",view)
	camera.FieldOfView=38
	view.CurrentCamera=camera
	local world=Instance.new("WorldModel",view)
	local info=K.Label(parent,10,5,10,24,13,U.Ice)
	info.Text=K.T("Поверни улей и выбери пчелу","Drag to orbit · select a bee")
	local slots={}
	local angle,tilt,span=0,0,10
	local function project()
		local w,h=K.Width(view),view.AbsoluteSize.Y/Scale.Of(view)
		if w<1 or h<1 then return end
		local radius=span*2.15*math.max(1,h/w)
		camera.CFrame=CFrame.Angles(tilt,angle,0)*CFrame.new(0,0,radius)
		for _,slot in slots do
			local p=camera.CFrame:PointToObjectSpace(slot.pos)
			local x,y=Data.Project(p,w,h,38)
			local photo=slot.photo
			photo.Visible=x~=nil
			if x then
				local size=math.max(8,h*1.98/-p.Z)
				photo.Size=UDim2.fromOffset(size,size)
				photo.Position=UDim2.fromOffset(x,y)
				photo.ZIndex=math.max(2,100-math.floor(-p.Z))
			end
		end
	end
	local drag=Instance.new("UIDragDetector",view)
	drag.ResponseStyle=Enum.UIDragDetectorResponseStyle.CustomOffset
	local start,a,b
	drag.DragStart:Connect(function(p) start,a,b=p,angle,tilt end)
	drag.DragContinue:Connect(function(p)
		if not start then return end
		angle=a-(p.X-start.X)*.012
		tilt=math.clamp(b+(p.Y-start.Y)*.009,-1.2,1.2)
		project()
	end)
	local function tile(id)
		local photo=Instance.new("ImageButton")
		photo.AnchorPoint=Vector2.one*.5
		photo.BackgroundTransparency=1
		photo.Parent=parent
		local slot={photo=photo,paint=Bee.Bind(photo),parts={}}
		for i=1,3 do
			local part=Instance.new("Part")
			part.Anchored=true
			part.Size=Vector3.new(1.05,1.8,.75)
			part.Parent=world
			slot.parts[i]=part
		end
		photo.Activated:Connect(function()
			local c=slot.cell
			info.ZIndex=110
			info.Text=c.name.."  ·  Lv "..tostring(c.level or "?")..(if c.gifted then "  ★ Gifted" else "").."  "..c.mutation
		end)
		slots[id]=slot
		return slot
	end
	return function()
		Bee.Scan()
		local cells=Data.Hive(Cache(),false,Bee.Gifted)
		local seen={}
		local width,height=5,1
		for _,c in cells do width=math.max(width,c.x) height=math.max(height,c.y) end
		span=math.max(width*2.1,height*1.85)
		for _,c in cells do
			local id=c.x..":"..c.y
			seen[id]=true
			local slot=slots[id] or tile(id)
			slot.cell=c
			slot.pos=Vector3.new((c.x-(width+1)/2)*2.1+(c.y%2-.5), (c.y-(height+1)/2)*1.85,0)
			slot.paint(c.key,id)
			for i,part in slot.parts do
				part.CFrame=CFrame.new(slot.pos)*CFrame.Angles(0,0,i*math.pi/3)
				part.Color=if c.gifted then Color3.fromHex("FFDC32") else Color3.fromHex("475784")
			end
		end
		for id,s in slots do
			if not seen[id] then
				for _,part in s.parts do part:Destroy() end
				s.photo:Destroy()
				slots[id]=nil
			end
		end
		project()
	end
end
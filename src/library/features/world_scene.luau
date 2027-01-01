-- Build a read-only miniature. Only visual properties cross into the WorldModel.
-- Never clone a model, its scripts, joints or interactions into the viewport.
local Services=require("@s/services")
local Plot=require("@s/features/ai/field_plot")
local groups={
	Monsters=2,Planters=3,
	Toys=6,NPCs=6,Shops=6,Gates=6,MonsterSpawners=6,Honeycombs=6,
	HivePlatforms=6,HiveDeco=6,Leaderboards=6,Buildings=6,
	Flowers=7,Bees=8,Balloons=8,Clouds=8,Particles=8,
	Collectibles=9,Tokens=9,HiddenStickers=9,Happenings=9,Sprouts=9,Puffshrooms=9,
}
local function classify(source)
	local node=source
	local parent=node.Parent
	local layer,name=5,nil
	while parent do
		if node==workspace.CurrentCamera or node.Name=="FlowerZones" or node:IsA("Camera") then return end
		if node:IsA("Model") and not name then name=node.Name end
		layer=groups[node.Name] or layer
		if parent==workspace then
			if node:IsA("Model") then
				local player=Services.Players:GetPlayerFromCharacter(node)
				if player then return if player==Services.LocalPlayer then 4 else 1,nil end
			end
			return layer,name or source.Name
		end
		node,parent=parent,parent.Parent
	end
end

local function shape(source)
	if source:IsA("Part") then return source.Shape end
	if source:IsA("WedgePart") then return Enum.PartType.Wedge end
	if source:IsA("CornerWedgePart") then return Enum.PartType.CornerWedge end
	return Enum.PartType.Block
end

return function(geometry,scale)
	local model=Instance.new("Model")
	model.Name="Scene"
	model.Parent=geometry
	local entries,active,reverse,free={},{},{},{}
	local connections={}
	local queue,cursor={},1
	local pending,index={},1
	local running,dirty=false,false
	local saved=nil
	local shown=0
	local light=false
	local function remove(source)
		local e=entries[source]
		if not e then return end
		entries[source]=nil
		dirty=true
		local part=active[e]
		if part then
			reverse[part],active[e]=nil,nil
			part:Destroy()
			shown-=1
		end
	end
	local function register(source)
		if entries[source] or not source:IsA("BasePart") or source:IsA("Terrain") then return end
		local group,label=classify(source)
		if not group then return end
		local entry={source=source,layer=group,label=label}
		entries[source]=entry
		dirty=true
	end
	local function scan()
		local stop=os.clock()+(if light then .001 else .002)
		local n=0
		while cursor<=#queue and n<1200 and os.clock()<stop do
			local node=queue[cursor]
			cursor+=1
			n+=1
			if not node.Parent or node==workspace.CurrentCamera or node:IsA("Camera") or node.Name=="FlowerZones" then continue end
			if node:IsA("BasePart") then register(node) end
			for _,child in node:GetChildren() do table.insert(queue,child) end
		end
		if cursor>#queue and #queue>0 then table.clear(queue) cursor=1 end
	end
	local function paint(e,part,refresh)
		local p=e.source
		local flower=e.layer==7
		local cf=if e.archived then CFrame.new(p.pos) else p.CFrame
		local size=if e.archived then Vector3.new(p.width,.65,p.depth) else p.Size
		local color=if e.archived then p.tint or p.color else p.Color
		local transparency=if e.archived then 0 else math.min(.85,p.Transparency)
		local form=if e.archived then Enum.PartType.Block else shape(p)
		local neon=not e.archived and p.Material==Enum.Material.Neon
		if refresh and cf==e.cf and size==e.size and color==e.color and transparency==e.transparency
			and form==e.form and neon==e.neon then return end
		e.cf,e.size,e.color,e.transparency,e.form,e.neon=cf,size,color,transparency,form,neon
		if flower then
			-- Flowers sit above the stylized field bases.
			cf+=Vector3.yAxis*1.65
			size=Vector3.new(size.X*.93,math.max(.6,size.Y),size.Z*.93)
		end
		part.CFrame=CFrame.new(cf.Position*scale)*cf.Rotation
		part.Size=(size*scale):Max(Vector3.one*.015)
		part.Color=color
		part.Shape=form
		part.Transparency=transparency
		part.Material=if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
	end
	local function install()
		local stop=os.clock()+(if light then .001 else .0025)
		local n=0
		while index<=#pending and n<(if light then 25 else 85) and os.clock()<stop do
			local e=pending[index]
			index+=1
			if entries[e.source]~=e or active[e] or not e.wanted then continue end
			local part=table.remove(free)
			if not part then
				part=Instance.new("Part")
				part.Name="MapObject"
				part.Anchored=true
				part.CanCollide=false
				part.CanTouch=false
				part.CanQuery=true
				part.CastShadow=false
			end
			paint(e,part)
			part.Parent=model
			active[e],reverse[part]=part,e
			shown+=1
			n+=1
		end
	end
	local function start()
		running=true
		queue=workspace:GetChildren()
		cursor=1
		table.insert(connections,workspace.DescendantAdded:Connect(register))
		table.insert(connections,workspace.DescendantRemoving:Connect(remove))
		table.insert(connections,Services.RunService.Heartbeat:Connect(function()
			if cursor<=#queue then scan() end
			if index<=#pending then install() end
		end))
		scan()
	end
	local function suspend()
		if not running then return end
		running=false
		for _,c in connections do c:Disconnect() end
		table.clear(connections)
		for _,part in active do part:Destroy() end
		for _,part in free do part:Destroy() end
		table.clear(entries)
		table.clear(active)
		table.clear(reverse)
		table.clear(free)
		table.clear(queue)
		table.clear(pending)
		shown,index,saved=0,1,nil
	end

	-- Bucket by projected size instead of sorting thousands of flowers per frame.
	local function selectParts(camera,w,h,layers,detail)
		local focal=h/(2*math.tan(math.rad(camera.FieldOfView)/2))
		local frame=camera.CFrame
		local bins={{},{},{},{},{}}
		for source,e in entries do
			e.wanted=false
			if layers[e.layer]==false then continue end
			if not e.archived and (not source.Parent or source.Transparency>=.995 or (e.layer~=8 and source.LocalTransparencyModifier>=.995)) then continue end
			local pos=if e.archived then source.pos else source.Position
			local size=if e.archived then math.max(source.width,source.depth) else source.Size.Magnitude
			local radius=size*scale*.5
			local p=frame:PointToObjectSpace(pos*scale)
			local depth=-p.Z
			if depth+radius<=0 then continue end
			local extent=math.max(0,depth+radius)/focal
			if math.abs(p.X)>extent*w/2+radius or math.abs(p.Y)>extent*h/2+radius then continue end
			local pixels=radius*2*focal/math.max(depth,.1)
			if detail~=2 and pixels<(if light then 3 else 1) then continue end
			local rank=if pixels>24 then 1 elseif e.layer==7 then 5 elseif e.layer~=5 then 2 elseif pixels>7 then 3 else 4
			table.insert(bins[rank],e)
		end
		local limit=if detail==2 then math.huge elseif light then 450 else 2400
		table.clear(pending)
		index=1
		for _,bin in bins do
			for _,e in bin do
				if limit<=0 then break end
				limit-=1
				e.wanted=true
				if not active[e] then table.insert(pending,e) end
			end
		end
		for e,part in active do
			if not e.wanted then
				active[e],reverse[part]=nil,nil
				shown-=1
				if #free<180 then part.Parent=nil table.insert(free,part) else part:Destroy() end
			elseif not e.archived then
				paint(e,part,true)
			end
		end
		install()
	end
	local lastFrame,lastW,lastH,lastTime,lastLayers,lastDetail=nil,0,0,-math.huge,"",0
	local function update(camera,w,h,layers,detail,low,now)
		light=detail==3 or (detail==1 and low)
		if not running then start() dirty=true lastTime=-math.huge end
		local archived=Plot.Archived()
		if archived and saved~=archived and not workspace:FindFirstChild("Flowers") then
			saved=archived
			for _,flower in archived do
				entries[flower]={source=flower,layer=7,label="Flower",archived=true}
			end
			dirty=true
		end
		local mask=""
		for i=1,9 do mask..=if layers[i] then "1" else "0" end
		-- Keep orbit and pan responsive without scanning the entire scene on every input event.
		local changed=dirty or lastFrame~=camera.CFrame
		local interval=if changed then (if light then .12 else .075) else .2
		if lastW~=w or lastH~=h or lastLayers~=mask or lastDetail~=detail or now-lastTime>=interval then
			selectParts(camera,w,h,layers,detail)
			lastFrame,lastW,lastH,lastTime,lastLayers,lastDetail=camera.CFrame,w,h,now,mask,detail
			dirty=false
		end
		return shown,dirty or cursor<=#queue or index<=#pending
	end
	local function pick(camera,w,h,x,y)
		local focal=h/(2*math.tan(math.rad(camera.FieldOfView)/2))
		local dir=camera.CFrame:VectorToWorldSpace(Vector3.new(x-w/2,h/2-y,-focal)).Unit
		local hit=geometry:Raycast(camera.CFrame.Position,dir*2000)
		local e=hit and reverse[hit.Instance]
		if e then return e,hit.Position end
	end
	return {Update=update,Suspend=suspend,Pick=pick}
end

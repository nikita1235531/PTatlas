local Manager=require("@s/core/manager")
local State=require("@s/state")
local cfg=require("@s/core/config").State
local Field=require("@s/movement/field")
local Movement=require("@s/movement")
local Remotes=require("@s/remotes")
local items=require("@s/listeners/state").Items
local mobs=items.Mob
local rewards=require("@s/features/rewards")
local player=require("@s/services").LocalPlayer
local kinds={ladybug="ladybug",rhino="beetle",beetle="beetle",spider="spider",mantis="mantis",scorpion="scorpion",werewolf="werewolf"}
local function kind(name)
	local lower=name:lower()
	if lower:find("king",1,true) or lower:find("cave",1,true) then return end
	for tag,key in kinds do if lower:find(tag,1,true) then return key end end
end
local retry,scan=setmetatable({},{__mode="k"}),0
local function point(obj)
	if not obj then return end
	if obj:IsA("BasePart") or obj:IsA("Model") then return obj:GetPivot().Position end
	if obj:IsA("Folder") then
		local part=obj:FindFirstChildWhichIsA("BasePart",true)
		return part and part.Position
	end
end
local function destination(spawn)
	local ref=spawn:FindFirstChild("Territory")
	local zone=ref and ref:IsA("ObjectValue") and ref.Value
	local pos=zone and point(zone)
	if pos and Field.FieldNames[Field.Find(pos)] then return pos end
	local fallback=point(spawn)
	if fallback and Field.FieldNames[Field.Find(fallback)] then return fallback end
end
local function live(key,origin)
	for model in mobs do
		local target=model:FindFirstChild("Target")
		local root=model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
		if root and kind(model.Name)==key and (root.Position-origin).Magnitude<80
			and (not target or target.Value==player or target.Value==State.Character) then return root end
	end
end
Manager.Add("monsters",function(ctx)
	local now=os.clock()
	if now<scan then return true end
	scan=now+4
	local wanted={}
	if cfg.quest_enabled and cfg.quest_mobs then
		local quests=require("@s/features/quests")
		quests.Refresh()
		for _,q in quests.State.Priority do
			if q.Type=="Mob" and q.MonsterType then
				local id=kind(q.MonsterType)
				if id then wanted[id]=true end
			end
		end
	end
	local folder=workspace:FindFirstChild("MonsterSpawners")
	local chosen,key,origin,dist
	for model in mobs do
		local k=kind(model.Name)
		if not k or not (cfg[k] or wanted[k]) or now<(retry[model] or 0) then continue end
		local p=model:GetPivot().Position
		local d=(p-State.Root.Position).Magnitude
		if d<80 and (not dist or d<dist) and live(k,p) then chosen,key,origin,dist=model,k,p,d end
	end
	local fighting=chosen~=nil
	for _,spawn in if not fighting and folder then folder:GetChildren() else {} do
		local typ=spawn:FindFirstChild("MonsterType")
		local k=kind(if typ then tostring(typ.Value) else spawn.Name)
		if not k or not (cfg[k] or wanted[k]) or now<(retry[spawn] or 0) then continue end
		local p=destination(spawn)
		if not p then continue end
		local d=(p-State.Root.Position).Magnitude
		if dist and dist<=d then continue end
		local ok,ready=pcall(Remotes.IsMobReady,spawn.Name)
		if ok and ready or live(k,p) then chosen,key,origin,dist=spawn,k,p,d end
	end
	if not chosen then return true end
	retry[chosen]=now+45
	if not fighting and not Movement.Move(origin,chosen.Name) then retry[chosen]=now+8 return true end
	local start=os.clock()
	local engaged=false
	local lastPos=origin
	while cfg.autofarm and (cfg[key] or cfg.quest_enabled and cfg.quest_mobs and wanted[key]) and not ctx.Cancelled and State.Humanoid.Health>0 and os.clock()-start<32 do
		local body=live(key,origin)
		if not body and (engaged or os.clock()-start>4) then break end
		if body then
			engaged=true
			lastPos=body.Position
			local diff=(State.Root.Position-body.Position)*Vector3.new(1,0,1)
			local away=if diff.Magnitude>0.1 then diff.Unit else Vector3.xAxis
			local heading=Vector3.new(-away.Z,0,away.X)+away*math.clamp((11-diff.Magnitude)/4,-2,2)
			if (State.Root.Position-origin).Magnitude>30 then heading=(origin-State.Root.Position)*Vector3.new(1,0,1) end
			State.Humanoid:Move(if heading.Magnitude>0.01 then heading.Unit else away,false)
		end
		task.wait(0.1)
	end
	State.Humanoid:Move(Vector3.zero,false)
	if engaged and cfg.autofarm and not ctx.Cancelled and State.Humanoid.Health>0 then
		local confirmed=(items.LastKill[chosen.Name] or 0)>=start
		for name,at in items.LastKill do
			if at>=start and kind(name)==key then confirmed=true break end
		end
		if confirmed or not live(key,origin) then
			rewards(ctx,lastPos,Field.Find(lastPos),false,os.clock(),6)
		end
	end
	return false
end)
Manager.EnabledTasks.monsters=true
return nil

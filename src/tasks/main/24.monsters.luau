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
local SPAWN_WAIT, FIGHT_LIMIT, LOST_GRACE = 20, 32, 1.25
-- A spawner can be streamed out and back in while its timer still says ready.
local missed={}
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
local function dead(model)
	local hum=model:FindFirstChild("Humanoid")
	return hum and hum.Health<=0
end
local function targetRoot(model)
	if dead(model) then return end
	local target=model:FindFirstChild("Target")
	if target and (not target.Value or target.Value~=player and target.Value~=State.Character) then return end
	return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
end
local function live(key,origin)
	local nearest,limit=nil,80
	for model in mobs do
		local root=kind(model.Name)==key and targetRoot(model)
		if root then
			local distance=(root.Position-origin).Magnitude
			if distance<limit then nearest,limit=model,distance end
		end
	end
	return nearest
end
Manager.Add("monsters",function(ctx)
	if ctx.Cancelled or ctx.Cancelled2 or not cfg.autofarm or not State.Root or not State.Humanoid or State.Humanoid.Health<=0 then return false end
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
		local root=targetRoot(model)
		if not root then continue end
		local p=root.Position
		local d=(p-State.Root.Position).Magnitude
		if d<80 and (not dist or d<dist) then chosen,key,origin,dist=model,k,p,d end
	end
	if cfg.aphid then
		for model,data in items.Aphid or {} do
			if data.Field~=State.FieldName or now<(retry[model] or 0) or dead(model) then continue end
			local p=data.Root.Position
			local d=(p-State.Root.Position).Magnitude
			if d<80 and (not dist or d<dist) then chosen,key,origin,dist=model,"aphid",p,d end
		end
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
		local seen=live(k,p)
		if seen or (ok and not ready) then missed[spawn.Name]=nil end
		local killed=items.LastKill[spawn.Name]
		if seen or (ok and ready and now>=(missed[spawn.Name] or 0) and (not killed or now-killed>=45)) then
			chosen,key,origin,dist=spawn,k,p,d
		end
	end
	if not chosen then return true end
	local root,hum=State.Root,State.Humanoid
	local function active()
		return cfg.autofarm and (cfg[key] or cfg.quest_enabled and cfg.quest_mobs and wanted[key])
			and not ctx.Cancelled and not ctx.Cancelled2 and State.Root==root and State.Humanoid==hum and hum.Health>0
	end
	if not active() then return false end
	if not fighting and not Movement.Move(origin,chosen.Name) then
		if active() then retry[chosen]=os.clock()+8 end
		return not ctx.Cancelled
	end
	if not active() then return false end
	local start=os.clock()
	local engaged,lastSeen=nil,nil
	local lastPos=origin
	local defeated=false
	local target=if fighting then chosen else nil
	local bucket=if key=="aphid" then items.Aphid else mobs
	local function confirmed()
		if target and dead(target) then return true end
		if not fighting and (items.LastKill[chosen.Name] or -1)>=start then return true end
		if target and not bucket[target] then
			local name=target.Name:gsub("%s*%(Lvl.*$", "")
			return (items.LastKill[name] or -1)>=start or key=="aphid" and (items.LastKill.Aphid or -1)>=start
		end
		return false
	end
	hum:Move(Vector3.zero,false)
	while active() do
		local t=os.clock()
		target=target or live(key,origin)
		if confirmed() then defeated=true break end
		local body=target and bucket[target] and (if key=="aphid" then bucket[target].Root else targetRoot(target))
		if not body then
			if engaged then
				hum:Move(Vector3.zero,false)
				if t-lastSeen>=LOST_GRACE then break end
			elseif t-start>=SPAWN_WAIT then
				-- Ignore stale timers, but a real target can override this immediately.
				missed[chosen.Name]=t+90
				break
			end
		else
			engaged=engaged or t
			if t-engaged>=FIGHT_LIMIT then break end
			lastSeen=t
			lastPos=body.Position
			local diff=(State.Root.Position-body.Position)*Vector3.new(1,0,1)
			if cfg.ai_predict and body.AssemblyLinearVelocity then
				local lead=body.AssemblyLinearVelocity*Vector3.new(1,0,1)*((cfg.ai_horizon or 350)/1000)
				if lead.Magnitude>6 then lead=lead.Unit*6 end
				if diff.Magnitude>7 then diff-=lead end
			end
			local away=if diff.Magnitude>0.1 then diff.Unit else Vector3.xAxis
			local heading=Vector3.new(-away.Z,0,away.X)+away*math.clamp(((if key=="aphid" then 22 else 11)-diff.Magnitude)/4,-2,2)
			-- Never steer through a pursuing mob to get back to the spawner.
			if diff.Magnitude>80 then break end
			if diff.Magnitude>24 then heading=-away end
			State.Humanoid:Move(if heading.Magnitude>0.01 then heading.Unit else away,false)
		end
		task.wait(0.1)
	end
	if State.Humanoid==hum then hum:Move(Vector3.zero,false) end
	if active() and (engaged or defeated) then
		retry[chosen]=os.clock()+(if defeated then 45 else 5)
		if defeated then
			rewards(ctx,lastPos,Field.Find(lastPos),false,lastSeen or start,cfg.mob_loot_time or 10,key)
		end
	end
	return false
end)
Manager.EnabledTasks.monsters=true
return nil

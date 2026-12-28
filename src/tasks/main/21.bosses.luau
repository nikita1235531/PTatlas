local Manager=require("@s/core/manager")
local Config=require("@s/core/config")
local cfg=Config.State
local State=require("@s/state")
local Field=require("@s/movement/field")
local Movement=require("@s/movement")
local Remotes=require("@s/remotes")
local Services=require("@s/services")
local items=require("@s/listeners/state").Items
local Battle=require("@s/features/battle")
local rewards=require("@s/features/rewards")
local text=require("@s/library/preferences").Text
local nextScan,nextCrab=0,0
local cooldown=setmetatable({},{__mode="k"})
local names={windy="Windy Bee",crab="Coconut Crab",mondo="Mondo Chick",vicious="Vicious Bee"}
local day,wins=0,0
local handled={}
local function killTime(key)
	local t=items.LastKill[names[key]] or 0
	if key=="crab" then return math.max(t,items.LastKill.CoconutCrab or 0) end
	if key=="vicious" then return math.max(t,items.LastKill["Gifted Vicious Bee"] or 0) end
	return t
end

local function status(key,message,count)
	local update=Config.GetUpdateEvent("boss_status")
	if update then update(text(names[key]).." · "..text(message)..(if count then " "..count else "")) end
end

local function body(model)
	if model and model.Parent then return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart end
end

local function zoneFor(model)
	local part=body(model)
	if not part then return end
	local field=Field.Find(part.Position)
	if field and Field.FieldNames[field] then return field end
end

local function choose(now)
	if cfg.crab and body(items.CocoCrab) and now>=(cooldown[items.CocoCrab] or 0) then
		return "crab",items.CocoCrab,"Coconut Field"
	end
	if cfg.windy and (not cfg.windy_degrade or wins<cfg.windy_max_kills) then
		for model in items.WindyMob do
			local level=tonumber(model.Name:match("%d+"))
			local field=zoneFor(model)
			if field and now>=(cooldown[model] or 0) and (not level or level>=cfg.windy_min and level<=cfg.windy_max) then
				return "windy",model,field
			end
		end
	end
	local v=items.Vicious
	if cfg.vicious and v and body(v.Instance) and now>=(cooldown[v.Instance] or 0)
		and (not cfg.vicious_gifted or v.Gifted) and v.Lvl>=cfg.vicious_min and v.Lvl<=cfg.vicious_max
		and (not cfg.vicious_daily or cfg.vicious_ignore and v.Gifted or not items.LastKill["Vicious Bee"]) then
		return "vicious",v.Instance,v.Field
	end
	if cfg.mondo and body(items.Mondo) and now>=(cooldown[items.Mondo] or 0) then
		return "mondo",items.Mondo,"Mountain Top Field"
	end
	if cfg.crab and not items.CocoCrab and now>=nextCrab and Field.FieldNames["Coconut Field"] then
		nextCrab=now+15
		if Remotes.IsMobReady("CoconutCrab") then return "crab",nil,"Coconut Field" end
	end
end

-- Keep each movement short so new hazard events can change the next step.
local function step(root,hum,goal)
	local delta=goal-root.Position
	local length=delta.Magnitude
	if length<0.25 then hum:Move(Vector3.zero,false) task.wait(0.08) return end
	if not cfg.boss_tween then
		hum:Move(delta.Unit,false)
		task.wait(0.1)
		return
	end
	hum:Move(Vector3.zero,false)
	local duration=math.min(0.14,length/cfg.boss_speed)
	local change=delta.Unit*duration*cfg.boss_speed
	local tween=Services.TweenService:Create(root,TweenInfo.new(duration,Enum.EasingStyle.Linear),{CFrame=root.CFrame+change})
	tween:Play()
	task.wait(duration)
	tween:Cancel()
end

local function hunt(ctx,key,model,field)
	local root,hum=State.Root,State.Humanoid
	local function running()
		return State.Active and cfg.autofarm and cfg[key] and not ctx.Cancelled and not ctx.Cancelled2
			and State.Root==root and hum.Health>0 and root.Parent~=nil
	end
	local zone=workspace.FlowerZones:FindFirstChild(field)
	if not zone or not Field.FieldNames[field] then return end
	local started=os.clock()
	local function arrive()
		Field.Set(field)
		if Field.Find(root.Position)==field then return true end
		local target=zone.Position
		if key=="crab" then target+=Vector3.new(0,0,-10) end
		return Movement.Move(target,field) and Field.Find(root.Position)==field
	end
	if not arrive() or not running() then
		if model then cooldown[model]=os.clock()+6 end
		return
	end
	if not model then
		local deadline=os.clock()+6
		while running() and not body(items.CocoCrab) and os.clock()<deadline do task.wait(0.15) end
		model=items.CocoCrab
		nextCrab=os.clock()+30
	end
	if not model or not running() then return end
	local enemy=body(model)
	local origin=if enemy then enemy.Position else root.Position
	local side=1
	local lastMove,previous=os.clock(),root.Position
	local health=hum.Health
	local missing,won=nil,false
	local bossHum=model:FindFirstChildOfClass("Humanoid")
	status(key,"Dodging attacks")
	while running() and os.clock()-started<(if key=="crab" then 7200 else 300) do
		local now=os.clock()
		local kill=killTime(key)
		if kill>started or bossHum and bossHum.Health<=0 then won=true break end
		enemy=body(model)
		if not enemy then
			if not missing then missing=now hum:Move(Vector3.zero,false) end
			if now-missing>2.5 then break end
			task.wait(0.1)
			continue
		end
		missing=nil
		origin=enemy.Position
		local current=zoneFor(model)
		if key=="windy" and current and current~=field then
			field=current
			zone=workspace.FlowerZones:FindFirstChild(field)
			if not zone or not arrive() then break end
			continue
		end
		if Battle.Distance(root.Position,previous)>1 then
			lastMove,previous=now,root.Position
		elseif now-lastMove>5 then
			-- Yield if the target is unreachable or the character cannot move.
			break
		end
		if hum.Health<health then side=-side end
		health=hum.Health
		local goal=Battle.Dodge(root.Position,origin,enemy.AssemblyLinearVelocity,zone,key=="crab",items,now,
			if cfg.boss_tween then cfg.boss_speed else hum.WalkSpeed,side)
		step(root,hum,goal)
	end
	hum:Move(Vector3.zero,false)
	cooldown[model]=os.clock()+(if won then 60 else 5)
	if not State.Active or not cfg.autofarm or State.Root~=root or hum.Health<=0 then return end
	if not won then status(key,"Boss lost") return end
	handled[key]=os.clock()+2
	if key=="windy" then wins+=1 end
	if key=="crab" then nextCrab=os.clock()+60 end
	status(key,"Collecting boss rewards")
	local count=rewards(ctx,origin,field,true,os.clock(),cfg.boss_loot_time)
	status(key,"Rewards collected",count)
end

Manager.Add("bosses",function(ctx)
	local now=os.clock()
	if now<nextScan or not (cfg.windy or cfg.crab or cfg.mondo or cfg.mondo_loot or cfg.vicious) then return true end
	nextScan=now+0.75
	local today=math.floor(os.time()/86400)
	if today~=day then day,wins=today,0 end
	if Remotes.InRoboRound() then return true end
	-- A kill event can arrive between two scheduler passes, after the model is gone.
	for key in names do
		local at=killTime(key)
		if (cfg[key] or key=="mondo" and cfg.mondo_loot) and at>(handled[key] or 0) and now-at<7 then
			handled[key]=now+2
			local origin=State.Root.Position
			local field=Field.Find(origin)
			if not field then continue end
			if key=="windy" then wins+=1 end
			status(key,"Collecting boss rewards")
			local count=rewards(ctx,origin,field,true,at,cfg.boss_loot_time)
			status(key,"Rewards collected",count)
			return false
		end
	end
	local key,model,field=choose(now)
	if not key then return true end
	local ok,reason=pcall(hunt,ctx,key,model,field)
	if State.Humanoid then State.Humanoid:Move(Vector3.zero,false) end
	if not ok then nextScan=os.clock()+5 error(reason) end
	return false
end)
Manager.EnabledTasks.bosses=true
return nil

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
local readTimer=require("@s/features/boss_timer")
local nextScan=0
local cooldown=setmetatable({},{__mode="k"})
local names={windy="Windy Bee",crab="Coconut Crab",mondo="Mondo Chick",vicious="Vicious Bee"}
local arenas = {king_beetle="King Beetle Cave",tunnel_bear="TunnelBear",commando="Commando Chick",snail="StumpSnail"}
local singles = {king_beetle="KingBeetle",tunnel_bear="TunnelBear",snail="StumpSnail"}
local groups = {snowbear="Snowbear",commando="Commando",stick_bug="StickBug"}
names.king_beetle,names.tunnel_bear,names.snail="King Beetle","Tunnel Bear","Stump Snail"
names.commando,names.snowbear,names.stick_bug="Commando Chick","Snowbear","Stick Bug"
local visits,results,used = {},{},{}
local dispatched,retried={},{}
local function report(key,count)
	local row=results[key] or {wins=0,loot=0}
	results[key]=row
	row.wins+=1
	row.loot+=count or 0
	local update=Config.GetUpdateEvent("boss_summary")
	if not update then return end
	local lines={}
	for id,r in results do table.insert(lines,text(names[id]).." · "..r.wins.." / "..r.loot) end
	table.sort(lines)
	update(table.concat(lines,"\n"))
end
local function active(key,accept)
	if singles[key] then
		local model=items[singles[key]]
		if not accept or accept(model) then return model end
		return
	end
	if key=="stick_bug" and cfg.work_totem then
        for model in items.StickBug do
            if model.Parent and model.Name:find("Defense Totem",1,true) and (not accept or accept(model)) then return model end
        end
    end
    for model in items[groups[key]] or {} do
        if key=="stick_bug" and model.Name:find("Defense Totem",1,true) then continue end
		if accept and not accept(model) then continue end
		local target=model:FindFirstChild("Target")
		if model.Parent and (not target or not target.Value or target.Value==Services.LocalPlayer or target.Value==State.Character) then return model end
	end
end
local function supply(key,now)
	local name=if key=="crab" and cfg.crab_oil and not Remotes.GetBuffInfo("Oil") then "Oil"
		elseif cfg.stingers and cfg.stingers_wl[names[key]] and not Remotes.GetBuffInfo("Stinger") then "Stinger" else nil
	if not name or (used[name] or 0)>now then return end
	local data=Remotes.Cache()
	if require("@s/features/economy").Protected(cfg,name,data.Eggs[name] or 0,cfg.combat_reserve) then return end
	used[name]=now+(if name=="Oil" then 600 else 30)
	Remotes.Event.PlayerActivesCommand({Name=name})
end
local day,wins=0,0
local handled={}
local function killTime(key)
	local t=items.LastKill[names[key]] or 0
	if arenas[key] then return math.max(t,items.LastKill[arenas[key]] or 0) end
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

local function zoneFor(model,near)
	local part=body(model)
	if not part then return end
	local field=if near then Battle.Nearest(part.Position,Field) else Field.Find(part.Position)
	if field and Field.FieldNames[field] then return field end
end

local function timedBoss(now,only)
	local folder=workspace:FindFirstChild("MonsterSpawners")
	for _,key in {"crab","tunnel_bear","commando","king_beetle","snail"} do
		if not cfg[key] then dispatched[key]=nil continue end
		if only and key~=only then continue end
		local waiting=now<(visits[key] or 0)
		if waiting and not dispatched[key] then continue end
		local existing=if key=="crab" then items.CocoCrab else active(key)
		if existing and existing.Parent then continue end
		local field=if key=="crab" then "Coconut Field" elseif key=="snail" then "Stump Field" else nil
		if field and not Field.FieldNames[field] then continue end
		local spawn=arenas[key] or "CoconutCrab"
		local node=folder and folder:FindFirstChild(spawn)
		if not node and not field then continue end
		local ready=readTimer(node)
		-- Observe a real countdown even during backoff, without polling remotes.
		if waiting then
			if ready==false then dispatched[key],retried[key]=nil,nil end
			continue
		end
		if ready==nil then
			local ok,value=pcall(Remotes.IsMobReady,spawn)
			if not ok or value==nil then continue end
			ready=value
		end
		if not ready then
			if node or field then dispatched[key],retried[key]=nil,nil end
			continue
		end
		if dispatched[key] then continue end
		local ref=node and node:FindFirstChild("Territory")
		local area=ref and ref:IsA("ObjectValue") and ref.Value or node
		local anchor
		if area and (area:IsA("Model") or area:IsA("BasePart")) then
			anchor=area:GetPivot().Position
		elseif area and area:IsA("Folder") then
			local part=area:FindFirstChildWhichIsA("BasePart",true)
			anchor=part and part.Position
		end
		if field and anchor and Field.Find(anchor)~=field then anchor=nil end
		if anchor or field then return key,nil,field,anchor end
	end
end

local viciousDay
local function killDay(at,now)
	return math.floor((os.time()-math.max(0,now-at))/86400)
end

local function dailyAllowed(v,now)
	if not cfg.vicious_daily or (cfg.vicious_ignore and v.Gifted) then return true end
	local today=math.floor(os.time()/86400)
	local last=killTime("vicious")
	return viciousDay~=today and (last<=0 or killDay(last,now)~=today)
end

local function choose(now,liveOnly,only)
	local function available(model)
		if (only and model~=only) or not body(model) or now<(cooldown[model] or 0) then return false end
		local hp=model:FindFirstChildOfClass("Humanoid")
		return not hp or hp.Health>0
	end
    local v
    local function consider(candidate)
        if not candidate or not available(candidate.Instance) then return end
        if cfg.vicious_gifted and not candidate.Gifted or candidate.Lvl<cfg.vicious_min or candidate.Lvl>cfg.vicious_max or not dailyAllowed(candidate,now) then return end
        if not v or cfg.gifted_first and candidate.Gifted and not v.Gifted then v=candidate end
    end
    if cfg.vicious then
        consider(items.Vicious)
        for _,candidate in items.ViciousTargets or {} do consider(candidate) end
    end
    if v and cfg.gifted_first and v.Gifted then return "vicious",v.Instance,v.Field end
	for _,key in {"snowbear","stick_bug","commando","king_beetle","tunnel_bear"} do
		if not cfg[key] then continue end
		local model=active(key,available)
		if model then
			return key,model,if arenas[key] and key~="snail" then nil else zoneFor(model)
		end
	end
	if cfg.crab and available(items.CocoCrab) then
		return "crab",items.CocoCrab,"Coconut Field"
	end
	if cfg.windy and (not cfg.windy_degrade or wins<cfg.windy_max_kills) then
		for model in items.WindyMob do
			local level=tonumber(model.Name:match("%d+"))
			local field=zoneFor(model,true)
			if field and available(model) and (not level or level>=cfg.windy_min and level<=cfg.windy_max) then
				return "windy",model,field
			end
		end
	end
	if v then return "vicious",v.Instance,v.Field end
	if cfg.mondo and available(items.Mondo) and os.time()%3600<(cfg.mondo_time or 15)*60 then
		return "mondo",items.Mondo,"Mountain Top Field"
	end
	if cfg.snail and available(items.StumpSnail) then
		return "snail",items.StumpSnail,zoneFor(items.StumpSnail)
	end
	if not liveOnly then return timedBoss(now) end
end

-- Keep each movement short so new hazard events can change the next step.
local function step(root,hum,goal,tween)
	local delta=goal-root.Position
	local length=delta.Magnitude
	if length<0.25 then hum:Move(Vector3.zero,false) task.wait(0.08) return end
	if not tween then
		hum:Move(delta.Unit,false)
		task.wait(math.min(0.09,length/math.max(1,hum.WalkSpeed)))
		hum:Move(Vector3.zero,false)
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

local function collectAndReturn(ctx,key,origin,field,since,hpOnly)
	local root,hum=State.Root,State.Humanoid
	local count,loot=0,nil
	if key=="vicious" then viciousDay=killDay(since,os.clock()) end
 if (key=="vicious" and not cfg.vicious_loot) or (key=="mondo" and cfg.mondo_loot==false) then
		-- Skip field tokens and deduplicate a delayed Kill event after HP reached zero.
		handled[key]=os.clock()+7
		status(key,"Boss defeated")
	else
		status(key,"Collecting boss rewards")
		count,loot=rewards(ctx,origin,field,key~="vicious",since,cfg.boss_loot_time,key)
		handled[key]=if hpOnly and killTime(key)<=since then math.max(os.clock(),since+7) else os.clock()
		status(key,"Rewards collected",count)
	end
	report(key,count)
	retried[key]=nil
	local send=Config.GetUpdateEvent("last_boss_drops")
	if send then
		local rows={}
		for kind,n in loot or {} do table.insert(rows,text(kind).." ×"..n) end
		table.sort(rows)
		send(text(names[key]).." · "..count.."\n"..table.concat(rows,", "))
	end
	if key=="mondo" and cfg.mondo_farm and field=="Mountain Top Field" and Field.Find(root.Position)==field
		and (cfg.mondo_farm_seconds or 0)>0 then
		local farm=require("@s/tasks").Farm
		local untilTime=os.clock()+cfg.mondo_farm_seconds
		Field.Set(field,true,true)
		while State.Active and cfg.autofarm and cfg.mondo and cfg.mondo_farm and not ctx.Cancelled and not ctx.Cancelled2
			and State.Root==root and hum.Health>0 and os.clock()<untilTime and not Remotes.InRoboRound()
			and Field.Find(root.Position)==field do
			if cfg.boss_rush and choose(os.clock()) then return false end
			farm({IgnoreConvert=true,IgnoreMask=true,IgnoreMats=true,IgnoreSprinklers=true})
			task.wait(0.05)
		end
	end
	local name=cfg.field
	if key=="windy" or not name or not Field.FieldNames[name] then return false end
	local zone=workspace.FlowerZones:FindFirstChild(name)
	local function valid()
		return State.Active and cfg.autofarm and cfg.field==name and not ctx.Cancelled and not ctx.Cancelled2
			and State.Root==root and root.Parent~=nil and hum.Health>0
	end
	if not zone or not valid() or Remotes.InRoboRound() then return false end
	-- Let the urgent queue take the next boss directly after loot.
	if cfg.boss_rush and choose(os.clock()) then return false end
	if Field.Find(root.Position)~=name or math.abs(root.Position.Y-zone.Position.Y)>6 then
		status(key,"Returning to farm")
		local point=zone.Position
		if name=="Coconut Field" then point+=Vector3.new(0,0,-10) end
		if not require("@s/movement/pathfinding/route_tween").ToField(point,valid) then return false end
	end
	if not valid() or Field.Find(root.Position)~=name then return false end
	Field.Set(name,true,true)
	ctx.IgnoreFlower=nil
	return "farm"
end

-- Keep correcting gravity even when the crab is stationary. No persistent constraints.
local function hoverStep(root,hum,goal,running,frameTime)
	local dt=frameTime or Services.RunService.PreSimulation:Wait()
	if not running() or root.Anchored then return end
	hum:Move(Vector3.zero,false)
	local delta=goal-root.Position
	local travel=cfg.boss_speed*math.min(dt,0.1)
	root.AssemblyLinearVelocity=Vector3.zero
	root.AssemblyAngularVelocity=Vector3.zero
	root.CFrame=root.CFrame+(if delta.Magnitude>travel then delta.Unit*travel else delta)
end

-- BSSX territory lookup. Keep the actual orientation of the cave/tunnel.
local function territory(key)
 local folder=workspace:FindFirstChild("MonsterSpawners")
 local node=folder and folder:FindFirstChild(arenas[key])
 local ref=node and node:FindFirstChild("Territory")
 local area=ref and ref:IsA("ObjectValue") and ref.Value
 if area and not area:IsA("BasePart") then area=area:FindFirstChildWhichIsA("BasePart",true) end
 if area and area.Size.X>10 and area.Size.Z>10 then return area end
end

local function wallCheck()
 if not RaycastParams or cfg.boss_walls==false then return nil end
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.RespectCanCollide=true
 local ignore={State.Character,workspace.Monsters,workspace.FlowerZones}
 for _,name in {"Bees","Particles"} do
  local folder=workspace:FindFirstChild(name)
  if folder then table.insert(ignore,folder) end
 end
 params.FilterDescendantsInstances=ignore
 return function(pos,offset)
  return not workspace:Raycast(pos,offset,params)
 end
end

local function nearby(model,origin)
 if cfg.boss_multi==false then return nil end
 local list={}
 local function add(other,radius)
  if not other or other==model then return end
  local part=body(other)
  if part and (origin-part.Position).Magnitude<70 then table.insert(list,{pos=part.Position,radius=radius}) end
 end
 add(items.Mondo,40)
 add(items.CocoCrab,26)
 add(items.StumpSnail,25)
 if items.ViciousTargets then
  for instance in items.ViciousTargets do add(instance,16) end
 else
  add(items.Vicious and items.Vicious.Instance,16)
 end
 for _,group in {"Snowbear","StickBug","WindyMob","Commando"} do
  for other in items[group] or {} do
   add(other,if group=="Snowbear" then 20 else 12)
  end
 end
 return list
end

local function hunt(ctx,key,model,field,anchor,rush)
	local root,hum=State.Root,State.Humanoid
	local function running()
		if model and model.Parent and (singles[key] or key=="crab") then
			if items[singles[key] or "CocoCrab"]~=model then return false end
			local target=model:FindFirstChild("Target")
			if target and target:IsA("ObjectValue") and target.Value
				and target.Value~=State.Character and target.Value~=Services.LocalPlayer then return false end
		end
		return State.Active and cfg.autofarm and cfg[key] and not ctx.Cancelled and not ctx.Cancelled2
			and State.Root==root and hum.Health>0 and root.Parent~=nil
	end
	local zone=field and workspace.FlowerZones:FindFirstChild(field)
	if not zone and not field then
		anchor=anchor or (body(model) and body(model).Position)
		if not anchor then return end
		zone=(arenas[key] and territory(key)) or {Position=anchor,Size=Vector3.new(46,8,46)}
	elseif not zone or not Field.FieldNames[field] then return end
    if not field and key=="tunnel_bear" and not zone.CFrame then
        zone.Size=Vector3.new(120,8,26)
    end
	local mode=cfg["tactic_"..key]
	local tween=mode=="Tween" or (mode~="Walk" and cfg.boss_tween)
	local farmMondo=key=="mondo" and cfg.mondo_farm
	if farmMondo then tween=false end
	local hover=key=="crab" and tween
	local lastDisplay=0
	local started=os.clock()
	local side=1
	local open=wallCheck()
	local function approach(part,entering)
		return Battle.Dodge(root.Position,part.Position,part.AssemblyLinearVelocity,zone,key,items,os.clock(),
			if tween then cfg.boss_speed else hum.WalkSpeed,side,cfg["radius_"..key],entering,if entering then nil else open,nearby(model,root.Position))
	end
	local function arrive()
		local part=body(model)
		if field then
			Field.Set(field)
			if not ((rush or hover) and not part) and Field.Find(root.Position)==field and (not rush or not part or
				Battle.Distance(root.Position,part.Position)<=(cfg["radius_"..key] or Battle.Orbits[key].default)+5) then return true end
		elseif (root.Position-anchor).Magnitude<(if rush and not part then 3 else 28) then
			return true
		end
		local target=anchor or zone.Position
		if part then
			local entry=approach(part,true)
			if not entry then return false end
			target=Vector3.new(entry.X,target.Y,entry.Z)
		elseif key=="crab" then
			if not anchor then target+=Vector3.new(0,0,-10) end
			if hover then
				target+=Vector3.new(0,8,0)
				if not rush then return require("@s/movement/pathfinding/route_tween").ToField(target,running) end
			end
		end
		if rush then
			status(key,"Flying to boss")
			local hp=model and model:FindFirstChildOfClass("Humanoid")
            local route=require("@s/movement/pathfinding/route_tween")
            -- Mondo changes direction repeatedly. Steer the existing flight instead
            -- of handing the avatar back to the farm queue after four turns.
            if key=="mondo" and part then
                local deadline=os.clock()+math.max(18,(root.Position-target).Magnitude/math.max(8,cfg.route_tween_speed or 24)+15)
                local function validMondo()
                    return running() and items.Mondo==model and body(model)~=nil
                        and (not hp or hp.Health>0) and os.clock()<deadline and not Remotes.InRoboRound()
                end
                local function steer(goal)
                    local live=body(model)
                    if not live or Battle.SafeEntry(root.Position,goal,live.Position,key) then return nil end
                    local updated=approach(live,true)
                    if updated then return Vector3.new(updated.X,zone.Position.Y,updated.Z) end
                    return nil
                end
                return route.ToBoss(target,validMondo,steer) and Field.Find(root.Position)==field
            end
            -- Interrupt a stale intercept before the player lands on a moving boss.
            for attempt=1,4 do
                local stale=false
                local arrived=route.ToBoss(target,function()
                    if not running() or hp and hp.Health<=0 then return false end
                    local live=body(model)
                    if model and not live then return false end
                    if live and part and field then
                        stale=not Battle.SafeEntry(root.Position,target,live.Position,key)
                    end
                    return not stale
                end)
                if arrived then return not field or Field.Find(root.Position)==field end
                if not stale or not running() or not body(model) then return false end
                if Field.Find(root.Position)==field and math.abs(root.Position.Y-zone.Position.Y)<8 then return true end
                local updated=approach(body(model),true)
                if not updated then return false end
                target=Vector3.new(updated.X,zone.Position.Y,updated.Z)
            end
            return false
		end
		return Movement.Move(target,field or names[key]) and (not field or Field.Find(root.Position)==field)
	end
	-- Never apply combat clearance to an untriggered Vicious Bee. The normal
	-- field arrival tolerance can leave us nine studs short of the trigger.
	local function activateThorn(thorn)
		Field.Set(field)
		status(key,"Activating Vicious Bee")
		local function waiting()
			return running() and body(model) and thorn.Parent and thorn.Name=="WaitingThorn"
				and Field.Find(thorn.Position)==field
		end
		local pos=thorn.Position
		local target=Vector3.new(pos.X,zone.Position.Y,pos.Z)
		if Field.Find(root.Position)~=field or Battle.Distance(root.Position,target)>8 then
			if rush then
				require("@s/movement/pathfinding/route_tween").ToBoss(target,waiting)
			elseif cfg.route_tween then
				require("@s/movement/pathfinding/route_tween").ToField(target,waiting)
			else
				Movement.Move(target,field)
			end
		end
		if not waiting() then return running() end
		if Field.Find(root.Position)~=field or Battle.Distance(root.Position,thorn.Position)>12 then return false end
		local deadline=os.clock()+4
		while waiting() and os.clock()<deadline do
			local diff=(thorn.Position-root.Position)*Vector3.new(1,0,1)
			local gap=diff.Magnitude
			if gap>12 then break end
			if gap<=0.55 then
				hum:Move(Vector3.zero,false)
			else
				hum:Move(diff/math.max(gap,hum.WalkSpeed*0.12),false)
			end
			task.wait(0.04)
		end
		hum:Move(Vector3.zero,false)
		return running() and not waiting()
	end
	local function enter()
		if key~="vicious" or not field or not body(model) then return arrive() end
		local findThorn=require("@s/features/vicious_thorn")
		local thorn=findThorn(field,body(model).Position)
		if not thorn then
			if not arrive() or not running() then return false end
			-- The thorn may only stream in after reaching the field.
			local part=body(model)
			thorn=part and findThorn(field,part.Position)
			if not thorn then return true end
		end
		if not activateThorn(thorn) then return false end
		return Field.Find(root.Position)==field or arrive()
	end
	if not enter() or not running() then
		if model then cooldown[model]=os.clock()+6 end
		return
	end
	if not model then
		-- Consume Ready only after arrival. A failed flight has not visited the arena.
		dispatched[key]=true
		local deadline=os.clock()+6
		repeat
			model=if key=="crab" then items.CocoCrab else active(key,body)
			if body(model) then break end
			local remaining=deadline-os.clock()
			if hover and remaining>2 then
				local height=if remaining>4 then 8 else 5
				local entry=anchor or zone.Position+Vector3.new(0,0,-10)
				hoverStep(root,hum,entry+Vector3.new(0,height,0),running)
			else
				-- Let gravity finish the approach if this server requires ground contact.
				task.wait(0.15)
			end
		until not running() or os.clock()>=deadline
		if not body(model) then
			visits[key]=os.clock()+15
			if cfg.retry_spawn and not retried[key] and running() and killTime(key)<=started then
				retried[key]=true
				dispatched[key]=nil
			end
		end
	end
	if not model or not running() then return end
	local enemy=body(model)
	local origin=if enemy then enemy.Position else root.Position
	local lastMove,previous=os.clock(),root.Position
	local lastY,holdUntil,nextDodge,escape=origin.Y,0,0,nil
	local health=hum.Health
	local nextReverse=0
	local missing,won=nil,false
	local skip=setmetatable({},{__mode="k"})
	local nextPickup,focus,focusedAt=0,nil,0
	local bossHum=model:FindFirstChildOfClass("Humanoid")
	status(key,if hover then "Hovering beside crab" else "Dodging attacks")
	local initialTimer
	if arenas[key] then
		local folder=workspace:FindFirstChild("MonsterSpawners")
		local node=folder and folder:FindFirstChild(arenas[key])
		if node then initialTimer=readTimer(node) end
	end
	while running() and os.clock()-started<(if key=="crab" or key=="snail" then 7200 else 300) do
		-- Read the latest replicated crab position after the frame boundary.
		local dt=if hover then Services.RunService.PreSimulation:Wait() else nil
		if not running() then break end
		local now=os.clock()
		local kill=killTime(key)
		local totem=key=="stick_bug" and model.Name:find("Defense Totem",1,true)
        if totem and (not body(model) or bossHum and bossHum.Health<=0) then
            cooldown[model]=now+10
            return
        end
        if kill>started or bossHum and bossHum.Health<=0 then won=true break end
        if key=="stick_bug" and cfg.work_totem and not totem then
            local priority=active(key,function(m)
                local hp=m:FindFirstChildOfClass("Humanoid")
                return body(m) and (not hp or hp.Health>0) and now>=(cooldown[m] or 0)
            end)
            if priority and priority.Name:find("Defense Totem",1,true) then return end
        end
		enemy=body(model)
		if hover and not enemy and items.CocoCrab~=model and body(items.CocoCrab) then
			model=items.CocoCrab
			enemy=body(model)
			bossHum=model:FindFirstChildOfClass("Humanoid")
			lastY,holdUntil,nextDodge,lastMove=enemy.Position.Y,0,0,now
		end
		if not enemy then
			if key=="windy" then
				for nextModel in items.WindyMob do
					local lvl=tonumber(nextModel.Name:match("%d+"))
                    local nextHP=nextModel:FindFirstChildOfClass("Humanoid")
					if nextModel~=model and (not nextHP or nextHP.Health>0) and body(nextModel) and zoneFor(nextModel,true) and lvl and lvl>=cfg.windy_min and lvl<=cfg.windy_max and now>=(cooldown[nextModel] or 0) then
						cooldown[model]=now+10
						model=nextModel
						bossHum=model:FindFirstChildOfClass("Humanoid")
						lastMove,missing=now,nil
						break
					end
				end
				if body(model) then continue end
			end
			if not missing then missing=now hum:Move(Vector3.zero,false) end
			if arenas[key] and now-missing>=1 and now-started>1 then
                local spawners=workspace:FindFirstChild("MonsterSpawners")
                local node=spawners and spawners:FindFirstChild(arenas[key])
                if initialTimer==true and node and readTimer(node)==false then won=true break end
            end
            if now-missing>(if key=="windy" then cfg.windy_reacquire or 6 else 2.5) then break end
			if hover then
				local p=root.Position
				hoverStep(root,hum,Vector3.new(p.X,zone.Position.Y+math.clamp(cfg.crab_hover_height or 14,8,18),p.Z),running,dt)
			else
				task.wait(0.1)
			end
			continue
		end
		missing=nil
        if key=="tunnel_bear" and not field and not zone.CFrame then zone.Position=enemy.Position end
		origin=enemy.Position
		local current=zoneFor(model,key=="windy" or key=="stick_bug")
		if (key=="windy" or key=="stick_bug") and current and current~=field then
			field=current
			zone=workspace.FlowerZones:FindFirstChild(field)
			if not zone or not arrive() then break end
			continue
		end
		local above
		if hover then
			-- Keep horizontal clearance before takeoff. Following the jump vertically
			-- can leave the arena, especially when the server replicates a late jump.
			if enemy.AssemblyLinearVelocity.Y>4 or origin.Y-lastY>0.5 then
				if now>=holdUntil then nextDodge=0 end
				holdUntil=now+0.65
			end
			lastY=origin.Y
			if now>=nextDodge then
				local radius=math.clamp(cfg.radius_crab or Battle.Orbits.crab.default,28,36)
				if now<holdUntil then radius=math.min(40,radius+6) end
				escape=Battle.Dodge(root.Position,origin,enemy.AssemblyLinearVelocity,zone,key,items,
					now,cfg.boss_speed,side,radius,true,open,nearby(model,root.Position)) or approach(enemy,false)
				nextDodge=now+0.08
			end
			local point=escape or root.Position
			local height=math.clamp(cfg.crab_hover_height or 14,8,18)
			above=Vector3.new(point.X,zone.Position.Y+height,point.Z)
		end
		local moved=if hover then (root.Position-previous).Magnitude else Battle.Distance(root.Position,previous)
		if moved>1 or (key=="tunnel_bear" and Battle.Distance(root.Position,origin)>=Battle.Orbits[key].min) or (above and (above-root.Position).Magnitude<3) then
			lastMove,previous=now,root.Position
		elseif now-lastMove>5 then
			-- Yield if the target is unreachable or the character cannot move.
			break
		end
		if now>=nextReverse and (hum.Health<health or now-lastMove>1) then
            side=-side
            nextReverse=now+0.8
            nextDodge=0
        end
		health=hum.Health
		if now-lastDisplay>=1 then
			lastDisplay=now
			if bossHum then status(key,"HP",math.ceil(bossHum.Health)) end
			if cfg.stingers or key=="crab" and cfg.crab_oil then supply(key,now) end
		end
		local pickup
		if (cfg.boss_impale or farmMondo) and now>=holdUntil and now>=nextPickup then
			local token
			pickup,token=Battle.Pickup(root.Position,origin,enemy.AssemblyLinearVelocity,zone,key,items,now,
				if tween then cfg.boss_speed else hum.WalkSpeed,open,nearby(model,root.Position),field,cfg.boss_impale,farmMondo,hover,skip)
			if token~=focus then focus,focusedAt=token,now end
			if token and now-focusedAt>2.5 then
				skip[token]=now+3
				pickup,focus=nil,nil
			end
			if not pickup then nextPickup=now+0.15 end
		end
		if above then
			hoverStep(root,hum,pickup or above,running,dt)
		else
			step(root,hum,pickup or approach(enemy,false) or root.Position,tween)
		end
	end
	hum:Move(Vector3.zero,false)
	-- Target may clear before the replicated death or Kill event. Hold
	-- position briefly in the tunnel so a field trip cannot steal the loot.
	if not won and (singles[key] or key=="crab") then
		local deadline=os.clock()+(if key=="tunnel_bear" and items.TunnelBear~=model then 1.5 else 0)
		repeat
			if not State.Active or not cfg.autofarm or not cfg[key] or ctx.Cancelled or ctx.Cancelled2
				or State.Root~=root or hum.Health<=0 then break end
			if killTime(key)>started or (bossHum and bossHum.Health<=0) then won=true break end
			if os.clock()>=deadline then break end
			task.wait(0.06)
		until false
	end
	cooldown[model]=os.clock()+(if won then 60 else 5)
	if not State.Active or not cfg.autofarm or State.Root~=root or hum.Health<=0 then return end
	if not won then status(key,"Boss lost") return end
	if State.DiscordEvent then State.DiscordEvent("boss",names[key] or key) end
	handled[key]=os.clock()+2
	if key=="windy" then wins+=1 end
	visits[key]=os.clock()+60
	-- Releasing the hover lets the player drop while the first rewards appear.
	return collectAndReturn(ctx,key,origin,field,os.clock(),killTime(key)<=started)
end

local fighting
local revision,nextCheck,pending=nil,0,false
local function engage(ctx,key,model,field,anchor,rush)
	fighting=key
	pending=false
	local ok,reason=pcall(hunt,ctx,key,model,field,anchor,rush)
	fighting=nil
	nextCheck=0
	if not model and not dispatched[key] then visits[key]=math.max(visits[key] or 0,os.clock()+6) end
	if not model and (not ok or ctx.Cancelled or ctx.Cancelled2 or not cfg.autofarm or not cfg[key]) then
		dispatched[key]=nil
	end
	if State.Humanoid then State.Humanoid:Move(Vector3.zero,false) end
	if not ok then
		nextScan=os.clock()+5
		if model then cooldown[model]=nextScan end
		error(reason)
	end
	return reason=="farm" and "farm" or false
end

-- A spawn wakes the scheduler. Only the farm thread is allowed to move the avatar.
local function ready(now,only)
	if not cfg.boss_rush or not cfg.autofarm or not State.Active or not State.Root
		or not State.Root.Parent or State.Humanoid.Health<=0 then return end
	local today=math.floor(os.time()/86400)
	if today~=day then day,wins=today,0 end
	local timerKey=if type(only)=="string" then only else nil
	local key,model,field=choose(now,true,if timerKey then nil else only)
	if not key and not fighting and (not only or timerKey) then
		local id,_,zone,point=timedBoss(now,timerKey)
		if id and not Remotes.InRoboRound() then return id,nil,zone,point end
		return
	end
	if not key or (field and not Field.FieldNames[field]) or Remotes.InRoboRound() then return end
	return key,model,field
end
local function checkSpawn()
	if not cfg.boss_rush or not cfg.autofarm then pending=false return end
	local now=os.clock()
	-- Retry partially replicated models and newly enabled targets without busy polling.
	if revision==items.BossRevision and now<nextCheck then return end
	revision,nextCheck=items.BossRevision,now+0.15
	local task1=State.Task1
	if task1 and (task1.Name=="menus" or task1.Name=="challenges") then return end
	-- No spawn may steal movement from an approach, fight or reward collection.
	if fighting or State.Context.Loot then return end
	local key,model=ready(now)
	if not key then return end
	pending=model or key
	if task1 and task1.Name=="setfield" then
		State.Context.Cancelled=true
		State.Context.Cancelled2=true
	end
end
require("@s/core/listeners").Add("bossSpawn",Services.RunService.Heartbeat:Connect(checkSpawn))
Manager.Add("boss_spawn",function(ctx)
	checkSpawn()
	if not pending then return true end
	local target=pending
	pending=false
	local key,model,field,anchor=ready(os.clock(),target)
	if not key then return true end
	return engage(ctx,key,model,field,anchor,true)
end,false,nil,Manager.Priorities.challenges+1)
Manager.EnabledTasks.boss_spawn=true

Manager.Add("bosses",function(ctx)
	local now=os.clock()
	if now<nextScan or not (cfg.windy or cfg.crab or cfg.mondo or cfg.mondo_loot or cfg.vicious or cfg.snail or cfg.king_beetle or cfg.tunnel_bear or cfg.commando or cfg.snowbear or cfg.stick_bug) then return true end
	nextScan=now+0.75
	local today=math.floor(os.time()/86400)
	if today~=day then day,wins=today,0 end
	if Remotes.InRoboRound() then return true end
	-- A kill event can arrive between two scheduler passes, after the model is gone.
	for key in names do
		local at=killTime(key)
		if (cfg[key] or key=="mondo" and cfg.mondo_loot) and at>(handled[key] or 0) and now-at<7 then
			local origin=State.Root.Position
			-- Cave and tunnel rewards are local to the arena, outside FlowerZones.
			local arena=arenas[key] and key~="snail"
			local field=if arena then nil else Field.Find(origin)
			if not field and not arena and key~="vicious" then continue end
			handled[key]=now+2
			if key=="windy" then wins+=1 end
			return collectAndReturn(ctx,key,origin,field,at)
		end
	end
	if cfg.boss_rush then
		local id,model,zone,point=ready(now)
		if id then return engage(ctx,id,model,zone,point,true) end
	end
	local key,model,field,anchor=choose(now,cfg.boss_rush)
	if not key then
		local left=3600-os.time()%3600
		if cfg.mondo and not body(items.Mondo) and cfg.mondo_prep and left<=cfg.mondo_prep_time and Field.FieldNames["Mountain Top Field"] then
			local zone=workspace.FlowerZones:FindFirstChild("Mountain Top Field")
			if zone then
				status("mondo","Preparing",left)
				local start=State.Root.Position
				local point=Battle.Dodge(start,zone.Position,Vector3.zero,zone,"mondo",items,now,24,1,cfg.radius_mondo,true)
				if point and (Field.Find(start)~="Mountain Top Field" or Battle.Distance(start,zone.Position)<Battle.Orbits.mondo.min) then
					Movement.Move(Vector3.new(point.X,zone.Position.Y,point.Z),"Mountain Top Field")
				end
				task.wait(0.25)
				nextScan=0
				return false
			end
		end
		return true
	end
	if model and cfg.boss_rush then return true end
	if cfg.baby_love and not Remotes.GetBuffInfo("Baby Love") then status(key,"Waiting for Baby Love") return true end
	return engage(ctx,key,model,field,anchor,false)
end)
Manager.EnabledTasks.bosses=true
return nil

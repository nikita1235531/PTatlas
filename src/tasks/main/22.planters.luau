local Manager = require("@s/core/manager")
local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Field = require("@s/movement/field")
local Movement = require("@s/movement")
local Walk = require("@s/movement/token_walk")
local Records = require("@s/listeners/state").Items.TokensIdMap
local Remotes = require("@s/remotes")
local Services = require("@s/services")
local pressHarvest = require("@s/features/planter_input")
local Rules = require("@s/features/planters")
local Policy = require("@s/features/planter_policy")
local prefs = require("@s/library/preferences")
local function questMode()
	return cfg.quest_enabled and cfg.quest_planters
end
local function enabled()
	return cfg.planters_enabled or questMode()
end
local function quests()
	if not questMode() or not next(cfg.quest_allowed_planters or {}) then return nil end
	local q=require("@s/features/quests")
	q.Refresh()
	return q.State.Planters
end
local function protected(p,active)
	local wax=cfg.planters_enabled and cfg.planters_rewards_enabled and p.field and (if cfg.reward_recipes then require("@s/features/reward_recipes").Due(cfg,p) else require("@s/features/wax").Matches(cfg,p.name,p.field))
	local quest=Policy.Wanted(active,p,cfg.quest_allowed_planters)
	return wax,quest
end
local function ready(p,active)
	local wax,quest=protected(p,active)
	if wax or quest then
		return p.percent>=100 and not (p.smoking and (wax or cfg.quest_planters_ignore_smoking))
	end
	return Rules.Ready(cfg,p)
end
local Text = require("@s/library/preferences").Text
local nextCheck, retry, seen = 0, {}, {}
local lastStatus, keepUntil = "", 0
local function status(message,hold)
	if not hold and os.clock()<keepUntil and (message=="Waiting for growth" or message=="No local planters found") then return end
	keepUntil=os.clock()+(hold or 0)
	if message==lastStatus then return end
	lastStatus=message
	local update = Config.GetUpdateEvent("planter_status")
	if update then update(Text(message)) end
end
-- Use the same label as the growth panel if a record lacks its name or growth.
local function labelInfo(bulb)
	if not bulb or not bulb:IsA("BasePart") then return nil end
	local attach = bulb:FindFirstChild("Gui Attach")
	local gui = attach and attach:FindFirstChild("Planter Gui")
	local bar = gui and gui:FindFirstChild("Bar")
	local label = bar and bar:FindFirstChild("TextLabel")
	if label and label:IsA("TextLabel") then
		local name, percent = label.Text:match("^(.-)%s*%(([0-9.]+)%%%)")
		return name, tonumber(percent)
	end
	return nil
end
local cursor, samples, nextPlant = {replant={},harvested={},planted={}}, {}, 0
local function read()
	local data = debug.getupvalue(Remotes.LocalPlanters,1)
	if type(data) ~= "table" then return nil end
	local result, actors, incomplete = {}, {}, false
	for _, entry in data do
		if type(entry) ~= "table" or not entry.ActorID then continue end
		local id = entry.ActorID
		if entry.IsMine ~= true then continue end
		actors[id] = true
		if entry.Active==false then continue end
		local model = entry.PotModel
		local bulb = entry.BulbPart or entry.Bulb
		local part = if model and model:IsA("Model") then model.PrimaryPart else model
		if not part or not part:IsA("BasePart") then part = bulb end
		if not part or not part.Parent or not part:IsA("BasePart") then
			incomplete=true
			continue
		end
		local pos = entry.Pos or part.Position
		local field = Field.Find(pos) or Field.Find(part.Position)
		if not field then incomplete=true end
		local fraction = tonumber(entry.GrowthPercent)
		if fraction and fraction<0 then fraction=nil end
		local name, displayPercent = labelInfo(bulb)
		local percent = if fraction then (if fraction <= 1 then fraction*100 else fraction) else displayPercent or 0
		local started = tonumber(entry.PlantedAt)
		seen[id] = seen[id] or os.clock()
		local age = os.clock()-seen[id]
		local planting=cursor.planted[tostring(id)]
		if type(planting)=="table" and type(planting.at)=="number" and planting.field==field and planting.name==Policy.Key(name or entry.Type or entry.PlanterType) then
			age=math.max(0,os.time()-planting.at)
		end
		if started and started > 0 then
			local elapsed = workspace:GetServerTimeNow()-started
			if elapsed >= 0 and elapsed < 7*86400 then age = elapsed end
		end
		local smoke = bulb and bulb:FindFirstChildWhichIsA("Smoke",true)
		result[id] = { cycle=cursor.active, mine=true, id=id, pos=pos, field=field, part=part, source=entry,
			name=name or entry.Type or entry.PlanterType or (model and model.Name), age=age,
			smoking=entry.Puffshroom or entry.IsSmoking or entry.Smoking or (smoke and smoke.Enabled),
			percent=math.clamp(percent,0,100) }
	end
	return result, actors, incomplete
end
local function stopped(context)
	return not cfg.autofarm or not enabled() or (Remotes.InRoboRound and Remotes.InRoboRound()) or context.Cancelled or context.Cancelled2 or State.Humanoid.Health <= 0
end
local function loot(context, pot)
	local start = os.clock()
	local last = start
	Field.Set(pot.field)
	while not stopped(context) and os.clock()-start < 14 do
		local nearest, record, distance = nil, nil, math.huge
		for id, token in Records do
			if token.Field ~= pot.field or (token.Position-pot.pos).Magnitude > 28 then continue end
			local gap = (token.Position-State.Root.Position).Magnitude
			if gap < distance and Walk.Reachable(token,gap,State.Humanoid.WalkSpeed,os.clock()) then
				nearest, record, distance = id, token, gap
			end
		end
		if nearest and record then
			Walk.Collect(context,record.Position,record.Bucket1,nearest)
			last = os.clock()
		elseif os.clock()-start >= 4 and os.clock()-last > 2.5 then break end
		task.wait(0.1)
	end
end

local potKey=Policy.Key
local cycleKey=Services.LocalPlayer and "cycle_"..Services.LocalPlayer.UserId
local saved=cycleKey and prefs.Extra and prefs.Extra[cycleKey]
if type(saved)=="table" and type(saved.cycle)=="number" and saved.cycle>=1 and saved.cycle<=5 then
	cursor.cycle=saved.cycle
	cursor.started=tonumber(saved.started)
	cursor.active=tonumber(saved.active)
	if type(saved.planted)=="table" then cursor.planted=saved.planted end
end
local function saveCycle()
	if cycleKey and prefs.Extra then
		prefs.Extra[cycleKey]={cycle=cursor.cycle,started=cursor.started,active=cursor.active,planted=cursor.planted}
		prefs.Save()
	end
end

local function forecast(list,now,active)
	local schedule={}
	local rows={}
	for id in samples do if not list[id] then samples[id]=nil end end
	for id,p in list do
		local sample=samples[id]
		if not sample or p.percent<sample.value then sample={value=p.percent,time=now} samples[id]=sample end
		local data=Policy.Metadata(Remotes.PlanterTypes,p.name)
		local rate
		if p.percent>sample.value and now>sample.time then rate=(p.percent-sample.value)/(now-sample.time)
		elseif data and data.MaxGrowth and data.MaxGrowth>0 then rate=100*Policy.Growth(data,p.field,Field.FieldColors)/data.MaxGrowth
		elseif p.age>60 and p.percent>0 then rate=p.percent/p.age end
		local wax,quest=protected(p,active)
		local left=Rules.ETA(cfg,p,rate,wax or quest)
		p.seconds=left
		local eta=if left then string.format("%02d:%02d:%02d",left//3600,left//60%60,math.floor(left)%60) else "..."
		if State.Night and left and left>=0 and left<math.huge then
			schedule[tostring(id)]={name=tostring(p.name),field=tostring(p.field),at=os.time()+math.ceil(left)}
		end
		table.insert(rows,tostring(p.name or "Planter").." / "..tostring(p.field).." "..eta)
	end
	if State.Night then State.Night.schedule=schedule end
	table.sort(rows)
	local fn=Config.GetUpdateEvent("pot_eta")
	if fn then fn(table.concat(rows,"\n")) end
end
-- Keep the display live even when combat or travel owns the farm thread.
State.RefreshPlanterTimers=function()
	local list=read()
	if not list then return end
	local active=if questMode() then require("@s/features/quests").State.Planters else nil
	forecast(list,os.clock(),active)
	return list
end
local function ledger()
	local pref=require("@s/library/preferences")
	local id="wax_"..Services.LocalPlayer.UserId
	pref.Extra[id]=pref.Extra[id] or {}
	return pref.Extra[id]
end
local function waxTimers()
	local update=Config.GetUpdateEvent("wax_timers")
	if not update then return end
	local book=ledger()
	local function days(id) return math.ceil(math.max(0,(book[id] or 0)-os.time())/86400) end
	update("Caustic · "..days("caustic").."d    Swirled · "..days("swirled").."d")
end
local function plant(context,list,now)
	if now<nextPlant or not Remotes.Cache then return false end
	nextPlant=now+5
	local function remaining(n)
		local t=Remotes.GetBuffTile(n.." Nectar")
		return if t then math.max(0,t.TimerStart+t.TimerDur-workspace:GetServerTimeNow()) else 0
	end
	local choose=require("@s/features/planting")
	local function pick(records)
		local active=quests()
		local eggs=Remotes.Cache().Eggs or {}
		if active then
			local name,field=Policy.ChooseQuest(active,cfg.quest_allowed_planters,records,eggs,Field.FieldNames,Remotes.PlanterTypes,Field.FieldColors)
			if name then return name,field,"quest" end
		end
		if not cfg.planters_enabled then return end
		if cfg.planters_rewards_enabled then
			local name,field
			if cfg.reward_recipes then
				name,field=require("@s/features/reward_recipes").Choose(cfg,records,eggs,Field.FieldNames)
			else
				name,field=require("@s/features/wax").Choose(cfg,ledger(),records,eggs,Field.FieldNames,os.time())
			end
			if name then return name,field end
		end
		if cfg.planters_method=="Cycles" and Policy.Validate(cfg,true) then return end
		local function bonus(name,zone,nectar)
			return Policy.Score(Policy.Metadata(Remotes.PlanterTypes,name),zone,Field.FieldColors,nectar)
		end
		local name,zone,key,index,cycle=choose(cfg,records,eggs,Field.FieldNames,remaining,cursor,os.clock(),bonus)
		if cycle and cursor.active and (cursor.active~=cycle or cursor.cycle~=cursor.active) then return end
		return name,zone,key,index,cycle
	end
	local name,field,key,index,cycle=pick(list)
	if not name or not field then return false end
	local zone=workspace.FlowerZones:FindFirstChild(field)
	if not zone then return false end
	nextPlant=now+15
	status("Planting planter")
	if Field.Find(State.Root.Position)~=field then Movement.Move(zone.Position,field) end
	if stopped(context) then return true end
	task.wait(0.45)
	if (Remotes.InRoboRound and Remotes.InRoboRound()) or stopped(context) or Field.Find(State.Root.Position)~=field then return true end
	local fresh,_,incomplete=read()
	if not fresh or incomplete then return true end
	local again,where,method,slot,round=pick(fresh)
	if again~=name or where~=field or method~=key or slot~=index or round~=cycle then return true end
	nextPlant=os.clock()+25
	Remotes.Event.PlayerActivesCommand({Name=name})
	local untilTime=os.clock()+5
	while os.clock()<untilTime and not stopped(context) do
		task.wait(0.25)
		local after=read()
		for id,p in after or {} do
			if not fresh[id] and p.field==field and (not p.name or potKey(p.name)==potKey(name)) then
				if key=="cycle" then
					if cursor.active~=cycle then
						cursor.started=os.time()
						cursor.planted={}
					end
					cursor.planted[tostring(id)]={at=os.time(),field=field,name=potKey(name)}
					cursor.active,cursor.cycle=cycle,index
					saveCycle()
				elseif type(key)=="number" then cursor[key]=index end
				cursor.replant[potKey(name)]=nil
				status("Planter planted")
				nextPlant=os.clock()+2
				return true
			end
		end
	end
	status("Planting unconfirmed")
	return true
end

-- Keep the in-flight request across scheduler cancellations, including the loot pass.
local harvest
local function complete(context,job)
	local pot,before=job.pot,job.before
	local id=pot.id
	status("Planter harvested",4)
	cursor.harvested[pot.field]=os.clock()
	if State.Night then
		State.Night.pots+=1
		State.Night.rest[pot.field]=os.time()
		if State.SaveNight then State.SaveNight() end
	end
	if cfg.planters_enabled and not job.quest and cfg.pot_repeat and cfg.planters_method=="Manual" then cursor.replant[potKey(pot.name)]=pot.field end
	retry[id], seen[id], samples[id] = nil, nil, nil
	job.confirmed=true
	if State.DiscordEvent then State.DiscordEvent("pot",tostring(pot.name or "Planter").." · "..tostring(pot.field)) end
	if cfg.planters_rewards_enabled and cfg.reward_recipes then
		require("@s/features/reward_recipes").Harvest(pot)
	end
	-- Never walk across the map for stale drops after a long interruption.
	if os.clock()-job.sent<45 then
		if (State.Root.Position-pot.pos).Magnitude>40 then
			for _,token in Records do
				if token.Field==pot.field and token.End>os.clock() and (token.Position-pot.pos).Magnitude<=28
					and (not token.Born or token.Born>=job.sent-1) then
					Movement.Move(pot.pos,pot.field)
					break
				end
			end
		end
		if stopped(context) then return false end
		if (State.Root.Position-pot.pos).Magnitude<=40 then
			local previous=context.Loot
			context.Loot=true
			local ok,err=pcall(loot,context,pot)
			context.Loot=previous
			if not ok then error(err) end
			if stopped(context) then return false end
		end
	end
	harvest=nil
	if before and cfg.planters_rewards_enabled then
		local drops=require("@s/features/wax").Record(cfg,ledger(),pot.name,pot.field,before,Remotes.Cache().Eggs or {},os.time())
		require("@s/library/preferences").Save()
		waxTimers()
		local update=Config.GetUpdateEvent("wax_drop")
		if update and drops~="" then update(drops.." · "..pot.field) end
	end
	-- Re-evaluate the next pot or replant before allowing setfield to run.
	nextCheck, nextPlant = 0, 0
	return false
end

local function resume(context,list,actors,now)
	local job=harvest
	if not job then return nil end
	if job.confirmed then return complete(context,job) end
	local id=job.pot.id
	if not actors[id] then
		job.missing=job.missing or now
		if now-job.missing>=0.45 then return complete(context,job) end
		return true
	end
	job.missing=nil
	local p=list[id]
	local busy=p and (p.source.Collecting or p.source.Collected)
	if now-job.sent<(if busy then 25 else 5) then return true end
	harvest=nil
	return nil
end

local lastNight
Manager.Add("planters", function(context)
	if lastNight~=State.Night then
		lastNight=State.Night
		if lastNight then
			for zone,at in lastNight.rest do
				if type(at)=="number" then cursor.harvested[zone]=os.clock()-math.max(0,os.time()-at) end
			end
		end
	end
	local now = os.clock()
	if not cfg.autofarm or not enabled() or now < nextCheck then return true end
	nextCheck = now + 1
	local list, actors, incomplete = read()
	if not list then State.MapPots={} status("No local planters found") return true end
	for id in seen do
		if not actors[id] then seen[id], retry[id], samples[id] = nil, nil, nil end
	end
	State.MapPots=list
	local active=quests()
	if cfg.planters_method=="Cycles" and cursor.active and cursor.started then
		local found=false
		for _,p in list do
			if Rules.Rule(cfg,p)=="planters_cycles_cycle"..cursor.active.."_" then
				found=true
			end
		end
		local streaming=false
		for id in actors do if not list[id] then streaming=true break end end
		if not found and not streaming then
			cursor.active,cursor.started,cursor.planted=nil,nil,{}
			saveCycle()
		end
	end
	if State.Night or not State.SelectedTab then forecast(list,now,active) end
	if cfg.planters_enabled and cfg.planters_rewards_enabled and not cfg.reward_recipes then waxTimers() end
	if Remotes.InRoboRound and Remotes.InRoboRound() then
		status("Harvest blocked during Robo Bear",5)
		return true
	end
	if stopped(context) then return false end
	local resumed=resume(context,list,actors,now)
	if resumed~=nil then return resumed end
	if cfg.atlas_planters and not (cfg.planters_enabled and cfg.planters_rewards_enabled) then
		if incomplete or not next(Remotes.PlanterTypes) then
			status("No local planters found",5)
			return true
		end
		return require("@s/features/atlas/planters/run")(context,active or {},status)
	end
	local pot
	for id, candidate in list do
		if now >= (retry[id] or 0) and ready(candidate,active) and (not pot or candidate.percent > pot.percent) then
			pot = candidate
		end
	end
	if not pot then
		if not incomplete and plant(context,list,now) then return false end
		local warning=Policy.Validate(cfg)
		if warning then status(warning) return true end
		status(if next(list) then "Waiting for growth" else "No local planters found")
		return true
	end
	local id = pot.id
	local root = State.Root
	local function cancelled()
		return stopped(context) or State.Root ~= root
	end
	local function approach(p,attempt)
		local v = root.Position - p.pos
		local side = Vector3.new(v.X,0,v.Z)
		side = if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis
		if attempt == 2 then side = Vector3.new(-side.Z,0,side.X) end
		local target = p.pos + side*4
		if v.Magnitude > 7 or attempt==2 then
			status("Approaching planter")
			if not cfg.route_tween and v.Magnitude<=9 then
				Movement.FarmParticle(target,1.5)
			else
				Movement.Move(target,p.field)
			end
		end
		if cancelled() then return end
		if State.Humanoid.Move then State.Humanoid:Move(Vector3.zero,false) end
		status("Waiting at planter")
		task.wait(0.55)
	end
	local questPot=Policy.Wanted(active,pot,cfg.quest_allowed_planters)
	local before=if cfg.planters_enabled and cfg.planters_rewards_enabled and not cfg.reward_recipes then table.clone(Remotes.Cache().Eggs or {}) else nil
	local sent,missingSince=false,nil
	local function pending(p) return p and (p.source.Collecting or p.source.Collected) end
	local usedKey, keyUnavailable=false,false
	local function confirmed(actors)
		if not sent or not actors or actors[id] then missingSince=nil return false end
		missingSince=missingSince or os.clock()
		return os.clock()-missingSince>=0.45
	end
	for attempt=1,2 do
		if cancelled() then return false end
		if not pending(pot) then approach(pot,attempt) end
		if cancelled() then return false end
		-- Streaming can replace the part. Track the owner and ActorID instead.
		local untilReady=os.clock()+2
		local current
		repeat
			local records,active=read()
			if confirmed(active) then return complete(context,harvest) end
			local p=records and records[id]
			if p and p.field==pot.field and potKey(p.name)==potKey(pot.name) then
				if not ready(p,quests()) then return false end
				pot=p
				if pending(p) or (root.Position-p.pos).Magnitude<=8 then current=p break end
			end
			task.wait(0.15)
		until cancelled() or os.clock()>=untilReady
		if cancelled() then return false end
		if current then
			status(if attempt==1 then "Harvesting planter" else "Retrying harvest")
			local ok = pending(current) and true or false
			-- E is global. Check the same nearby actor as the game before pressing it.
			if not ok and not usedKey and current.percent >= 100 then
				local nearest = if Remotes.LocalPlanters then Remotes.LocalPlanters(root.Position) else current.source
				if nearest and nearest.ActorID == id then
					local supported,pressed=pcall(pressHarvest,Services)
					keyUnavailable=not supported
					if supported and pressed then
						usedKey=true
						ok=true
						status("Pressed E at planter")
					end
				end
			end
			if not ok then
				if cancelled() then return false end
				status(if keyUnavailable then "Planter E unavailable" else "Requesting planter collection")
				if current.percent < 100 and Remotes.PromptCollect then
					-- An early harvest asks the player. Never accept or repeat that dialog automatically.
					local asked=pcall(Remotes.PromptCollect,id)
					if not asked or not pending(current) then
						retry[id]=os.clock()+60
						status("Harvest unconfirmed",10)
						return false
					end
					ok=true
				else
					ok=pcall(Remotes.Event.PlanterModelCollect,id)
				end
			end
			if ok and not sent then
				harvest={pot=pot,before=before,sent=os.clock(),quest=questPot}
			end
			sent=sent or ok
			local started=os.clock()
			local deadline=started+(if ok then 5 else 0.6)
			local busy=false
			while os.clock()<deadline do
				task.wait(0.15)
				if cancelled() then return false end
				local records,active=read()
				if confirmed(active) then return complete(context,harvest) end
				local latest=records and records[id]
				if latest then
					pot=latest
					if pending(latest) and not busy then
						status("Planter collection in progress")
						busy=true
						deadline=started+25
					elseif busy and not pending(latest) then
						busy=false
						deadline=math.min(deadline,os.clock()+1)
					end
				end
				if missingSince then deadline=math.max(deadline,missingSince+0.75) end
			end
			if busy then break end
		end
	end
	if not cancelled() then
		if not missingSince and not pending(pot) then harvest=nil end
		status(if usedKey then "Planter E unconfirmed" elseif keyUnavailable then "Planter input failed"
			elseif sent then "Harvest unconfirmed" else "Planter not ready nearby",10)
		retry[id]=os.clock()+12
	end
	return false
end)
local function refresh()
	nextCheck, nextPlant = 0, 0
	Manager.Cancel("planters",enabled(),State.Task1,"Cancelled",true)
	if not enabled() then status("Auto harvest off") end
end
Policy.Bind(Config,refresh)
for _,id in {"atlas_planters","planters_enabled","planters_method","quest_allowed_planters","quest_planters_ignore_smoking","quest_planters"} do
	Config.OnChange(id,refresh)
end
if Config.Subscribe then Config.Subscribe("quest_enabled",refresh) end
refresh()
return nil

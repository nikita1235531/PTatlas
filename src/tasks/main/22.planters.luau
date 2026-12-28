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
local Ready = require("@s/features/planters").Ready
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
local function read()
	local data = debug.getupvalue(Remotes.LocalPlanters,1)
	if type(data) ~= "table" then return nil end
	local result, actors = {}, {}
	for _, entry in data do
		if type(entry) ~= "table" or not entry.ActorID then continue end
		local id = entry.ActorID
		actors[id] = true
		if entry.IsMine ~= true or entry.Active==false then continue end
		local model = entry.PotModel
		local bulb = entry.BulbPart or entry.Bulb
		local part = if model and model:IsA("Model") then model.PrimaryPart else model
		if not part or not part:IsA("BasePart") then part = bulb end
		if not part or not part.Parent or not part:IsA("BasePart") then continue end
		local pos = entry.Pos or part.Position
		local field = Field.Find(pos) or Field.Find(part.Position)
		local fraction = tonumber(entry.GrowthPercent)
		local name, displayPercent = labelInfo(bulb)
		local percent = if fraction then (if fraction <= 1 then fraction*100 else fraction) else displayPercent or 0
		local started = tonumber(entry.PlantedAt)
		seen[id] = seen[id] or os.clock()
		local age = os.clock()-seen[id]
		if started and started > 0 then
			local elapsed = workspace:GetServerTimeNow()-started
			if elapsed >= 0 and elapsed < 7*86400 then age = elapsed end
		end
		local smoke = bulb and bulb:FindFirstChildWhichIsA("Smoke",true)
		result[id] = { mine=true, id=id, pos=pos, field=field, part=part, source=entry,
			name=name or entry.Type or entry.PlanterType or (model and model.Name), age=age,
			smoking=entry.Puffshroom or entry.IsSmoking or entry.Smoking or (smoke and smoke.Enabled),
			percent=math.max(percent,displayPercent or 0) }
	end
	return result, actors
end
local function stopped(context)
	return not cfg.autofarm or not cfg.planters_enabled or context.Cancelled or context.Cancelled2 or State.Humanoid.Health <= 0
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

local cursor, samples, nextPlant = {replant={},harvested={}}, {}, 0
local function potKey(name)
	return (tostring(name):lower():gsub("[^a-z]",""):gsub("planter$",""))
end
local function forecast(list,now)
	if cfg.planters_rewards_enabled then waxTimers() end
	local rows={}
	for id,p in list do
		local s=samples[id]
		if not s or p.percent<s.value then s={value=p.percent,time=now} samples[id]=s end
		local left
		if p.percent>=100 then left=0
		elseif p.percent>s.value then left=(100-p.percent)*(now-s.time)/(p.percent-s.value)
		elseif p.age>60 and p.percent>0 then left=(100-p.percent)*p.age/p.percent end
		table.insert(rows,tostring(p.field).." "..(if left then math.ceil(left/60).."m" else "…"))
	end
	local fn=Config.GetUpdateEvent("pot_eta")
	if fn then fn(table.concat(rows,"\n")) end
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
		if cfg.planters_rewards_enabled then
			local name,field=require("@s/features/wax").Choose(cfg,ledger(),records,Remotes.Cache().Eggs or {},Field.FieldNames,os.time())
			if name then return name,field end
		end
		return choose(cfg,records,Remotes.Cache().Eggs or {},Field.FieldNames,remaining,cursor,os.clock())
	end
	local name,field,key,index=pick(list)
	if not name or not field then return false end
	local zone=workspace.FlowerZones:FindFirstChild(field)
	if not zone then return false end
	nextPlant=now+15
	status("Planting planter")
	if Field.Find(State.Root.Position)~=field then Movement.Move(zone.Position,field) end
	if stopped(context) then return true end
	task.wait(0.45)
	if (Remotes.InRoboRound and Remotes.InRoboRound()) or stopped(context) or Field.Find(State.Root.Position)~=field then return true end
	local fresh=read()
	if not fresh then return true end
	local again,where=pick(fresh)
	if again~=name or where~=field then return true end
	nextPlant=os.clock()+25
	Remotes.Event.PlayerActivesCommand({Name=name})
	local untilTime=os.clock()+5
	while os.clock()<untilTime and not stopped(context) do
		task.wait(0.25)
		local after=read()
		for id,p in after or {} do
			if not fresh[id] and p.field==field and (not p.name or potKey(p.name)==potKey(name)) then
				if key then cursor[key]=index end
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

Manager.Add("planters", function(context)
	local now = os.clock()
	if not cfg.autofarm or not cfg.planters_enabled or now < nextCheck then return true end
	nextCheck = now + 1.5
	local list, actors = read()
	if not list then State.MapPots={} status("No local planters found") return true end
	for id in seen do
		if not actors[id] then seen[id], retry[id], samples[id] = nil, nil, nil end
	end
	State.MapPots=list
	forecast(list,now)
	if cfg.planters_rewards_enabled then waxTimers() end
	if Remotes.InRoboRound and Remotes.InRoboRound() then
		status("Harvest blocked during Robo Bear",5)
		return true
	end
	local pot
	for id, candidate in list do
		local ready=Ready(cfg,candidate)
		if cfg.planters_rewards_enabled and candidate.field and require("@s/features/wax").Matches(cfg,candidate.name,candidate.field) then
			ready=candidate.percent>=100 and not candidate.smoking
		end
		if now >= (retry[id] or 0) and ready and (not pot or candidate.percent > pot.percent) then
			pot = candidate
		end
	end
	if not pot then
		if plant(context,list,now) then return false end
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
	local before=if cfg.planters_rewards_enabled then table.clone(Remotes.Cache().Eggs or {}) else nil
	local function complete()
		status("Planter harvested",4)
		cursor.harvested[pot.field]=os.clock()
		if cfg.pot_repeat and cfg.planters_method=="Manual" then cursor.replant[potKey(pot.name)]=pot.field end
		retry[id], seen[id], samples[id] = nil, nil, nil
		loot(context,pot)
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
			if confirmed(active) then return complete() end
			local p=records and records[id]
			if p and p.field==pot.field and Ready(cfg,p) then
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
			sent=sent or ok
			local started=os.clock()
			local deadline=started+(if ok then 5 else 0.6)
			local busy=false
			while os.clock()<deadline do
				task.wait(0.15)
				if cancelled() then return false end
				local records,active=read()
				if confirmed(active) then return complete() end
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
		status(if usedKey then "Planter E unconfirmed" elseif keyUnavailable then "Planter input failed"
			elseif sent then "Harvest unconfirmed" else "Planter not ready nearby",10)
		retry[id]=os.clock()+12
	end
	return false
end)
local function refresh()
	nextCheck = 0
	Manager.Cancel("planters",cfg.planters_enabled,State.Task1,"Cancelled",true)
	if not cfg.planters_enabled then status("Auto harvest off") end
end
Config.OnChange("planters_enabled",refresh)
refresh()
return nil

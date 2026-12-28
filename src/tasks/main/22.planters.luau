local Manager = require("@s/core/manager")
local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Field = require("@s/movement/field")
local Movement = require("@s/movement")
local Walk = require("@s/movement/token_walk")
local Records = require("@s/listeners/state").Items.TokensIdMap
local Remotes = require("@s/remotes")
local Ready = require("@s/features/planters").Ready
local Text = require("@s/library/preferences").Text
local nextCheck, retry, seen = 0, {}, {}
local function status(message)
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
		if entry.IsMine ~= true then continue end
		local model = entry.PotModel
		local bulb = entry.Bulb
		local part = if model and model:IsA("Model") then model.PrimaryPart else model
		if not part or not part:IsA("BasePart") then part = bulb end
		if not part or not part.Parent or not part:IsA("BasePart") then continue end
		local field = Field.Find(part.Position)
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
		result[id] = { mine=true, id=id, pos=part.Position, field=field, part=part,
			name=name or entry.Type or entry.PlanterType or (model and model.Name), age=age,
			smoking=entry.IsSmoking or entry.Smoking or (smoke and smoke.Enabled),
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
	while not stopped(context) and os.clock()-start < 10 do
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
		elseif os.clock()-last > 1.8 then break end
		task.wait(0.1)
	end
end

local cursor, samples, nextPlant = {replant={}}, {}, 0
local function potKey(name)
	return (tostring(name):lower():gsub("[^a-z]",""):gsub("planter$",""))
end
local function forecast(list,now)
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
local function plant(context,list,now)
	if now<nextPlant or not Remotes.Cache then return false end
	nextPlant=now+5
	local function remaining(n)
		local t=Remotes.GetBuffTile(n.." Nectar")
		return if t then math.max(0,t.TimerStart+t.TimerDur-workspace:GetServerTimeNow()) else 0
	end
	local choose=require("@s/features/planting")
	local function pick(records)
		return choose(cfg,records,Remotes.Cache().Eggs or {},Field.FieldNames,remaining,cursor)
	end
	local name,field,key,index=pick(list)
	if not name or not field then return false end
	local zone=workspace.FlowerZones:FindFirstChild(field)
	if not zone then return false end
	nextPlant=now+15
	status("Planting planter")
	if Field.Find(State.Root.Position)~=field then Movement.Move(zone.Position,field) end
	if stopped(context) or Field.Find(State.Root.Position)~=field then return true end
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
			if not fresh[id] and p.field==field then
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
	if not list then status("No local planters found") return true end
	for id in seen do
		if not actors[id] then seen[id], retry[id], samples[id] = nil, nil, nil end
	end
	State.MapPots=list
	forecast(list,now)
	local pot
	for id, candidate in list do
		if now >= (retry[id] or 0) and Ready(cfg,candidate) and (not pot or candidate.percent > pot.percent) then
			pot = candidate
		end
	end
	if not pot then
		if plant(context,list,now) then return false end
		status(if next(list) then "Waiting for growth" else "No local planters found")
		return true
	end
	local id = pot.id
	retry[id] = now + 6
	status("Approaching planter")
	-- Land next to the pot, never inside its collision volume.
	local offset = State.Root.Position - pot.pos
	local side = Vector3.new(offset.X,0,offset.Z)
	local target = pot.pos + (if side.Magnitude > 0.1 then side.Unit else Vector3.xAxis)*4
	if offset.Magnitude > 8 then
		if not Movement.Move(target,pot.field) and (State.Root.Position-pot.pos).Magnitude > 14 then status("Planter out of range") return true end
		if (State.Root.Position-pot.pos).Magnitude > 8 then
			Movement.FarmParticle(target,2)
		end
	end
	if stopped(context) then return false end
	local fresh = read()
	local current = fresh and fresh[id]
	if not current or current.part ~= pot.part or not Ready(cfg,current) then return true end
	if (State.Root.Position-current.pos).Magnitude > 9 then status("Planter out of range") return true end
	status("Harvesting planter")
	retry[id] = os.clock()+30
	local ok = pcall(Remotes.Event.PlanterCollect,id)
	local deadline = os.clock()+5
	while ok and not stopped(context) and os.clock()<deadline do
		task.wait(0.2)
		local _, after = read()
		if after and not after[id] then
			status("Planter harvested")
			if cfg.pot_repeat and cfg.planters_method=="Manual" then cursor.replant[potKey(pot.name)]=pot.field end
			nextPlant=os.clock()+1
			retry[id], seen[id], samples[id] = nil, nil, nil
			loot(context,pot)
			nextCheck = os.clock()+1
			return false
		end
	end
	if not stopped(context) then status("Harvest unconfirmed") end
	return not stopped(context)
end)
local function refresh()
	nextCheck = 0
	Manager.Cancel("planters",cfg.planters_enabled,State.Task1,"Cancelled",true)
	if not cfg.planters_enabled then status("Auto harvest off") end
end
Config.OnChange("planters_enabled",refresh)
refresh()
return nil

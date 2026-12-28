local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Field = require("@s/movement/field")
local Remotes = require("@s/remotes")
local Items = require("@s/listeners/state").Items
local Session = require("@s/features/ai/session")
local Strategy = require("@s/features/ai/strategy")
local Analytics = require("@s/features/ai/analytics")
local Text = require("@s/library/preferences").Text
local stats = Session.Stats
local plan, nextReview, watch = nil, 0, {}
local steps = { movetofield=true, flower=true, token=true, prioritytoken=true, tokenlink=true, bubbles=true, flames=true }

local function show(id, message)
	local fn = Config.GetUpdateEvent(id)
	if fn then fn(message) end
end
local function reset()
	plan, stats.Preparing, stats.PlanField = nil, nil, nil
	show("plan_status", Text("No boost scheduled"))
end
Config.OnChange("plan_stop", reset)
Config.OnChange("plan_start", function()
	if not cfg.ai_enabled or not cfg.autofarm then
		show("plan_status", Text("Enable AI and farming first"))
		return
	end
	local field = (cfg.smart_field and stats.AutoField) or cfg.field
	if not Field.FieldNames[field] then return end
	local queue = {}
	for _, name in Strategy.Supplies do
		if cfg.plan_items[name] then table.insert(queue,name) end
	end
	plan = { field=field, time=os.clock()+cfg.plan_delay, items=queue, used=0 }
	stats.PlanField, stats.Preparing = field, true
end)

local function prepare(now, field)
	if not plan then return end
	local left = plan.time - now
	if left < -600 then reset() return end
	stats.Preparing = left > 0
	if left > 0 then
		show("plan_status", Text(plan.field) .. " · " .. math.ceil(left) .. Text(" sec") .. " · " .. #plan.items)
		return
	end
	if field ~= plan.field or not State.Task1 or State.Task1.Name ~= "setfield" or State.Context.Cancelled then
		show("plan_status", Text("Waiting for target") .. " · " .. Text(plan.field))
		return
	end
	-- One item per update, once per plan, re-check inventory and consent each time.
	if left >= -60 and cfg.plan_use and #plan.items > 0 and State.Status == "farm" then
		local data = Remotes.Cache()
		local server = workspace:GetServerTimeNow()
		while #plan.items > 0 do
			local name = table.remove(plan.items,1)
			if cfg.plan_items[name] and not (cfg.locked_materials and cfg.locked_materials[name]) and Strategy.Available(name,data,server,math.max(cfg.plan_reserve,cfg.supply_reserve or 0),Remotes.GetBuffInfo) then
				plan.used += 1
				Remotes.Event.PlayerActivesCommand({Name=name})
				data.PlayerActiveTimes[name] = server
				break
			end
		end
	end
	show("plan_status", Text(plan.field) .. " · " .. Text("Items requested") .. " " .. plan.used)
end

local function choose(now)
	local current = stats.AutoField or cfg.field
	if now < nextReview then return end
	nextReview = now + 30
	local eligible = {}
	for name in Field.FieldNames do
		if next(cfg.smart_fields) and not cfg.smart_fields[name] then continue end
		if name == "Stump Field" and Remotes.IsMobReady("StumpSnail")
			or name == "Coconut Field" and Remotes.IsMobReady("CoconutCrab")
			or name == "Mountain Top Field" and Items.Mondo then continue end
		table.insert(eligible,name)
	end
	table.sort(eligible)
	if not (table.find(eligible,current) and stats.Boost == current) then
		local _, _, ranked = Analytics.Summary(os.time())
		current = Strategy.Field(ranked, eligible, current, cfg.smart_fields)
	end
	stats.AutoField = current
	show("auto_field_status", if current then Text(current) else Text("No field samples"))
end
local function invalidate()
	nextReview, stats.AutoField = 0, nil
	show("auto_field_status","")
end
Config.OnChange("smart_fields",invalidate)
Config.OnChange("smart_field",invalidate)

local function tick(now)
	if not cfg.ai_enabled or not cfg.autofarm then
		if plan then reset() end
		if stats.AutoField then invalidate() end
		watch = {}
		return
	end
	local root, hum, task2 = State.Root, State.Humanoid, State.Task2
	if not root or not root.Parent or hum.Health <= 0 then watch = {} return end
	if plan then prepare(now, Field.Find(root.Position))
	elseif cfg.smart_field then choose(now) end
	if not cfg.smart_recovery then watch = {} return end
	local moving = State.Task1 and State.Task1.Name == "setfield" and task2 and steps[task2.Name]
		and not State.Context.Cancelled and not State.Context.Cancelled2 and not root.Anchored and hum.WalkSpeed > 0
		and (hum.MoveDirection.Magnitude > 0.1 or task2.Name == "movetofield" or task2.Name == "flower")
	if Strategy.Stalled(watch,now,State.FieldName,root.Position,moving,cfg.recovery_time) then
		State.Context.Cancelled, State.Context.Cancelled2 = true, true
		if cfg.route_tween and task2 and task2.Name == "movetofield" then
			require("@s/movement/pathfinding/route_tween").Cancel()
		else
			hum.Jump = true
		end
		hum:Move(Vector3.zero,false)
		Session.Route("",{})
		stats.Recoveries = (stats.Recoveries or 0) + 1
		show("recovery_status",Text("Route restarts") .. "  " .. stats.Recoveries)
	end
end
Config.Subscribe("autofarm",function(enabled)
	if not enabled then reset() invalidate() watch = {} end
end)
return tick

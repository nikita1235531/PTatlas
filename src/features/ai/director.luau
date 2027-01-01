local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Field = require("@s/movement/field")
local Remotes = require("@s/remotes")
local available = require("@s/features/quest_fields").IsAvailable
local policy = require("@s/features/field_policy")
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
local function eligible(name)
	return (not cfg.smart_field or not next(cfg.smart_fields) or cfg.smart_fields[name]) and available(name)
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
	if not eligible(field) then
		show("plan_status", Text("No safe field available"))
		return
	end
	local queue = {}
	for _, name in Strategy.Supplies do
		if cfg.plan_items[name] then table.insert(queue,name) end
	end
	plan = { field=field, time=os.clock()+cfg.plan_delay, items=queue, used=0 }
	stats.ActiveBoost = nil
	stats.PlanField, stats.Preparing = field, true
end)

local function prepare(now, field)
	if not plan then return end
	local left = plan.time - now
	if left < -600 or not eligible(plan.field) then
		reset()
		nextReview = 0
		return
	end
	stats.Preparing = left > 0
	if left > 0 then
		show("plan_status", Text(plan.field) .. " · " .. math.ceil(left) .. Text(" sec") .. " · " .. #plan.items)
		return
	end
	if field ~= plan.field or not State.Task1 or State.Task1.Name ~= "setfield" or State.Context.Cancelled or State.Context.Cancelled2 or State.Context.Loot then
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
	local choices = {}
	for name in Field.FieldNames do
		if eligible(name) then table.insert(choices,name) end
	end
	table.sort(choices)
	if not (table.find(choices,current) and stats.Boost == current) then
		local _, _, ranked = Analytics.Summary(os.time())
		current = Strategy.Field(ranked, choices, current, cfg.smart_fields)
	end
	stats.AutoField = current
	stats.NoSafeField = #choices == 0
	if not current then nextReview = now + 3 end
	show("auto_field_status", if current then Text(current) else Text("No safe field available"))
end
local function invalidate()
	nextReview, stats.AutoField, stats.NoSafeField, stats.ActiveBoost = 0, nil, nil, nil
	show("auto_field_status","")
end
Config.OnChange("smart_fields",invalidate)
Config.OnChange("smart_field",invalidate)
Config.Subscribe("field", invalidate)
Config.Subscribe("ai_enabled", function(enabled)
	if not enabled and plan then reset() end
	invalidate()
	watch = {}
end)

local function tick(now)
	if not cfg.ai_enabled or not cfg.autofarm then
		if plan then reset() end
		if stats.AutoField or stats.NoSafeField or stats.ActiveBoost then invalidate() end
		watch = {}
		return
	end
	local root, hum, task2 = State.Root, State.Humanoid, State.Task2
	if not root or not root.Parent or not hum or hum.Health <= 0 then watch = {} return end
	-- Resolve field changes at the next scheduler boundary. A boost must
	-- never interrupt a pickup or override an explicitly scheduled plan.
	if plan then prepare(now, Field.Find(root.Position)) end
	if not plan then
		stats.ActiveBoost = if cfg.smart_boost and not State.Night
			then policy.Boost(Field.FieldNames, Remotes.GetBuffTile, workspace:GetServerTimeNow(), eligible)
			else nil
		if cfg.smart_field then
			if stats.AutoField and not eligible(stats.AutoField) then nextReview = 0 end
			choose(now)
		end
	end
	if not cfg.smart_recovery then watch = {} return end
	local moving = State.Task1 and State.Task1.Name == "setfield" and task2 and steps[task2.Name]
		and not State.Context.Cancelled and not State.Context.Cancelled2 and not root.Anchored and hum.WalkSpeed > 0
		and (hum.MoveDirection.Magnitude > 0.1 or task2.Name == "movetofield" or task2.Name == "flower")
	if watch.root ~= root or watch.job ~= task2 then
		watch.root, watch.job, watch.pos = root, task2, nil
	end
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

const Stats = require("@s/features/ai/session").Stats
const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const Field = require("@s/movement/field")
const State = require("@s/state")

local rotate
Manager.Add("setfield", function()
	local fixed = StateConfig.ai_enabled and (Stats.PlanField or (StateConfig.smart_boost and Stats.ActiveBoost))
	if StateConfig.ai_enabled and StateConfig.smart_field and not Stats.AutoField and not fixed and not State.Night then
		return true
	end
	local field = fixed or (StateConfig.ai_enabled and StateConfig.smart_field and Stats.AutoField) or (StateConfig.progress_fields and select(2,require("@s/features/progression").Plan(State.Bees or 0))) or StateConfig.field
    if StateConfig.progress_fields and not Field.FieldNames[field] then field=StateConfig.field end

	if StateConfig.field_rotate and not fixed then
		rotate = rotate or require("@s/features/field_rotation").New()
		local selected = {}
		for name, enabled in StateConfig.rotation_fields or {} do
			if enabled then table.insert(selected,name) end
		end
		table.sort(selected)
		field = rotate(selected,StateConfig.rotation_seconds,require("@s/features/quest_fields").IsAvailable,os.clock()) or field
	else
		rotate = nil
	end
	local usePot=StateConfig.planters_enabled and (
		StateConfig.planters_method=="Manual" and StateConfig.planters_manual_farm_field
		or StateConfig.planters_method=="Nectar" and StateConfig.planters_nectar_farm_field)
	if usePot and not fixed then
		local atlasManual = StateConfig.atlas_planters and StateConfig.planters_method=="Manual" and not StateConfig.planters_rewards_enabled
		local best=-1
		for _,pot in State.MapPots or {} do
			local data = if atlasManual and pot.source then require("@s/remotes").PlanterTypes[pot.source.Type] else nil
			local matches = not atlasManual or (data and data.DisplayName or pot.name)==StateConfig.planters_manual_planter1_planter
			if matches and pot.mine and pot.field and Field.FieldNames[pot.field] and pot.percent<100 and pot.percent>best then
				field,best=pot.field,pot.percent
			end
		end
	end

	if State.Night then field=State.Night.field end
	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end

	const console = assert(State.Console)
	console.Status(true, `Farming {field}`)
	return "farm"
end)

Manager.EnabledTasks.setfield = true
return true

const Stats = require("@s/features/ai/session").Stats
const Manager = require("@s/core/manager")
const StateConfig = require("@s/core/config").State
const Field = require("@s/movement/field")
const State = require("@s/state")

Manager.Add("setfield", function()
	local field = (StateConfig.ai_enabled and (StateConfig.smart_boost and Stats.ActiveBoost or Stats.PlanField or StateConfig.smart_field and Stats.AutoField)) or StateConfig.field

	local usePot=StateConfig.planters_enabled and (
		StateConfig.planters_method=="Manual" and StateConfig.planters_manual_farm_field
		or StateConfig.planters_method=="Nectar" and StateConfig.planters_nectar_farm_field)
	if usePot and not (StateConfig.ai_enabled and (Stats.PlanField or (StateConfig.smart_boost and Stats.ActiveBoost))) then
		local best=-1
		for _,pot in State.MapPots or {} do
			if pot.mine and pot.field and Field.FieldNames[pot.field] and pot.percent<100 and pot.percent>best then
				field,best=pot.field,pot.percent
			end
		end
	end

	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end

	const console = assert(State.Console)
	console.Status(true, `Farming {field}`)
	return "farm"
end)

Manager.EnabledTasks.setfield = true
return true

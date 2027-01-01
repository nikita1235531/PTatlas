const Manager = require("@s/core/manager")
const State = require("@s/state")
const Config = require("@s/core/config").State
const WalkCenter = require("@s/tasks/farm/center_walk")
const CheckRange = require("@s/tasks/farm/check_range")

-- Run before the first reorderable pickup. Keep hazards and special objectives independent.
Manager.Add("center", function(context)
	if context.Puff then
		if not context.Avoid and not context.Loot and not CheckRange(State.Root.Position, context.Origin, 8) then
			WalkCenter(context, true)
		end
		return not context.Cancelled and not context.Cancelled2
	end
	if (Config.stay_under_balloons or Config.balloons) and not context.Loot and not context.IgnoreField
		and not context.Avoid and not context.ComboField and not context.Origin and not context.Range then
		local shadow, _, group = require("@s/features/ai/balloon")(context)
		if shadow then
			context.BalloonFarm=true
			context.BalloonGroup = group
			context.CenterFarm,context.OneSprinkler=true,true
			context.Origin,context.Range=shadow,10
			if not CheckRange(State.Root.Position,shadow,context.Range) or not require("@s/features/ai/under")(State.Root.Position) then
				if not WalkCenter(context,true) then return false end
			end
			return not context.Cancelled and not context.Cancelled2
		end
	end
	if not Config.center_only or context.Loot or context.IgnoreField or context.Avoid
		or context.Origin or context.Range or context.ComboField then return true end
	const area = State.FarmArea
	const selected = area and area.field == State.FieldName
	const center = if selected then area.center else State.FieldPosition
	const size = if selected then area.size else State.FieldSize
	if not center or not size then return true end
	const radius = math.min(Config.center_radius or 16, size.X * 0.4, size.Z * 0.4)
	context.CenterFarm = true
	context.Origin, context.Range = center, radius
	if not CheckRange(State.Root.Position, center, math.min(6, radius * 0.5)) then
		const reached = WalkCenter(context, true)
		if not reached and Config.smart_recovery and State.Humanoid.Health > 0 and not context.Cancelled and not context.Cancelled2 then
			State.Humanoid.Jump = true
		end
		-- A blocked return must still allow reachable pickups on this pass.
	end
	return not context.Cancelled and not context.Cancelled2
end, true, nil, Manager.Priorities.combo - 1)
Manager.EnabledTasks.center = true
return nil

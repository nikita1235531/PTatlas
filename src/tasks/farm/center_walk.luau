const State = require("@s/state")
const Config = require("@s/core/config").State
const Step = require("@s/services").RunService.PreRender
const directions = { Vector3.xAxis, Vector3.zAxis, -Vector3.xAxis, -Vector3.zAxis }
local index = 0

-- Short walks through the center keep the token queue responsive between pickups.
return function(context, returning)
	const root, hum, field = State.Root, State.Humanoid, State.FieldName
	const center = context.Origin
	const distance = math.min(5, context.Range * 0.75)
	const flat = Vector3.new(1, 0, 1)
	local goal = center
	if not returning and ((center - root.Position) * flat).Magnitude < 2 then
		index = index % #directions + 1
		goal += directions[index] * distance
	end
	local best, progress, dt = math.huge, os.clock(), 0.1
	while State.Active and Config.autofarm and (Config.center_only or context.Puff) and State.Root == root and State.Humanoid == hum and State.FieldName == field
		and not context.Cancelled and not context.Cancelled2 and hum.Health > 0 and hum.WalkSpeed > 0 do
		const delta = (goal - root.Position) * flat
		const gap = delta.Magnitude
		if gap <= math.min(1.5, distance * 0.5) then
			hum:Move(Vector3.zero, false)
			return true
		end
		if gap < best - 0.2 then
			best, progress = gap, os.clock()
		elseif os.clock() - progress > 0.5 then
			hum:Move(Vector3.zero, false)
			return false
		end
		hum:Move(delta / math.max(gap, hum.WalkSpeed * math.max(dt * 1.5, 0.06)), false)
		dt = Step:Wait()
	end
	if State.Humanoid == hum then hum:Move(Vector3.zero, false) end
	return false
end

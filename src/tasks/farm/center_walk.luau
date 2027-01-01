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
		if context.BalloonFarm then
			local area=State.FarmArea
			if area and area.field~=field then area=nil end
			local mid=area and area.center or State.FieldPosition
			local size=area and area.size or State.FieldSize
			local group = context.BalloonGroup
			local best = 0
			goal = center
			-- Try shorter strides in tight intersections before leaving a shadow.
			for _, stride in {distance, distance * 0.5} do
				for i=0,3 do
					local p=center+directions[(index+i-1)%4+1]*stride
					if math.abs(p.X-mid.X)>size.X/2 or math.abs(p.Z-mid.Z)>size.Z/2
						or not require("@s/features/ai/under")(p) then continue end
					local coverage = 1
					if group then
						coverage = 0
						for _, shadow in group do
							if (p-shadow).Magnitude <= 10.001 then coverage += 1 end
						end
					end
					if coverage > best then goal, best = p, coverage end
				end
				if best > 0 and (not group or best == #group) then break end
			end
		end
	end
	local best, progress, dt = math.huge, os.clock(), 0.1
	while State.Active and Config.autofarm and (Config.center_only or context.SproutTarget or context.Puff or context.BalloonFarm) and State.Root == root and State.Humanoid == hum and State.FieldName == field
		and not context.Cancelled and not context.Cancelled2 and hum.Health > 0 and hum.WalkSpeed > 0 do
		if context.BalloonFarm and (not (Config.stay_under_balloons or Config.balloons) or not require("@s/features/ai/under")(goal)) then break end
		const delta = (goal - root.Position) * flat
		const gap = delta.Magnitude
		if gap <= math.min(if context.BalloonFarm and not returning then 0.4 else 1.5, distance * 0.5) then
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

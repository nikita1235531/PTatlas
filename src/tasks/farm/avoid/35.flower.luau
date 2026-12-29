const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const CheckOverlap = require("@s/tasks/farm/avoid/32.overlap")
const CheckRange = require("@s/tasks/farm/check_range")
const WaitWhile = require("@s/services").WaitWhile

const GetMesh = require("@s/movement/pathfinding/mesh_cache")
const GetPath = require("@s/movement/pathfinding").GetPath
const FarmParticle = require("@s/movement").FarmParticle

const Session = require("@s/features/ai/session")
const StateConfig = require("@s/core/config").State
const ATTEMPTS = 100

-- Traverse neighboring rows in opposite directions and reverse at the last
-- corner. A token detour does not restart the pattern at the edge of the field.
local current_field: string? = nil
local cursor, direction = 0, 1
local blocked = false
const function sweep(field: string, center: Vector3, size: Vector3, start: Vector3, context: Types.Context, check_overlap: boolean): Vector3?
	const width, depth = math.max(0, size.X - 4), math.max(0, size.Z - 4)
	const spacing = if StateConfig.ai_enabled then StateConfig.ai_spacing else 11
	const columns = math.max(1, math.ceil(width / spacing))
	const rows = math.max(1, math.ceil(depth / spacing))
	const last = (columns + 1) * (rows + 1) - 1
	if field ~= current_field or cursor > last then
		current_field = field
		const x = math.clamp(math.round(((start.X - center.X) / math.max(1, width) + 0.5) * columns), 0, columns)
		const z = math.clamp(math.round(((start.Z - center.Z) / math.max(1, depth) + 0.5) * rows), 0, rows)
		cursor = z * (columns + 1) + (if z % 2 == 0 then x else columns - x)
		direction = 1
		blocked = false
	end
	for _ = 1, 2 * last do
		const row = math.floor(cursor / (columns + 1))
		const col = cursor % (columns + 1)
		const x = center.X + width * ((if row % 2 == 0 then col else columns - col) / columns - 0.5)
		const z = center.Z + depth * (row / rows - 0.5)
		const point = Vector3.new(x, center.Y, z)
		const delta = Vector3.new(x - start.X, 0, z - start.Z)
		const distance = delta.Magnitude
		if
			not blocked
			and distance > 3
			and CheckRange(point, context.Origin, context.Range)
			and (not check_overlap or CheckOverlap(point))
		then
			-- Yield to the scheduler frequently, even after a distant detour.
			if distance > 12 then
				const step = start + delta * (12 / distance)
				if CheckRange(step, context.Origin, context.Range) and (not check_overlap or CheckOverlap(step)) then
					return step
				end
			end
			return point
		end
		blocked = false
		if cursor == last then
			direction = -1
		elseif cursor == 0 then
			direction = 1
		end
		cursor += direction
	end
	return nil
end

const function walk(context, atlas: boolean?)
	if context.CenterFarm and not context.Avoid then
		const walkCenter = require("@s/tasks/farm/center_walk")
		return walkCenter(context)
	end
	const field = State.FieldName
	local area=not context.Loot and not context.IgnoreField and State.FarmArea
	if area and area.field~=field then area=nil end
	const field_pos = area and area.center or State.FieldPosition
	const field_size = area and area.size or State.FieldSize

	if not field or not field_pos or not field_size then
		return false
	end

	const start_pos = State.Root.Position
	const x, z = field_size.X, field_size.Z

	if context.Avoid then
		const mesh = GetMesh(field_pos, field_size, context.Avoid)
		const ids = mesh.PointIds
		const count = #ids

		if count > 0 then
			for _ = 1, ATTEMPTS do
				const flower = mesh.Waypoints[ids[math.random(1, count)]]
				const dx = flower.X - start_pos.X
				const dz = flower.Z - start_pos.Z
				const distance = dx * dx + dz * dz

				if distance < 36 or not CheckRange(flower, context.Origin, context.Range) then
					continue
				end

				-- stylua: ignore
				const path = GetPath(start_pos, flower, nil, nil, mesh.Waypoints, mesh.Connections)

				if context.Cancelled or context.Cancelled2 then
					return false
				end

				if not path then
					continue
				end

				for _, point in path do
					if not FarmParticle(point.Position, 4) then
						return false
					end
				end

				return true
			end
		end
	else
		local waypoint
		if StateConfig.ai_enabled and StateConfig.stay_under_balloons and not blocked then
			local _, point = require("@s/features/ai/balloon")(context)
			waypoint = point
		end
		if
			not waypoint and not atlas and StateConfig.ai_enabled
			and not context.Loot
			and not blocked
			and (StateConfig.forecast_spawns or StateConfig.smart_bees or StateConfig.ai_honey or StateConfig.ai_adapt)
		then
			local predicted=StateConfig.smart_bees and Session.Stats.Prediction
			local forecast=StateConfig.forecast_spawns and Session.Predict and Session.Predict(field,start_pos,State.Humanoid.WalkSpeed,os.clock(),StateConfig.spawn_horizon)
			if forecast and os.clock()>(Session.Stats.NextForecast or 0) then
				waypoint=forecast
				Session.Stats.ForecastTarget=forecast
				Session.Stats.NextForecast=os.clock()+2
			elseif predicted and (predicted-start_pos).Magnitude>5 and os.clock()>(Session.Stats.NextBee or 0) then
				waypoint=predicted
				Session.Stats.BeeTarget=predicted
				Session.Stats.NextBee=os.clock()+2
			elseif StateConfig.ai_honey or StateConfig.ai_adapt then
				waypoint = Session.Preferred(field, start_pos, os.clock(), StateConfig)
			end
			if
				waypoint
				and (
					(waypoint.X-start_pos.X)^2 + (waypoint.Z-start_pos.Z)^2 <= 9
					or math.abs(waypoint.X - field_pos.X) > field_size.X / 2
					or math.abs(waypoint.Z - field_pos.Z) > field_size.Z / 2
					or not CheckRange(waypoint, context.Origin, context.Range)
					or (StateConfig.balloons or StateConfig.marks) and not CheckOverlap(waypoint)
				)
			then
				waypoint = nil
			end
		end
		const preferZones = not context.Loot and (StateConfig.balloons or StateConfig.marks) == true
		waypoint = waypoint or sweep(field, field_pos, field_size, start_pos, context, preferZones)
		-- Small buff zones may lie between rows. Try nearby flowers before widening the search.
		if not waypoint and preferZones then
			for _ = 1, 24 do
				const flower = field_pos + Vector3.new((math.random()-0.5)*x, 0, (math.random()-0.5)*z)
				if (flower.X-start_pos.X)^2 + (flower.Z-start_pos.Z)^2 > 9
					and CheckRange(flower, context.Origin, context.Range) and CheckOverlap(flower) then
					waypoint = flower
					break
				end
			end
			waypoint = waypoint or sweep(field, field_pos, field_size, start_pos, context, false)
		end
		-- A narrow task range or map selection may contain no grid points.
		if not waypoint then
			const origin = context.Origin or field_pos
			const radius = math.min(context.Range or 8, 8)
			for i = 0, 7 do
				const angle = i * math.pi / 4
				const px = math.clamp(origin.X + math.cos(angle)*radius, field_pos.X-x/2, field_pos.X+x/2)
				const pz = math.clamp(origin.Z + math.sin(angle)*radius, field_pos.Z-z/2, field_pos.Z+z/2)
				const point = Vector3.new(px,field_pos.Y,pz)
				if (px-start_pos.X)^2 + (pz-start_pos.Z)^2 > 4 and CheckRange(point, context.Origin, context.Range) then
					waypoint = point
					break
				end
			end
		end
		if waypoint then
			Session.Route("Field", { waypoint })
			const reached = FarmParticle(waypoint, 2)
			blocked = not reached and not context.Cancelled and not context.Cancelled2
			return reached
		end
	end

	context.Priority = Manager.Priorities.preciseavoid
	WaitWhile(function()
		return not context.Cancelled and not context.Cancelled2
	end, 0.25)

	return true
end

Manager.Add("flower", walk, true, { "IgnoreFlower" })

Manager.EnabledTasks.flower = true
return walk

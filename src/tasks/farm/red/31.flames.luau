const Inside = require("@s/features/atlas/inside")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Bucket = require("@s/listeners/state").Items.Flame
const StateConfig = require("@s/core/config").State

const GetField = require("@s/tasks/farm/get_field")
const CheckRange = require("@s/tasks/farm/check_range")
const Hit = require("@s/utils/hit")

const GetBuffInfo = require("@s/remotes").GetBuffInfo
const FarmParticle = require("@s/movement").FarmParticle

const Session = require("@s/features/ai/session")
const RANGE = 15
const STOP_RADIUS = 5
-- Keep the arrival tolerance inside the heat radius.
const RANGE_SQ = (RANGE - STOP_RADIUS) ^ 2

Manager.Add("flames", function(context)
	if not next(Bucket) then
		Manager.EnabledTasks.flames = nil
		return true
	end

	const field = State.FieldName
	local area = State.FarmArea
	if area and (area.field ~= State.FieldName or context.IgnoreField) then area = nil end
	const field_pos = if area then area.center else State.FieldPosition
	const field_size = if area then area.size else State.FieldSize

	if not field or not field_pos or not field_size then
		return false
	end

	const smart = StateConfig.ai_enabled and StateConfig.ai_flame > 0
	const flame = if StateConfig.flames or smart then GetBuffInfo("Flame Heat") else nil
	local _, scorching

	if StateConfig.scorching then
		_, scorching = GetBuffInfo("Scorching Star Aura")
	end

	if
		(if flame then workspace:GetServerTimeNow() - flame <= 4 else not (StateConfig.flames or smart))
		and (not scorching or StateConfig.scorching_score ~= 0 and scorching >= StateConfig.scorching_score)
	then
		return true
	end

	const allowed = {}
	local minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge

	for pos, data in Bucket do
		if not Inside(context, State, pos) then continue end
		-- stylua: ignore
		if not data.Active or GetField(pos, data, Bucket, pos) ~= field
			or not CheckRange(pos, context.Origin, context.Range)
		then
			continue
		end

		allowed[pos] = true
		minX, maxX = math.min(minX, pos.X), math.max(maxX, pos.X)
		minZ, maxZ = math.min(minZ, pos.Z), math.max(maxZ, pos.Z)
	end

	if not next(allowed) then
		return true
	end
	const start_pos = State.Root.Position
	const start_pos_y = start_pos.Y

	const half_x = field_size.X * 0.5
	const half_z = field_size.Z * 0.5

	local best_count = 0
	local best_pos, best_dist

	const step = if Session.Limited(StateConfig) then math.max(7, StateConfig.perf_grid) else StateConfig.perf_grid
	for x = math.max(minX - RANGE, field_pos.X - half_x), math.min(maxX + RANGE, field_pos.X + half_x), step do
		for z = math.max(minZ - RANGE, field_pos.Z - half_z), math.min(maxZ + RANGE, field_pos.Z + half_z), step do
			local count = 0
			local dist = 0

			for pos in allowed do
				const dx = pos.X - x
				const dz = pos.Z - z
				const distance = dx * dx + dz * dz

				if distance <= RANGE_SQ then
					count += 1
					dist += distance
				end
			end

			if smart then
				dist += math.sqrt((x - start_pos.X) ^ 2 + (z - start_pos.Z) ^ 2) / StateConfig.ai_flame
			end
			if
				(count > best_count or best_dist and count == best_count and count > 0 and dist < best_dist)
				and CheckRange(Vector3.new(x, start_pos_y, z), context.Origin, context.Range)
				and not (context.Avoid and Hit(context.Avoid, start_pos, Vector3.new(x, start_pos_y, z)))
			then
				best_dist = dist
				best_count = count
				best_pos = Vector3.new(x, start_pos_y, z)
			end
		end
	end

	if best_pos and (Vector3.new(best_pos.X, start_pos_y, best_pos.Z) - start_pos).Magnitude > STOP_RADIUS then
		Session.Route("Flame", { best_pos })
		return FarmParticle(best_pos, STOP_RADIUS)
	end
	return true
end, true, { "Loot" })
return nil

const Types = require("@s/types")
const State = require("@s/state")
const Config = require("@s/core/config").State
const Session = require("@s/features/ai/session")
const Step = require("@s/services").RunService.PreRender
const Records = require("@s/listeners/state").Items.TokensIdMap
const Hit = require("@s/utils/hit")
const CheckRange = require("@s/tasks/farm/check_range")

const retry: { [Types.Token]: number } = setmetatable({}, { __mode = "k" })

const function reachable(token: Types.Token?, distance: number, speed: number, now: number): boolean
	if Config.route_tween then speed = Config.route_tween_speed end
	if not token or speed <= 0 or (retry[token] or 0) > now then
		return false
	end
	const radius = if Config.ai_enabled then Config.ai_radius else 1.1
	return token.End - now > math.max(0, distance - radius) / speed + 0.12
end

const function detour(context: Types.Context, pos: Vector3, target: Vector3, side: number)
	const center, size = State.FieldPosition, State.FieldSize
	if not center or not size or context.IgnoreField then
		return nil
	end
	const delta = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
	if delta.Magnitude < 1 then
		return nil
	end
	const perpendicular = Vector3.new(-delta.Z, 0, delta.X).Unit * Config.ai_side
	for _, sign in { side, -side } do
		const point = pos + perpendicular * sign
		if
			math.abs(point.X - center.X) > size.X / 2
			or math.abs(point.Z - center.Z) > size.Z / 2
			or not CheckRange(point, context.Origin, context.Range)
			or context.Avoid and (Hit(context.Avoid, pos, point) or Hit(context.Avoid, point, target))
		then
			continue
		end
		return point
	end
	return nil
end

-- Only the event listener and expiry cleanup may erase the token.
const function collect(
	context: Types.Context,
	target: Vector3,
	bucket: Types.TokenBucket,
	id: number,
	path: { any }?
): boolean
	const token = Records[id]
	if not token then
		return false
	end
	const root, humanoid = State.Root, State.Humanoid
	const field = State.FieldName
	const ai = Config.ai_enabled
	local radius = if ai then Config.ai_radius else 1.1
	const confirm = if ai then Config.ai_wait / 1000 else 0.18
	local brake = if ai then Config.ai_brake / 1000 else 0.07
	if ai and Config.smart_calibrate and not Config.route_tween then
		radius, brake = Session.Calibrate(radius, brake, humanoid.WalkSpeed)
	end
	const stuck = if ai then Config.ai_stuck / 1000 else 0.55
	local best, progress, dt = math.huge, os.clock(), 1 / 60
	local arrived: number? = nil
	local via: Vector3? = nil
	local attempts = 0
	local corrected = false
	const points = { target }
	if path then
		for i = 2, #path do
			table.insert(points, path[i].Pos)
		end
	end
	const kind = token.PriorityName or "Token"
	Session.Route(kind, points)
	const function finish(collected: boolean)
		humanoid:Move(Vector3.zero, false)
		Session.Result(
			if context.IgnoreField then nil else field,
			target,
			collected,
			os.clock(),
			Config.ai_window or 120
		)
		if collected then
			context.IgnoreFlower = true
		else
			retry[token] = os.clock() + (if ai then Config.ai_retry / 1000 else 0.65)
		end
		return collected
	end

	while true do
		const now = os.clock()
		if
			context.Cancelled
			or context.Cancelled2
			or State.Root ~= root
			or State.Humanoid ~= humanoid
			or humanoid.Health <= 0
			or (not context.IgnoreField and State.FieldName ~= field)
		then
			return false
		end
		if Records[id] ~= token or not bucket[id] or now >= token.End then
			return finish(not Records[id] and now < token.End)
		end
		const pos = root.Position
		const speed = if Config.route_tween then Config.route_tween_speed else humanoid.WalkSpeed
		if speed <= 0 or not context.IgnoreHeight and math.abs(pos.Y - target.Y) > 6 then
			break
		end
		const goal = via or target
		const dx, dz = goal.X - pos.X, goal.Z - pos.Z
		const distance = math.sqrt(dx * dx + dz * dz)
		const blocked = context.Avoid and Hit(context.Avoid, pos, goal)
		if via and Config.route_tween then
			via = nil
			continue
		elseif via and distance <= 1.5 then
			via, best, progress = nil, math.huge, now
			Session.Route(kind, points)
			continue
		elseif not via and distance <= radius then
			humanoid:Move(Vector3.zero, false)
			arrived = arrived or now
			if now - arrived >= confirm then
				if not ai or not Config.ai_correct or corrected or distance <= 0.35 then
					break
				end
				corrected, radius, arrived, best, progress = true, 0.35, nil, math.huge, now
			end
		elseif Config.route_tween then
			const goalPos = Vector3.new(target.X, pos.Y, target.Z)
			const ok = require("@s/movement/pathfinding/route_tween").Direct(goalPos, function()
				return context.Cancelled == true or context.Cancelled2 == true or Records[id] ~= token
					or not bucket[id] or os.clock() >= token.End or (not context.IgnoreField and State.FieldName ~= field)
			end)
			if not ok and Records[id] == token and bucket[id] and now < token.End then
				if context.Cancelled or context.Cancelled2 or not Config.route_tween then return false end
				break
			end
			continue
		elseif blocked or now - progress > stuck then
			if not ai or not Config.ai_detour or attempts >= 2 then
				break
			end
			via = detour(context, pos, target, if attempts == 0 then 1 else -1)
			if not via then
				break
			end
			Session.Stats.Detours += 1
			attempts += 1
			best, progress, arrived = math.huge, now, nil
			Session.Route("Detour", { via, target })
			continue
		else
			arrived = nil
			if distance < best - 0.2 then
				best, progress = distance, now
			end
			const stride = math.max(distance, speed * math.clamp(dt * 1.5, brake, 0.24))
			humanoid:Move(Vector3.new(dx / stride, 0, dz / stride), false)
		end
		dt = Step:Wait()
	end
	return finish(false)
end

return { Reachable = reachable, Collect = collect }

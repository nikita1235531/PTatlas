const Types = require("@s/types")
const State = require("@s/state")
const Config = require("@s/core/config").State
const Session = require("@s/features/ai/session")
const Step = require("@s/services").RunService.PreRender
const Records = require("@s/listeners/state").Items.TokensIdMap
const Hit = require("@s/utils/hit")
const CheckRange = require("@s/tasks/farm/check_range")

const retry: { [Types.Token]: number } = setmetatable({}, { __mode = "k" })

const failures: { [Types.Token]: number } = setmetatable({}, { __mode = "k" })

const function reachable(token: Types.Token?, distance: number, speed: number, now: number): boolean
	if not token or token.Collected or speed <= 0 or (retry[token] or 0) > now then
		return false
	end
	const radius = if Config.ai_enabled then math.min(Config.ai_radius, 1.1) else 1.1
	return token.End - now > math.max(0, distance - radius) / speed + 0.12
end

const Inside = require("@s/features/atlas/inside")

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
			or not Inside(context, State, point)
			or context.BalloonFarm and not require("@s/features/ai/under")(point)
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
	if not token or token.Collected or not bucket[id] or (path and path[1] and path[1].Record and path[1].Record ~= token) then
		return false
	end
	const root, humanoid = State.Root, State.Humanoid
	const field = State.FieldName
	const ai = Config.ai_enabled
	local radius = if ai then Config.ai_radius else 1.1
	const confirm = if context.DropOrigin then math.max(0.32,Session.PickupWait(Config)) else Session.PickupWait(Config)
	local brake = if ai then Config.ai_brake / 1000 else 0.07
	if ai and Config.smart_calibrate then
		radius, brake = Session.Calibrate(radius, brake, humanoid.WalkSpeed)
	end
	const stuck = if ai then Config.ai_stuck / 1000 else 0.55
	local fps = Session.Performance.FPS
	local best, progress, dt = math.huge, os.clock(), 1 / (if fps>0 then math.clamp(fps,10,144) else 60)
	local arrived: number? = nil
	local via: Vector3? = nil
	-- If a drop did not confirm underfoot, another stationary wait is not
	-- a new contact. Step back toward the source before walking in again.
	local reenter = false
	if context.DropOrigin and failures[token] and not root.Anchored then
		local flat = Vector3.new(1,0,1)
		local gap = ((target-root.Position)*flat).Magnitude
		local speed = humanoid.WalkSpeed
		if gap<3 and speed>0 and token.End-os.clock()>10/speed+confirm then
			local back = (context.DropOrigin-target)*flat
			local direction = if back.Magnitude>0.1 then back.Unit else Vector3.xAxis
			local point = target + direction*4.5
			if CheckRange(point,context.Origin,context.Range) and not (context.Avoid and Hit(context.Avoid,root.Position,point)) then
				via, reenter = point, true
			end
		end
	end
	local attempts = 0
	local corrected = false
	const points = { target }
	if path then
		for i = 2, #path do
			table.insert(points, path[i].Pos)
		end
	end
	const kind = token.PriorityName or "Token"
	Session.Stats.TargetPos,Session.Stats.TargetEnd,Session.Stats.TargetIcon=target,token.End,token.Icon
	Session.Stats.TravelSeconds=(target-root.Position).Magnitude/math.max(humanoid.WalkSpeed,1)
	Session.Route(kind, points, path and path[1], token)
	local function flow(waiting)
		local nextToken=path and path[2]
		if not ai or not Config.smooth_run or not nextToken or context.Cancelled or context.Cancelled2
			or context.BalloonFarm and not require("@s/features/ai/under")(nextToken.Pos)
			or not Records[nextToken.Id] or nextToken.Record and Records[nextToken.Id] ~= nextToken.Record
			or not nextToken.Source[nextToken.Id] or context.Avoid or State.Humanoid~=humanoid
			or not Inside(context, State, nextToken.Pos)
			or not CheckRange(nextToken.Pos, context.Origin, context.Range)
			or not context.IgnoreHeight and math.abs(root.Position.Y - nextToken.Pos.Y) > 6 then return false end
		local offset=(nextToken.Pos-root.Position)*Vector3.new(1,0,1)
		if offset.Magnitude<0.1 or not reachable(Records[nextToken.Id],offset.Magnitude,humanoid.WalkSpeed,os.clock()) then return false end
		-- Never send a full stride past a close successor on a slow frame.
		local speed=math.min(1, offset.Magnitude / math.max(0.1, humanoid.WalkSpeed * dt * 1.5))
		if waiting then
			local gap=((root.Position-target)*Vector3.new(1,0,1)).Magnitude
			speed=math.clamp((math.min(radius,0.35)-gap-0.05)/math.max(0.1,humanoid.WalkSpeed*math.max(dt*2,0.12)),0,0.4)
			if speed<=0 then return false end
		end
		local wish = require("@s/movement/steer")(humanoid.MoveDirection,offset.Unit*speed,dt,Config.turn_ms)
		local nextPos = root.Position + wish * humanoid.WalkSpeed * dt
		if not Inside(context, State, nextPos) or not CheckRange(nextPos, context.Origin, context.Range)
			or context.BalloonFarm and not require("@s/features/ai/under")(nextPos) then return false end
		humanoid:Move(wish,false)
		return true
	end
	const function finish(collected: boolean)
		if not collected or not flow(false) then
			humanoid:Move(Vector3.zero,false)
		end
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
			-- A stale high-priority token must not keep starving other pickups.
			local misses = math.min((failures[token] or 0) + 1, 4)
			failures[token] = misses
			local delay = if ai then Config.ai_retry / 1000 else 0.65
			retry[token] = os.clock() + math.min(5, delay * 2 ^ (misses - 1))
		end
		return collected
	end

	while true do
		const now = os.clock()
		if
			context.Cancelled
			or context.Cancelled2
			or context.BalloonFarm and not require("@s/features/ai/under")(target)
			or not Inside(context, State, target)
			or State.Root ~= root
			or State.Humanoid ~= humanoid
			or humanoid.Health <= 0
			or (not context.IgnoreField and State.FieldName ~= field)
		then
			if State.Humanoid == humanoid then humanoid:Move(Vector3.zero, false) end
			return false
		end
		if token.Collected or Records[id] ~= token or not bucket[id] or now >= token.End then
			return finish(token.Collected == true)
		end
		const pos = root.Position
		const speed = humanoid.WalkSpeed
		if speed <= 0 or not context.IgnoreHeight and math.abs(pos.Y - target.Y) > 6 then
			break
		end
		const goal = via or target
		const dx, dz = goal.X - pos.X, goal.Z - pos.Z
		const distance = math.sqrt(dx * dx + dz * dz)
		const blocked = context.Avoid and Hit(context.Avoid, pos, goal)
		if blocked then
			-- A moving obstacle can close the last few studs after planning.
			arrived = nil
		elseif via and distance <= (if reenter then 0.6 else 1.5) then
			reenter = false
			via, best, progress = nil, math.huge, now
			Session.Route(kind, points, path and path[1], token)
			continue
		elseif not via and distance <= radius then
			-- The braking radius can exceed the actual pickup radius on slow frames.
			-- Keep closing the gap while waiting instead of drifting toward the next drop.
			if distance > 0.35 then
				local stride = math.max(distance, speed * math.clamp(dt * 1.5, brake, 0.24))
				humanoid:Move(Vector3.new(dx / stride, 0, dz / stride), false)
			elseif not flow(true) then
				humanoid:Move(Vector3.zero, false)
			end
			-- The brake radius is not a contact. Start the confirmation timer
			-- near the centre, allowing a bounded grace period if blocked.
			if distance < best - 0.05 then best, progress = distance, now end
			if not arrived and distance>0.35 and now-progress<stuck then
				dt = Step:Wait()
				continue
			end
			arrived = arrived or now
			if now - arrived >= confirm then
				if (not context.Loot and (not ai or not Config.ai_correct)) or corrected or distance <= 0.35 then
					break
				end
				corrected, radius, arrived, best, progress = true, 0.35, nil, math.huge, now
			end
			dt = Step:Wait()
			continue
		end
		if blocked or now - progress > stuck then
			if not blocked and ai and Config.smart_recovery and attempts == 0 and not root.Anchored then
				humanoid.Jump = true
			end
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
			local wish = Vector3.new(dx / stride, 0, dz / stride)
			if ai and Config.smooth_run and not context.Avoid and not (context.DropOrigin and distance<=6)
				and distance > math.max(radius, speed * math.max(dt * 1.5, Config.turn_ms / 1000 * 0.5)) then
				local smooth = require("@s/movement/steer")(humanoid.MoveDirection, wish, dt, Config.turn_ms)
				local ahead = pos + smooth * speed * dt
				if Inside(context, State, ahead) and CheckRange(ahead, context.Origin, context.Range)
					and (not context.BalloonFarm or require("@s/features/ai/under")(ahead)) then
					wish = smooth
				end
			end
			humanoid:Move(wish, false)
		end
		dt = Step:Wait()
	end
	return finish(false)
end

return { Reachable = reachable, Collect = collect }

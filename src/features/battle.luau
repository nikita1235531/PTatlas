-- Distances on the field are horizontal. Score the whole segment, including
-- the predicted position when a coconut lands, not just its destination.
local function distance(a, b)
	local x, z = a.X - b.X, a.Z - b.Z
	return math.sqrt(x * x + z * z)
end
local function segment(a, b, p)
	local x, z = b.X - a.X, b.Z - a.Z
	local t = math.clamp(((p.X - a.X) * x + (p.Z - a.Z) * z) / math.max(x * x + z * z, 0.001), 0, 1)
	return distance(a:Lerp(b, t), p)
end
-- Minimum horizontal clearance and preferred orbit in studs. Apply these
-- limits at runtime as well as in the UI for profiles saved before the fix.
local orbits = {
	mondo = { min = 40, default = 45 },
	crab = { min = 26, default = 32 },
	snail = { min = 25, default = 30 },
	snowbear = { min = 20, default = 26 },
	stick_bug = { min = 18, default = 24 },
	vicious = { min = 16, default = 22 },
	windy = { min = 14, default = 20 },
	king_beetle = { min = 18, default = 24 },
	tunnel_bear = { min = 16, default = 25 },
	commando = { min = 16, default = 24 },
}

-- Adapted from BSSX fight.NearestField and KiteStep (see THIRD_PARTY.md).
local function nearest(pos, fields)
	local inside = fields.Find(pos)
	if inside and fields.FieldNames[inside] then
		return inside
	end
	local best, limit = nil, 60
	for _, f in fields.FieldSearch or {} do
		if not fields.FieldNames[f.name] or pos.Y < f.min.Y - 10 or pos.Y > f.max.Y then
			continue
		end
		local dx = pos.X - math.clamp(pos.X, f.min.X, f.max.X)
		local dz = pos.Z - math.clamp(pos.Z, f.min.Z, f.max.Z)
		local gap = math.sqrt(dx * dx + dz * dz)
		if gap < limit then
			best, limit = f.name, gap
		end
	end
	return best
end

-- Keep the direction test local. A blocked long-range destination can still
-- have a clear first step, but a blocked step must never win on orbit score.
local function probe(start, point, open)
	local delta = point - start
	local d = delta.Magnitude
	return not open or d < 0.01 or open(start, delta * math.min(1, 10 / d))
end
-- Use the territory axes so a rotated tunnel has the same behavior.
local function arenaGoal(key, start, enemy, zone, radius, side)
	local frame = zone.CFrame
	local function localPos(p)
		return if frame then frame:PointToObjectSpace(p) else p - zone.Position
	end
	local function world(p)
		return if frame then frame:PointToWorldSpace(p) else p + zone.Position
	end
	local p, e = localPos(start), localPos(enemy)
	if key == "tunnel_bear" then
		local alongX = zone.Size.X >= zone.Size.Z
		local gap = if alongX then p.X - e.X else p.Z - e.Z
		local ahead = if gap >= 0 then radius else -radius
		return world(if alongX then Vector3.new(e.X + ahead, p.Y, 0) else Vector3.new(0, p.Y, e.Z + ahead))
	elseif key == "king_beetle" then
		local angle = math.atan2(p.Z, p.X)
		local function ring(sign)
			local a = angle + sign * 0.52
			return world(
				Vector3.new(
					math.cos(a) * math.min(38, zone.Size.X * 0.36),
					p.Y,
					math.sin(a) * math.min(30, zone.Size.Z * 0.36)
				)
			)
		end
		local goal = ring(side)
		if distance(start, enemy) < 26 and segment(start, goal, enemy) < distance(start, enemy) - 2 then
			return ring(-side)
		end
		return goal
	elseif key == "commando" and enemy.Y > start.Y + 2 then
		-- Strafe away from the raised platform instead of following a vertical jump.
		return world(Vector3.new(p.X, p.Y, e.Z + (if p.Z >= e.Z then radius else -radius)))
	end
end
-- SnowballThrow supplies endpoints, not velocity. LocalFX detonates at
-- 95% of the flight. Its visual radius is an estimate of the danger zone.
local function prune(shots, now)
	for i = #shots, 1, -1 do
		if shots[i].impact + 0.18 < now then
			table.remove(shots, i)
		end
	end
end

local function trackSnowball(shots, data, now)
	if type(data) ~= "table" or typeof(data.Start) ~= "Vector3" or typeof(data.End) ~= "Vector3" then return end
	local span = (data.End - data.Start).Magnitude
	if not (span >= 0 and span < math.huge) then return end
	local scale = data.Scale or 1
	if type(scale) ~= "number" or not (scale > 0 and scale < math.huge) then return end
	local duration = span ^ 0.7 / 10 + 0.2
	prune(shots, now)
	if #shots >= 24 then table.remove(shots, 1) end
	table.insert(shots, {
		from = data.Start, goal = data.End, start = now, duration = duration,
		impact = now + duration * 0.95, size = 1 + (scale - 1) * 0.2,
	})
end

-- Sample once per steering update, shared by every candidate route.
local function forecasts(shots, now)
	prune(shots, now)
	local paths = {}
	for _, shot in shots do
		local left = shot.impact - now
		local path = { goal = shot.goal, left = left, size = shot.size }
		local span = (shot.goal - shot.from).Magnitude
		-- Estimate the initial render step at 60 Hz for the visual arc.
		local base = (2 / (60 * shot.duration)) ^ 0.125
		local steps = math.clamp(math.ceil(left / 0.08), 1, 48)
		for i = 0, steps do
			if left <= 0 then break end
			local t = left * i / steps
			local u = math.clamp((now - shot.start + t) / shot.duration, 0, 0.95)
			local lift = math.clamp((2 * math.min(u, 1 - u)) ^ 0.125 - base, 0, 0.5)
			table.insert(path, {t = t, pos = shot.from:Lerp(shot.goal, u) + Vector3.new(0, span * lift, 0)})
		end
		table.insert(paths, path)
	end
	return paths
end

local function snowCost(paths, start, point, rate)
	local function position(t)
		return start:Lerp(point, math.clamp(t * rate, 0, 1))
	end
	local cost = 0
	for _, path in paths do
		-- Cover timing jitter around impact, including crossing the blast
		-- after reaching the intended destination early.
		local gap = segment(position(path.left - 0.10), position(path.left + 0.18), path.goal)
		local blast = math.max(0, 16 * path.size + 2 - gap)
		local hit, previous = 0, nil
		for _, sample in ipairs(path) do
			local offset = sample.pos - position(sample.t)
			if previous then
				local delta = offset - previous
				local u = math.clamp(-previous:Dot(delta) / math.max(delta:Dot(delta), 0.001), 0, 1)
				hit = math.max(hit, 3 * path.size + 2 - (previous + delta * u).Magnitude)
			end
			previous = offset
		end
		cost += (blast * 35 + hit * 45) / (1 + math.max(0, path.left))
	end
	return cost
end

local function dodge(start, enemy, velocity, zone, key, items, now, speed, side, customRadius, entering, open, others)
	local center, size = zone.Position, zone.Size
	local w, h = math.max(1, size.X / 2 - 5), math.max(1, size.Z / 2 - 5)
	local frame = zone.CFrame
	local function clamp(point)
		local offset = if frame then frame:PointToObjectSpace(point) else point - center
		local clipped = Vector3.new(math.clamp(offset.X, -w, w), offset.Y, math.clamp(offset.Z, -h, h))
		local world = if frame then frame:PointToWorldSpace(clipped) else center + clipped
		return Vector3.new(world.X, start.Y, world.Z)
	end
	local dx, dz = start.X - enemy.X, start.Z - enemy.Z
	local angle = math.atan2(dz, dx)
	local profile = orbits[key]
	local safe = profile.min
	local radius = math.clamp(customRadius or profile.default, safe + 2, 55)
	local gap = distance(start, enemy)
	local retreat = gap < safe
	local drift = Vector3.new(velocity.X, 0, velocity.Z)
	local lead = math.min(0.35, 10 / math.max(1, drift.Magnitude))
	local future = enemy + drift * lead
	-- Give ground before an approaching boss enters the minimum radius.
	local closing = math.max(0, gap - distance(start, future))
	if closing > 0 then
		radius = math.max(radius, safe + 2 + closing)
		retreat = retreat or gap - closing < safe
	end
	local preferred = if entering then nil else arenaGoal(key, start, enemy, zone, radius, side)
	if preferred then
		preferred = clamp(preferred)
	end
	local snow = key == "snowbear" and items.Snowballs and forecasts(items.Snowballs, now)
	local best, score, leastRisk = nil, math.huge, math.huge
	local function consider(point, turn)
		local length = distance(start, point)
		if open and not entering and key ~= "tunnel_bear" and length < 0.25 then
			return
		end
		local clearance = distance(point, enemy)
		-- Never cut across the boss to reach the opposite side of the orbit.
		-- If already inside, allow only outward or tangential escape.
		if segment(start, point, enemy) + 0.01 < math.min(safe, gap) then
			return
		end
		if gap < safe and clearance <= gap + 0.01 then
			return
		end
		if entering and clearance < safe then
			return
		end
		local fraction = math.min(1, lead * speed / math.max(length, 0.01))
		local projected = start:Lerp(point, fraction) - drift * lead
		local closest = segment(start, projected, enemy)
		local risk = math.max(0, math.min(gap, safe) - closest)
		local cost = math.abs(turn - (if entering or retreat then 0 else 0.53)) * 6
			+ length * (if entering then 1 else 0.08)
			+ math.abs(clearance - radius)
		if preferred then
			cost += distance(point, preferred) * 1.6
		end
		cost += math.max(0, safe - distance(point, future)) * 12
		if retreat then
			cost -= distance(projected, enemy) * 12
		end
		if snow and #snow > 0 then
			cost += snowCost(snow, start, point, speed / math.max(length, 0.01))
		end
		for pos, drop in items.CrabCoconut do
			local left = drop.End - now
			if left >= 0 then
				local landing = start:Lerp(point, math.min(1, left * speed / math.max(length, 0.01)))
				cost += math.max(0, 23 - distance(landing, pos)) * 25 + math.max(0, 22 - distance(point, pos)) * 5
			end
		end
		for pos, r in items.Avoid do
			cost += math.max(0, r + 3 - segment(start, point, pos)) * 9 + math.max(0, r + 3 - distance(point, pos)) * 12
		end
		for _, other in others or {} do
			local r = other.radius
			local gap2 = distance(start, other.pos)
			local path = segment(start, point, other.pos)
			cost += math.max(0, math.min(gap2, r) - path) * 30 + math.max(0, r - distance(point, other.pos)) * 18
		end
		if (risk < leastRisk or (risk == leastRisk and cost < score)) and probe(start, point, open) then
			leastRisk, score, best = risk, cost, point
		end
	end
	if preferred then
		consider(preferred, 0)
	end
	for i = 0, 23 do
		local turn = (i - 11) * math.pi / 12
		local a = angle + turn * side
		consider(clamp(enemy + Vector3.new(radius * math.cos(a), 0, radius * math.sin(a))), turn)
	end
	-- Test short escape steps in tight tunnels where an entire orbit is blocked.
	if open and (not best or (key ~= "tunnel_bear" and distance(start, best) < 0.25)) and not entering then
		for i = 1, 16 do
			local a = i * math.pi / 8
			local point = clamp(start + Vector3.new(math.cos(a), 0, math.sin(a)) * 10)
			if distance(start, point) > 1 then
				consider(point, 0)
			end
		end
	end
	if not best then
		for _, x in { -w, w } do
			for _, z in { -h, h } do
				local offset = Vector3.new(x, 0, z)
				consider(clamp(if frame then frame:PointToWorldSpace(offset) else center + offset), 0)
			end
		end
	end
	return best
end
local function reward(records, origin, field, scatter, since, now, position, speed, reachable, retry, arena)
	local selected, best, priority = nil, math.huge, false
	for id, t in records do
		if retry and (retry[t] or retry[id] or 0) > now then
			continue
		end
		if t.Born and t.Born < since - 2 then
			continue
		end
		if t.Collected or (not t.Bucket1[id] and not (t.Bucket2 and t.Bucket2[id])) or t.End <= now then
			continue
		end
		local gap = distance(t.Position, origin)
		if arena=="tunnel_bear" then
			if gap>75 or (t.Field and t.Field~="None" and t.Field~=field) then continue end
		elseif not (scatter and field and t.Field == field) and gap > (if scatter then 45 else 28) then
			continue
		end
		if math.abs(t.Position.Y - position.Y) > 6 then
			continue
		end
		local d = distance(t.Position, position)
		if not reachable(t, d, speed, now) then
			continue
		end
		local cost = d + math.min(6, t.End - now) * 1.5
		local rare = t.Rare==true or (t.Bucket2~=nil and t.Bucket2[id]~=nil)
		if (rare and not priority) or (rare==priority and cost<best) then
			best, selected, priority = cost, id, rare
		end
	end
	return selected
end
-- Only take short diversions. Recheck the route every movement step.
local function clearPickup(start,goal,enemy,velocity,zone,key,items,now,speed,open,others)
	local margin=orbits[key].min+2
	local gap=distance(start,goal)
	local offset=if zone.CFrame then zone.CFrame:PointToObjectSpace(goal) else goal-zone.Position
	if math.abs(offset.X)>zone.Size.X/2-2 or math.abs(offset.Z)>zone.Size.Z/2-2 then return false end
	if segment(start,goal,enemy)<margin then return false end
	local lead=math.min(0.55,gap/math.max(1,speed)+0.15)
	if segment(start,goal-velocity*lead,enemy)<margin then return false end
	for pos,drop in items.CrabCoconut do
		if drop.End>=now and segment(start,goal,pos)<24 then return false end
	end
	for pos,radius in items.Avoid do
		if segment(start,goal,pos)<radius+3 then return false end
	end
	for _,other in others or {} do
		if segment(start,goal,other.pos)<other.radius+2 then return false end
	end
	if key=="snowbear" and items.Snowballs and snowCost(forecasts(items.Snowballs,now),start,goal,speed/math.max(gap,0.01))>0 then return false end
	return not open or gap<0.1 or open(start,goal-start)
end

local function pickup(start,enemy,velocity,zone,key,items,now,speed,open,others,field,impale,farm,hover,skip)
	if speed<=0 or distance(start,enemy)<orbits[key].min+2 then return end
	local best,goal,score=nil,nil,math.huge
	for id,t in items.TokensIdMap do
		local spike=t.PriorityName=="Impale" or t.Icon=="rbxassetid://2319083910"
		if not (if spike then impale else farm) or (skip[t] or 0)>now or not t.Bucket1[id] then continue end
		if field and t.Field~=field and t.Field~="None" then continue end
		local p=t.Position
		if math.abs(p.Y-(if hover then zone.Position.Y else start.Y))>6 then continue end
		local target=Vector3.new(p.X,if hover then p.Y+1.5 else start.Y,p.Z)
		local gap=(target-start).Magnitude
		if gap>32 or t.End-now<gap/speed+0.2 then continue end
		local cost=gap-(if spike then 50 elseif t.Rare then 8 else 0)
		if cost<score and clearPickup(start,target,enemy,velocity,zone,key,items,now,speed,open,others) then
			best,goal,score=t,target,cost
		end
	end
	return goal,best
end

local function safeEntry(start, goal, enemy, key)
	local safe = orbits[key].min
	return distance(goal, enemy) >= safe - 0.01
		and segment(start, goal, enemy) >= math.min(safe, distance(start, enemy)) - 0.01
end
return { Pickup = pickup, TrackSnowball = trackSnowball, SafeEntry = safeEntry, Nearest = nearest, Orbits = orbits, Dodge = dodge, Reward = reward, Distance = distance }

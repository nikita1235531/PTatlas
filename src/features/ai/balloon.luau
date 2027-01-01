local State = require("@s/state")
local balloons = require("@s/listeners/state").Items.Balloon
local inRange = require("@s/tasks/farm/check_range")
local cfg = require("@s/core/config").State
local selected, cached, refresh, lastArea, lastSize, lastOrigin, lastRange
-- Read optional numeric values only when the server exposes them.
local function quality(model,data)
	if not cfg.smart_shadow then return 0 end
	local size=data.Body.Size
	local weight=if size then math.clamp((size.X+size.Z)/4,0,8) else 0
	if not data.Seen then return weight end
	local now=os.clock()
	if data.Refresh and now<data.Refresh then return data.Weight end
	local function value(key)
		local attr=model:GetAttribute(key)
		if type(attr)=="number" then return attr end
		local item=model:FindFirstChild(key)
		if item and (item:IsA("NumberValue") or item:IsA("IntValue")) then return item.Value end
	end
	local pollen,capacity=value("Pollen"),value("Capacity")
	if pollen and capacity and capacity>0 then weight+=6*(1-math.clamp(pollen/capacity,0,1)) end
	local left=value("TimeLeft")
	if left then weight-=math.clamp(8-left,0,8) else weight-=math.min(2,(now-data.Seen)/90) end
	data.Refresh,data.Weight=now+0.5,weight
	return weight
end
local function overlap(start, center, size, context)
	local now = os.clock()
	if
		cached
		and now < refresh
		and lastArea == center
		and lastSize == size
		and lastOrigin == context.Origin
		and lastRange == context.Range
	then
		local same = true
		for id in balloons do
			if not cached.ids[id] then
				same = false
				break
			end
		end
		for id in cached.ids do
			if not balloons[id] or (balloons[id].Body.Position-cached.positions[id]).Magnitude>1.5 then
				same = false
				break
			end
		end
		if same then
			-- Recheck actual coverage near tangent circles, even on a
			-- sub-stud drift where the motion cache is otherwise valid.
			local coverage = 0
			for _, data in balloons do
				local p = data.Body.Position
				if (cached.pos.X-p.X)^2 + (cached.pos.Z-p.Z)^2 <= 100.001 then coverage += 1 end
			end
			same = coverage >= #cached.group
		end
		if same then
			return cached.pos, cached.group
		end
	end
	local list, ids, weights, positions = {}, {}, {}, {}
	for id, data in balloons do
		ids[id] = true
		positions[id] = data.Body.Position
		local p = data.Body.Position
		if math.abs(p.X - center.X) <= size.X / 2 and math.abs(p.Z - center.Z) <= size.Z / 2 then
			table.insert(list, Vector3.new(p.X, center.Y, p.Z))
			weights[#list]=quality(id,data)
		end
	end
	local best, count, cost = nil, 0, math.huge
	local function consider(p)
		if
			math.abs(p.X - center.X) > size.X / 2
			or math.abs(p.Z - center.Z) > size.Z / 2
			or not inRange(p, context.Origin, context.Range)
		then
			return
		end
		local n, sum = 0, 0
		for index, q in list do
			local d = (p.X - q.X) ^ 2 + (p.Z - q.Z) ^ 2
			if d <= 100.001 then
				n += 1
				sum += d - weights[index]*3
			end
		end
		local score = sum + 0.25 * (p - start).Magnitude
		if n > count or n == count and score < cost then
			best, count, cost = p, n, score
		end
	end
	-- An optimum lies at a centre or a pair of circle boundaries.
	for i, a in list do
		consider(a)
		for j = 1, i - 1 do
			local b = list[j]
			local delta = b - a
			local d = delta.Magnitude
			if d > 20 or d < 0.001 then
				continue
			end
			local middle = (a + b) * 0.5
			local offset = Vector3.new(-delta.Z, 0, delta.X) * (math.sqrt(math.max(0, 100 - d * d / 4)) / d)
			consider(middle)
			consider(middle + offset)
			consider(middle - offset)
		end
	end
	if count < 2 then
		cached = nil
		return
	end
	local group = {}
	local sum = Vector3.zero
	for _, q in list do
		if (q - best).Magnitude <= 10.0001 then
			table.insert(group, q)
			sum += q
		end
	end
	local centroid = sum / #group
	local inside = true
	for _, q in group do
		if (centroid - q).Magnitude > 10.0001 then
			inside = false
			break
		end
	end
	if inside then
		consider(centroid)
	end
	cached = { pos = best, group = group, ids = ids, positions = positions }
	lastArea, lastSize, lastOrigin, lastRange = center, size, context.Origin, context.Range
	refresh = now + math.max(0.35, (cfg.perf_zones or 250) / 1000)
	return best, group
end

-- Use the same projected shadow for normal tokens and flower movement.
return function(context)
	if context.Loot or context.IgnoreField or context.CenterFarm or context.Avoid then
		return
	end
	local area = State.FarmArea
	if area and area.field ~= State.FieldName then
		area = nil
	end
	local center = area and area.center or State.FieldPosition
	local size = area and area.size or State.FieldSize
	if not center or not size then
		return
	end
	local start = State.Root.Position
	local best, shadow, distance = nil, nil, math.huge
	for id, data in balloons do
		local p = data.Body.Position
		if math.abs(p.X - center.X) > size.X / 2 or math.abs(p.Z - center.Z) > size.Z / 2 then
			continue
		end
		local ground = Vector3.new(p.X, center.Y, p.Z)
		if not inRange(ground, context.Origin, context.Range) then
			continue
		end
		local d = (ground - start).Magnitude - quality(id,data)*2
		if id==selected and cfg.smart_shadow then d-=10 end
		if (id == selected and not cfg.smart_shadow) or d < distance then
			best, shadow, distance = id, ground, d
			if id == selected and not cfg.smart_shadow then
				break
			end
		end
	end
	selected = best
	local group
	if cfg.balloon_overlap then
		local point, members = overlap(start, center, size, context)
		if point then
			shadow, group = point, members
		end
	end
	if not shadow then
		return
	end
	local angle = math.atan2(start.Z - shadow.Z, start.X - shadow.X)
	local candidate, highest = nil, 0
	for i = 1, 16 do
		local a = angle + i * math.pi / 4
		local point = shadow + Vector3.new(math.cos(a), 0, math.sin(a)) * (if i <= 8 then 8 else 4)
		if
			math.abs(point.X - center.X) <= size.X / 2
			and math.abs(point.Z - center.Z) <= size.Z / 2
			and (point.X - start.X) ^ 2 + (point.Z - start.Z) ^ 2 > 16
			and inRange(point, context.Origin, context.Range)
		then
			if not group then
				return shadow, point
			end
			local score = 0
			for _, q in group do
				if (point - q).Magnitude <= 10.001 then
					score += 1
				end
			end
			if score == #group then
				return shadow, point, group
			end
			if score > highest then
				highest, candidate = score, point
			end
		end
	end
	if (shadow.X - start.X) ^ 2 + (shadow.Z - start.Z) ^ 2 > 16 then
		return shadow, shadow, group
	end
	return shadow, candidate or shadow, group
end

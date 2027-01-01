-- Try every first pickup, then extend each path greedily. Replan after
-- every pickup so a missing token never commits us to an obsolete route.
return function(options, depth, speed, now, waitTime, blocked, combo, budgetMs, reverseCost, start, magnet)
	local deadline = budgetMs and os.clock() + budgetMs / 1000
	if speed <= 0 or depth < 1 then
		return {}
	end

	-- Input is sorted by the selector. Preserve its first viable candidate
	-- as a fallback even if the obstacle checks consume the entire budget.
	local valid = table.create(#options)
	for _, item in options do
		if now + item.Distance / speed < item.Expires then
			if depth == 1 then
				return { item }
			end
			table.insert(valid, item)
		end
	end
	options = valid
	local count = #options
	if count < 2 then
		return options
	end
	depth = math.min(count, depth)

	-- Cache directed edges only for rows actually visited. A blocked leg
	-- in one direction does not imply the reverse is blocked (escape).
	local links, density = {}, {}
	local function neighbors(i)
		if links[i] then
			return links[i]
		end
		local a = options[i]
		local row, weight = {}, 0
		for j, b in options do
			if j == i then
				continue
			end
			if deadline and os.clock() >= deadline then
				return nil
			end
			if blocked and blocked(a.Pos, b.Pos) then
				continue
			end
			local dx, dz = a.Pos.X - b.Pos.X, a.Pos.Z - b.Pos.Z
			local gap = math.sqrt(dx * dx + dz * dz)
			row[j] = gap
			if magnet and gap < 6 and b.Expires > now + (a.Distance + gap) / speed + waitTime + 0.08 then
				weight = math.min(4, weight + (6 - gap) * 0.4)
			end
		end
		links[i], density[i] = row, weight
		return row
	end
	local best, bestCost = { options[1] }, math.huge
	for i, first in options do
		if deadline and os.clock() >= deadline or not neighbors(i) then
			break
		end
		local path, seen = { first }, { [i] = true }
		local current, cost = i, first.Cost
		if magnet and first.Expires - now - first.Distance / speed > 1.5 then
			cost -= density[i]
		end
		local previous = start
		local time = now + first.Distance / speed
		local discount = 0.45
		for _ = 2, depth do
			local nextIndex, nextCost, nextTime = nil, math.huge, 0
			local row = neighbors(current)
			if not row then
				return if bestCost < math.huge then best else path
			end
			for j, gap in row do
				if deadline and j % 8 == 0 and os.clock() >= deadline then
					return if bestCost < math.huge then best else path
				end
				if seen[j] then
					continue
				end
				local candidate = options[j]
				local arrival = time + waitTime + gap / speed
				if arrival + 0.08 >= candidate.Expires then
					continue
				end
				local leg = gap - (candidate.Bonus or 0) * 0.5
				if reverseCost and previous and gap > 0.1 and candidate.Expires - arrival > 1.5 then
					local here = options[current].Pos
					local ax, az = here.X - previous.X, here.Z - previous.Z
					local dot = (ax * (candidate.Pos.X - here.X) + az * (candidate.Pos.Z - here.Z))
						/ math.max(0.01, math.sqrt(ax * ax + az * az) * gap)
					leg += reverseCost * math.max(0, -dot)
				end
				if combo then
					-- Chain nearby complementary buffs before spending time travelling away.
					local prev = options[current].Buff
					if prev and candidate.Buff and prev ~= candidate.Buff then
						leg -= 3
					end
					leg -= math.max(0, 4 - gap * 0.5)
				end
				if leg < nextCost or leg == nextCost and (not nextIndex or candidate.Id < options[nextIndex].Id) then
					nextIndex, nextCost, nextTime = j, leg, arrival
				end
			end
			if not nextIndex then
				cost += discount * 12
				break
			end
			previous = options[current].Pos
			current, time = nextIndex, nextTime
			cost += discount * math.min(12, nextCost)
			discount *= 0.65
			seen[current] = true
			table.insert(path, options[current])
		end
		if cost < bestCost then
			best, bestCost = path, cost
		end
	end
	return best
end

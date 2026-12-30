-- Try every first pickup, then extend each path greedily. Replan after
-- every pickup so a missing token never commits us to an obsolete route.
return function(options, depth, speed, now, waitTime, blocked, combo, budgetMs, reverseCost, start, magnet)
	local deadline = budgetMs and os.clock()+budgetMs/1000
	local count = #options
	if count == 0 or speed <= 0 then
		return {}
	end
	depth = math.min(count, depth)
	if depth == 1 then
		return { options[1] }
	end
	local links, density = {}, {}
	for i, a in options do
		local row = {}
		links[i] = row
		density[i] = 0
		for j = 1, i - 1 do
			local b = options[j]
			local dx, dz = a.Pos.X - b.Pos.X, a.Pos.Z - b.Pos.Z
			local gap = math.sqrt(dx * dx + dz * dz)
			if not blocked or not blocked(a.Pos, b.Pos) then
				row[j] = gap
				if magnet and gap<6 and b.Expires > now+(a.Distance+gap)/speed+waitTime+0.08 then
					density[i] = math.min(4, density[i]+(6-gap)*0.4)
				end
			end
			if not blocked or not blocked(b.Pos, a.Pos) then
				links[j][i] = gap
				if magnet and gap<6 and a.Expires > now+(b.Distance+gap)/speed+waitTime+0.08 then
					density[j] = math.min(4, density[j]+(6-gap)*0.4)
				end
			end
		end
	end
	local best, bestCost = {}, math.huge
	for i, first in options do
		if i>1 and deadline and os.clock()>=deadline then break end
		local path, seen = { first }, { [i] = true }
		local current, cost = i, first.Cost
		if magnet and first.Expires-now-first.Distance/speed>1.5 then cost-=density[i] end
		local previous=start
		local time = now + first.Distance / speed
		local discount = 0.45
		for _ = 2, depth do
			local nextIndex, nextCost, nextTime = nil, math.huge, 0
			for j, gap in links[current] do
				if seen[j] then
					continue
				end
				local candidate = options[j]
				local arrival = time + waitTime + gap / speed
				if arrival + 0.08 >= candidate.Expires then
					continue
				end
				local leg = gap - (candidate.Bonus or 0) * 0.5
				if reverseCost and previous and gap>0.1 and candidate.Expires-arrival>1.5 then
					local here=options[current].Pos
					local ax,az=here.X-previous.X,here.Z-previous.Z
					local dot=(ax*(candidate.Pos.X-here.X)+az*(candidate.Pos.Z-here.Z))/math.max(0.01,math.sqrt(ax*ax+az*az)*gap)
					leg+=reverseCost*math.max(0,-dot)
				end
				if combo then
					-- Chain nearby complementary buffs before spending time travelling away.
					local prev = options[current].Buff
					if prev and candidate.Buff and prev ~= candidate.Buff then leg -= 3 end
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
			previous=options[current].Pos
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

-- Session-local statistics. Cells keep bounded exponentially weighted totals,
-- never a log of positions. Elapsed time, not frame count, controls decay.
local fields = {}
local stats = { Attempts = 0, Pickups = 0, Detours = 0, Rate = 0, Kind = "", Route = {}, Updated = 0 }

local arrivals = {}
local previous, sweepAt = nil,0
local function prune(now,window)
	for field,zone in arrivals do
		for id,r in zone do if now-r.at>60 then zone[id]=nil end end
		if not next(zone) then arrivals[field]=nil end
	end
	for field,zone in fields do
		for id,r in zone do if now-r.last>math.max(600,window*6) then zone[id]=nil end end
		if not next(zone) then fields[field]=nil end
	end
end
local nextChoice = 0
local frames, seconds, low, recovered = 0, 0, 0, 0
local performance = { FPS = 0, Limited = false }

-- Hysteresis prevents one slow frame from changing the planner budget.
local function frame(dt, cfg)
	frames += 1
	seconds += dt
	if seconds < 1 then
		return false
	end
	local fps = math.round(frames / seconds)
	performance.FPS = fps
	if os.clock()>=sweepAt then
		sweepAt=os.clock()+60
		prune(os.clock(),cfg.ai_window or 120)
	end
	frames, seconds = 0, 0
	local threshold = cfg.perf_threshold
	low = if fps < threshold then low + 1 else 0
	recovered = if fps >= threshold + 3 then recovered + 1 else 0
	local before = performance.Limited
	if not cfg.perf_auto or recovered >= 3 then
		performance.Limited = false
	elseif low >= 2 then
		performance.Limited = true
	end
	if before ~= performance.Limited and performance.Refresh then performance.Refresh() end
	return true
end

local function limited(cfg)
	return cfg.perf_auto and performance.Limited
end

-- Keep confirmed pickups bounded even on overnight sessions. A row is a run
-- of consecutive identical drops on the same field, never an inventory delta.
local limit = 500
local rows, head, count, collected = {}, 0, 0, 0
local function collect(token, stamp)
	local kind = token.PriorityName or "Token"
	if kind:match("^#%d+$") then kind="Other tokens" end
	stats.Loot = stats.Loot or {}
	stats.Loot[kind] = (stats.Loot[kind] or 0) + 1
	collected += 1
	local last = rows[head]
	if last and last.icon == token.Icon and last.name == kind and last.field == token.Field
		and stamp >= last.time and stamp-last.time <= 3 then
		last.count += 1
		last.time = stamp
	else
		head = head%limit + 1
		rows[head] = {time=stamp,icon=token.Icon,name=kind,field=token.Field,count=1}
		count = math.min(limit,count+1)
	end
end
local function history()
	local list = table.create(count)
	for i=1,count do list[i] = rows[(head-i)%limit+1] end
	return list,collected
end

local function reset()
	nextChoice = 0
	table.clear(fields)
	previous=nil
	table.clear(arrivals)
	stats.Loot={}
	table.clear(rows)
	head,count,collected = 0,0,0
	stats.Decisions = {}
	stats.Recoveries = 0
	stats.ForecastTarget, stats.BeeTarget, stats.NextForecast, stats.NextBee = nil, nil, nil, nil
	stats.TargetPos, stats.TargetEnd, stats.TravelSeconds, stats.TargetIcon = nil,nil,nil,nil
	stats.Attempts, stats.Pickups, stats.Detours, stats.Rate = 0, 0, 0, 0
	stats.Kind, stats.Route, stats.Updated = "", {}, 0
end

local function route(kind, points, candidate, record)
	stats.Kind, stats.Route, stats.Updated = kind, points, os.clock()
	if not record and kind ~= "Detour" then
		stats.TargetPos, stats.TargetEnd, stats.TravelSeconds, stats.TargetIcon = nil,nil,nil,nil
	end
	local pos = points[1]
	if not pos or kind=="" then return end
	local history = stats.Decisions or {}
	stats.Decisions = history
	local last = history[1]
	if last and last.kind == kind and last.pos == pos and stats.Updated-last.time < 1 then return end
	local reason = if kind == "Detour" then "avoid"
		elseif kind == "Field" and stats.ForecastTarget == pos then "forecast"
		elseif kind == "Field" and stats.BeeTarget == pos then "bees"
		elseif kind == "Field" then "walk"
		elseif record and record.Rare then "rare"
		elseif kind == "Token Link" then "link"
		elseif kind == "Bear Morph" then "morph"
		elseif #points > 1 then "chain" else "direct"
	table.insert(history,1,{kind=kind,pos=pos,time=stats.Updated,reason=reason,steps=#points,
		icon=record and record.Icon, cost=candidate and candidate.Cost,
		bonus=candidate and candidate.Bonus, expires=record and record.End})
	history[13]=nil
end

local function key(pos)
	return math.floor(pos.X / 16) * 65536 + math.floor(pos.Z / 16)
end

-- Learn the cadence of repeat spawns per 16-stud cell. Ignore simultaneous bursts.
local function observe(field, pos, now)
	local zone=arrivals[field] or {}
	arrivals[field]=zone
	local id=key(pos)
	local record=zone[id]
	if not record or now-record.at>60 then
		zone[id]={at=now,pos=pos,samples=0}
		return
	end
	local gap=now-record.at
	if gap<1 then return end
	local mean=record.mean or gap
	record.deviation=(record.deviation or 0)*0.65+math.abs(mean-gap)*0.35
	record.mean=mean*0.65+gap*0.35
	record.samples+=1
	record.at,record.pos=now,pos
end
local function predict(field,start,speed,now,horizon)
	if not field or speed<=0 or not arrivals[field] then return end
	local best,score=nil,math.huge
	for _,r in arrivals[field] do
		if r.samples<3 or r.deviation>r.mean*0.3 then continue end
		local left=r.at+r.mean-now
		local distance=(r.pos-start).Magnitude
		local eta=distance/speed
		if distance<5 or distance>35 or left<0 or left>horizon or eta>left+0.5 then continue end
		local cost=math.abs(eta-left)+r.deviation+eta*0.2
		if cost<score then score,best=cost,r.pos end
	end
	return best
end

local function touch(cell, now, window)
	if not cell then
		return { time = 0, honey = 0, hits = 0, misses = 0, last = now }
	end
	local factor = math.exp(-math.max(0, now - cell.last) / window)
	cell.honey *= factor
	cell.time *= factor
	cell.hits *= factor
	cell.misses *= factor
	cell.last = now
	return cell
end

local function sample(field, pos, honey, seconds, now, window)
	local zone = fields[field] or {}
	fields[field] = zone
	local id = key(pos)
	-- Keep aggregate earnings for directed transitions, never a position log.
	if previous and previous.field==field and previous.id~=id and now-previous.at<=3 and now>=previous.at
		and (pos-previous.pos).Magnitude<=60 then
		local edge=tostring(previous.id)..">"..tostring(id)
		local record=touch(zone[edge],now,window)
		record.time+=seconds
		record.honey+=honey
		zone[edge]=record
	end
	previous={field=field,id=id,pos=pos,at=now}
	local cell = touch(zone[id], now, window)
	zone[id] = cell
	local total = touch(zone.total, now, window)
	zone.total = total
	cell.pos = pos
	cell.time += seconds
	cell.honey += honey
	total.time += seconds
	total.honey += honey
	stats.Rate = 60 * total.honey / math.max(1, total.time)
end

local function result(field, pos, collected, now, window)
	stats.Attempts += 1
	if collected then
		stats.Pickups += 1
	end
	if not field then
		return
	end
	local zone = fields[field] or {}
	fields[field] = zone
	local id = key(pos)
	local cell = touch(zone[id], now, window)
	zone[id] = cell
	if collected then
		cell.hits += 1
	else
		cell.misses += 1
	end
end

local function score(field, pos, now, cfg, start)
	local zone = fields[field]
	local cell = zone and zone[key(pos)]
	if not cell then
		return 0
	end
	local window = cfg.ai_window
	local freshness = math.exp(-math.max(0, now - cell.last) / window)
	local bonus = 0
	local total = zone.total
	if cfg.ai_honey and total and total.honey > 0 and cell.time * freshness >= cfg.ai_samples then
		local relative = cell.honey / cell.time * total.time / total.honey
		bonus = cfg.ai_yield * math.clamp(relative - 1, -1, 1)
	end
	if cfg.ai_adapt and start and total and total.honey>0 then
		local edge=zone[tostring(key(start))..">"..tostring(key(pos))]
		if edge and edge.time>=cfg.ai_samples then
			local ratio=edge.honey*total.time/(edge.time*total.honey)
			bonus+=cfg.ai_yield*math.clamp(ratio-1,-1,1)*math.exp((edge.last-now)/window)
		end
	end
	if cfg.ai_adapt then
		bonus += (cell.hits - cell.misses * cfg.ai_miss) / (cell.hits + cell.misses + 2)
	end
	return bonus * freshness
end

local function preferred(field, start, now, cfg)
	local zone = fields[field]
	if not zone or now < nextChoice then
		return nil
	end
	nextChoice = now + 3
	if math.random() * 100 < cfg.ai_explore then
		return nil
	end
	local best, value = nil, 0.25
	for _, cell in zone do
		if not cell.pos then
			continue
		end
		local distance = (cell.pos - start).Magnitude
		if distance < 5 or distance > 30 then
			continue
		end
		local gain = score(field, cell.pos, now, cfg,start) - distance / 30
		if gain > value then
			best, value = cell.pos, gain
		end
	end
	return best
end

-- Save cell ages relative to the session clock, never raw Roblox objects.
local function snapshot(now)
	local result = {}
	for field, zone in fields do
		local rows = {}
		result[field] = rows
		for id, cell in zone do
			local p = cell.pos
			table.insert(rows, { tostring(id), cell.time, cell.honey, cell.hits, cell.misses,
				math.max(0, now - cell.last), if p then p.X else 0, if p then p.Y else 0, if p then p.Z else 0 })
		end
	end
	return result
end
local function restore(data, now, vector)
	local loaded = {}
	for field, rows in data do
		local zone = {}
		for _, row in rows do
			local id = if row[1]=="total" or tostring(row[1]):match("^%-?%d+>%-?%d+$") then row[1] else tonumber(row[1])
			for i = 2, 9 do
				assert(type(row[i]) == "number" and math.abs(row[i]) < math.huge and (i >= 7 or row[i] >= 0))
			end
			zone[id] = { time = row[2], honey = row[3], hits = row[4], misses = row[5], last = now - row[6],
				pos = if type(id)=="number" and row[2] > 0 then vector(row[7], row[8], row[9]) else nil }
		end
		loaded[field] = zone
	end
	fields = loaded
	previous=nil
end
local function topRoutes(field,now,cfg)
	local zone=fields[field] or {}
	local rows={}
	for edge,row in zone do
		if type(edge)~="string" or row.time<cfg.ai_samples or now-row.last>cfg.ai_window*3 then continue end
		local a,b=edge:match("^(%-?%d+)>(%-?%d+)$")
		if not a then continue end
		local from,to=zone[tonumber(a)],zone[tonumber(b)]
		if from and to and from.pos and to.pos then
			table.insert(rows,{from=from.pos,to=to.pos,rate=60*row.honey/row.time})
		end
	end
	table.sort(rows,function(a,b) return a.rate>b.rate end)
	return rows
end
local function heat(field, now, cfg)
	local cells, peak = {}, 0
	for _, cell in fields[field] or {} do
		if cell.pos and cell.time * math.exp((cell.last - now) / cfg.ai_window) >= cfg.ai_samples then
			local rate = cell.honey / cell.time
			table.insert(cells, { pos = cell.pos, rate = rate })
			peak = math.max(peak, rate)
		end
	end
	table.sort(cells, function(a,b) return a.rate > b.rate end)
	return cells, peak
end
-- Keep the configured wait as a floor. A single slow packet must not
-- stall all later pickups, and no server confirmation is synthesized.
local function pickupWait(cfg)
	local base = if cfg.ai_enabled then (cfg.ai_wait or 180)/1000 else 0.18
	if not cfg.ping_pickup or not performance.Ping then return base end
	local frame = 1/math.clamp(performance.FPS > 0 and performance.FPS or 60, 10, 144)
	return math.max(base, math.min(0.6, 2*performance.Ping + frame + 0.035))
end
local function calibrate(radius, brake, speed)
	local fps = performance.FPS
	if fps <= 0 or speed <= 0 then return radius, brake end
	local step = speed / math.clamp(fps, 8, 144)
	return math.clamp(radius + (step - 0.5) * 0.18, 0.4, 2.5), math.clamp(brake + step * 0.012, 0.03, 0.22)
end
return {
	PickupWait=pickupWait, TopRoutes=topRoutes, Prune = prune, Snapshot = snapshot, Restore = restore, Heat = heat, Calibrate = calibrate,
	Frame = frame,
	Performance = performance,
	Limited = limited,
	Preferred = preferred,
	Stats = stats,
	Reset = reset, Collect = collect, History = history,
	Route = route,
	Observe = observe, Predict = predict,
	Sample = sample,
	Result = result,
	Score = score,
}

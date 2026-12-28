-- Session-local statistics. Cells keep bounded exponentially weighted totals,
-- never a log of positions. Elapsed time, not frame count, controls decay.
local fields = {}
local stats = { Attempts = 0, Pickups = 0, Detours = 0, Rate = 0, Kind = "", Route = {}, Updated = 0 }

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
	frames, seconds = 0, 0
	local threshold = cfg.perf_threshold
	low = if fps < threshold then low + 1 else 0
	recovered = if fps >= threshold + 3 then recovered + 1 else 0
	if not cfg.perf_auto or recovered >= 3 then
		performance.Limited = false
	elseif low >= 2 then
		performance.Limited = true
	end
	return true
end

local function limited(cfg)
	return cfg.perf_auto and performance.Limited
end

local function reset()
	nextChoice = 0
	table.clear(fields)
	stats.Attempts, stats.Pickups, stats.Detours, stats.Rate = 0, 0, 0, 0
	stats.Kind, stats.Route, stats.Updated = "", {}, 0
end

local function route(kind, points)
	stats.Kind, stats.Route, stats.Updated = kind, points, os.clock()
end

local function key(pos)
	return math.floor(pos.X / 16) * 65536 + math.floor(pos.Z / 16)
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

local function score(field, pos, now, cfg)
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
		local gain = score(field, cell.pos, now, cfg) - distance / 30
		if gain > value then
			best, value = cell.pos, gain
		end
	end
	return best
end

return {
	Frame = frame,
	Performance = performance,
	Limited = limited,
	Preferred = preferred,
	Stats = stats,
	Reset = reset,
	Route = route,
	Sample = sample,
	Result = result,
	Score = score,
}

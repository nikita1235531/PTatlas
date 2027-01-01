-- Five-minute bins, rounded down in UTC. Never persist individual pickups.
local bins, trials, recent = {}, {}, {}
local bag = {}
local function totals()
	return { honey = 0, seconds = 0, picked = 0, missed = 0 }
end
local function add(dst, src)
	for key in dst do dst[key] += src[key] end
end
local function bucket(now, field)
	local key = tostring(math.floor(now / 300))
	local bin = bins[key] or {}
	bins[key] = bin
	local row = bin[field] or totals()
	bin[field] = row
	return row
end
local sessionTokens={picked=0,missed=0}
local function token(now, field, collected)
	if collected then sessionTokens.picked+=1 else sessionTokens.missed+=1 end
	local row = bucket(now, field)
	if collected then
		row.picked += 1
		local slot = now % 60
		local sample = recent[slot]
		if sample and sample.time > now then return end
		if not sample or sample.time ~= now then
			sample = { time = now, count = 0 }
			recent[slot] = sample
		end
		sample.count += 1
	else
		row.missed += 1
	end
end
local function minute(now)
	local count = 0
	for _, slot in recent do
		if slot.time > now - 60 and slot.time <= now then count += slot.count end
	end
	return count
end
local function summary(now)
	local day, week, fields, days = totals(), totals(), {}, {}
	local hours = {}
	for i = 1, 24 do hours[i] = totals() end
	for i = 1, 7 do days[i] = totals() end
	local current = math.floor(now / 300)
	for key, bin in bins do
		local age = current - tonumber(key)
		if age >= 2016 or age < 0 then
			bins[key] = nil
			continue
		end
		for field, row in bin do
			local total = fields[field] or totals()
			fields[field] = total
			add(total, row)
			add(week, row)
			add(days[1 + math.floor(age / 288)], row)
			if age < 288 then
				add(day, row)
				add(hours[1 + math.floor(age / 12)], row)
			end
		end
	end
	local ranked = {}
	for field, row in fields do
		if row.seconds > 0 then
			table.insert(ranked, { name = field, rate = 60 * row.honey / row.seconds, data = row })
		end
	end
	table.sort(ranked, function(a,b) return a.rate > b.rate or a.rate == b.rate and a.name < b.name end)
	return day, week, ranked, days, hours
end

-- Compare the actual slider combinations, separately per field and boost state.
local keys = {"ai_depth","ai_turn","ai_urgency","ai_spacing","ai_radius","ai_brake","ai_wait","ai_retry",
	"ai_yield","ai_refresh","ai_buff_weight","ai_explore","ai_miss","ai_bubble","ai_balloon","ai_mark","ai_flame","ai_gold"}
local function sample(now, field, honey, seconds, cfg, boosted)
	local row = bucket(now, field)
	row.honey += honey
	row.seconds += seconds
	if not cfg.ai_enabled or cfg.compare_farms then return end
	local group = field .. (if boosted then ":boost" else ":base")
	local list = trials[group] or {}
	trials[group] = list
	local current
	for _, entry in list do
		local match = entry.mode == cfg.ai_mode
		for _, k in keys do
			if entry.values[k] ~= cfg[k] then match = false break end
		end
		if match then current = entry break end
	end
	if not current then
		if #list >= 24 then
			local oldest = 1
			for i, entry in list do
				if entry.last < list[oldest].last then oldest = i end
			end
			table.remove(list, oldest)
		end
		current = { values = {}, mode = cfg.ai_mode, seconds = 0, honey = 0 }
		for _, k in keys do current.values[k] = cfg[k] end
		table.insert(list, current)
	end
	current.last = now
	current.seconds += seconds
	current.honey += honey
	if current.seconds < 120 then return end
	local best = current
	for _, entry in list do
		if entry.seconds >= 120 and (not cfg.smart_hive or entry.mode == cfg.ai_mode)
			and entry.honey / entry.seconds > best.honey / best.seconds then
			best = entry
		end
	end
	if best.honey / best.seconds > current.honey / current.seconds * 1.05 then return best end
end

local function forecast(field, pollen, capacity, dt)
	if not field or bag.field ~= field or bag.capacity ~= capacity or dt <= 0 or dt > 3 or pollen < bag.pollen then
		bag = { field = field, pollen = pollen, capacity = capacity, time = 0, rate = 0 }
		return nil
	end
	local alpha = 1 - math.exp(-dt / 12)
	bag.rate += ((pollen - bag.pollen) / dt - bag.rate) * alpha
	bag.pollen = pollen
	bag.time += dt
	if capacity <= 0 or bag.time < 5 or bag.rate < 0.001 then return nil end
	return math.max(0, capacity - pollen) * (1 - math.exp(-bag.time / 12)) / bag.rate
end

local colors = {
	Blue = "Cool Bumble Bubble Bucko Frosty Diamond Ninja Tadpole Buoyant Cobalt",
	Red = "Rad Rascal Fire Riley Rage Demon Shy Spicy Precise Crimson",
	White = "Vector Fuzzy Gummy Digital",
}
local function hive(bees)
	local counts = { Blue = 0, Red = 0, White = 0 }
	for _, name in bees do
		local kind = name:gsub("Gifted", ""):gsub("Bee$", ""):gsub("%s", "")
		for color, choices in colors do
			if kind ~= "" and (" " .. choices .. " "):find(" " .. kind .. " ", 1, true) then counts[color] += 1 end
		end
	end
	local best, high, second = nil, 0, 0
	for color, n in counts do
		if n > high then second, high, best = high, n, color else second = math.max(second, n) end
	end
	if #bees == 0 then return nil end
	return if high >= 3 and high > second * 1.25 then best .. " Hive" else "Mixed Hive"
end

local function restore(data, now, sliders)
	if type(data) ~= "table" or data.version ~= 1 then return false end
	local function valid(x) return type(x) == "number" and x >= 0 and x < math.huge end
	local loaded, tested = {}, {}
	for key, bin in data.bins do
		if type(key) ~= "string" or not key:match("^%d+$") then continue end
		loaded[key] = {}
		for field, row in bin do
			local clean = totals()
			for k in clean do assert(valid(row[k])) clean[k] = row[k] end
			loaded[key][field] = clean
		end
	end
	for group, list in data.trials do
		tested[group] = {}
		for i, t in list do
			if i > 24 or not valid(t.last) or not valid(t.honey) or not valid(t.seconds) then continue end
			if not table.find({"Balanced","Aggressive","Precision","Blue Hive","Red Hive","White Hive","Mixed Hive"}, t.mode) then continue end
			local values = {}
			for _, k in keys do
				local slider, value = sliders[k], t.values[k]
				assert(slider and valid(value) and value >= slider.Min and value <= slider.Max)
				values[k] = value
			end
			t.values = values
			table.insert(tested[group], t)
		end
	end
	bins, trials = loaded, tested
	summary(now)
	return true
end
return {
	SessionTokens=sessionTokens,
	Token = token, Minute = minute, Summary = summary, Sample = sample, Forecast = forecast,
	Hive = hive, HiveColors = colors, Restore = restore, Keys = keys,
	Snapshot = function() return { version = 1, bins = bins, trials = trials } end,
}

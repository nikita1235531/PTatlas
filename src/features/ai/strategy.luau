-- Pure decisions shared by the scheduler and the UI.
local function field(ranked, eligible, current, allowed)
	local rates = {}
	for _, row in ranked do
		if row.data.seconds >= 120 then rates[row.name] = row.rate end
	end
	-- Only visit unmeasured fields the user explicitly selected.
	local trial
	for _, name in eligible do
		if allowed[name] and not rates[name] then
			if name == current then return current end
			trial = trial or name
		end
	end
	if trial then return trial end
	local choice, best = nil, -1
	for _, name in eligible do
		local rate = rates[name]
		if rate and rate > best then best, choice = rate, name end
	end
	if table.find(eligible, current) then
		if not choice or rates[current] and best <= rates[current]*1.05 then return current end
	end
	return choice or eligible[1]
end

local function threshold(maximum, percent, eta, boosted, preparing)
	if preparing then return math.min(maximum, 65) end
	if not eta or boosted or percent < 85 then return maximum end
	-- Start early only when the bag is about to fill. Never raise a manual limit.
	local lead = math.clamp((100-percent) * 5 / math.max(eta,0.1), 0, 10)
	return math.min(maximum, math.max(90, 100-lead))
end

local function timeLeft(tile, at)
	if not tile or type(tile.TimerStart) ~= "number" or type(tile.TimerDur) ~= "number" or tile.TimerDur <= 0 then
		return 0, 0
	end
	local seconds = math.max(0, tile.TimerStart + tile.TimerDur - at)
	return seconds, seconds / tile.TimerDur
end

local function rank(base, tile, arrival, window)
	local remaining = timeLeft(tile, arrival)
	if remaining <= window then
		-- Missing or expiring on arrival. Manual order breaks ties.
		return base - 20000
	end
	if tile and (tile.Combo or 0) >= 10 then return base + 20000 end
	return base
end

local function stalled(watch, now, fieldName, pos, moving, timeout)
	if not moving then watch.pos = nil return false end
	if watch.field ~= fieldName or not watch.pos or (pos-watch.pos).Magnitude >= 2 then
		watch.field, watch.pos, watch.since = fieldName, pos, now
		return false
	end
	if now - watch.since < timeout or now < (watch.cooldown or 0) then return false end
	watch.since, watch.cooldown = now, now + 20
	return true
end

local supplies = { "Oil", "Enzymes", "Glue", "Blue Extract", "Red Extract", "Tropical Drink" }
local function available(name, data, now, reserve, buff)
	local egg = name:gsub(" ", "")
	if not data or not data.Eggs or not data.PlayerActiveTimes then return false end
	local last = data.PlayerActiveTimes[name]
	return (data.Eggs[egg] or 0) > reserve and (not last or now-last >= 600)
		and not buff(name) and not buff("Super Smoothie")
end

return { TimeLeft = timeLeft, Field = field, Threshold = threshold, Rank = rank, Stalled = stalled, Supplies = supplies, Available = available }

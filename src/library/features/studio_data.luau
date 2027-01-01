local D = {}
function D.palette(s)
	if type(s) ~= "string" or #s > 64 then
		return
	end
	local parts = s:split("-")
	if #parts ~= 5 or parts[1] ~= "UNI1" then
		return
	end
	local result = {}
	for i = 2, 5 do
		if #parts[i] ~= 6 or not parts[i]:match("^%x+$") then
			return
		end
		table.insert(result, "#" .. parts[i]:upper())
	end
	return result
end
function D.forecast(gain, seconds, held, goal, hours)
	if seconds < 60 or gain <= 0 then
		return
	end
	local rate = gain * 3600 / seconds
	return rate, rate * hours, if goal > 0 then math.ceil(math.max(0, goal - held) * 3600 / rate) else nil
end
function D.record(list, stamp, elapsed, gain, misses)
	local row = { stamp = stamp, elapsed = math.floor(elapsed), gain = gain, misses = misses }
	if list[1] and list[1].stamp == stamp then
		list[1] = row
	else
		table.insert(list, 1, row)
	end
	while #list > 10 do
		table.remove(list)
	end
end
function D.order(raw)
	local order, seen = {}, {}
	if type(raw) == "table" then
		for _, v in ipairs(raw) do
			if type(v) == "number" and v % 1 == 0 and v >= 1 and v <= 5 and not seen[v] then
				table.insert(order, v)
				seen[v] = true
			end
		end
	end
	for i = 1, 5 do
		if not seen[i] then
			table.insert(order, i)
		end
	end
	return order
end
return D

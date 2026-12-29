-- Read the whole active list, independently of automation filters.
local function resolve(value, invoke, fallback)
	if type(value) == "function" then
		local ok, result = pcall(invoke, value)
		value = if ok then result else nil
	end
	if type(value) ~= "string" or value == "" then
		return fallback
	end
	return (value:gsub("<[^>]+>", ""))
end
local function number(n)
	return type(n) == "number" and n == n and math.abs(n) < math.huge
end
local function percent(n)
	if not n then
		return "—"
	end
	if n >= 1 then
		return "100%"
	end
	return tostring(math.min(99, math.floor(n * 100 + 0.5))) .. "%"
end
local function read(data, api, invoke)
	if type(data) ~= "table" or type(data.Quests) ~= "table" or type(data.Quests.Active) ~= "table" then
		return nil
	end
	local rows = {}
	for _, active in data.Quests.Active do
		if type(active) ~= "table" then
			continue
		end
		local name = active.Name
		if type(name) ~= "string" then
			continue
		end
		local def = (api.QuestData or {})[name]
		if type(def) ~= "table" then
			def = {}
		end
		local row = {
			id = name,
			title = resolve(def.DisplayName, invoke, name),
			npc = if type(def.NPC) == "string" then def.NPC else "",
			goals = {},
			done = 0,
		}
		table.insert(rows, row)
		local tasks = def.Tasks
		if not tasks then
			continue
		end
		local ok, result = pcall(api.QuestProgress, tasks, data, active.StartValues, def.Name or name)
		local progress = if ok and type(result) == "table" then result else {}
		if type(tasks) == "function" then
			local success, list = pcall(invoke, tasks, true)
			tasks = if success then list else nil
		end
		if type(tasks) ~= "table" then
			continue
		end
		local sum, known = 0, 0
		for i, goal in tasks do
			if type(goal) ~= "table" then
				goal = {}
			end
			local values = if type(progress[i]) == "table" then progress[i] else {}
			local fraction, current, total = values[1], values[2], values[3]
			local counts = number(current) and number(total) and total > 0
			if not number(fraction) then
				fraction = if counts then current / total else nil
			end
			if fraction then
				fraction = math.clamp(fraction, 0, 1)
				sum += fraction
				known += 1
				if fraction == 1 then
					row.done += 1
				end
			end
			table.insert(row.goals, {
				title = resolve(
					goal.Description,
					invoke,
					if type(goal.Type) == "string" then goal.Type else tostring(i)
				),
				fraction = fraction,
				current = if counts then current else nil,
				total = if counts then total else nil,
			})
		end
		if known > 0 and known == #row.goals then
			row.fraction = if row.done == known then 1 else math.min(0.999999, sum / known)
		end
	end
	table.sort(rows, function(a, b)
		if a.npc == b.npc then
			return a.id < b.id
		end
		return a.npc < b.npc
	end)
	return rows
end
return { Read = read, Percent = percent }

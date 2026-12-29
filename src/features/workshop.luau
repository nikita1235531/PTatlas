local function available(cfg, eggs, id)
	for name, locked in cfg.locked_materials or {} do
		if locked and (name:gsub(" ", "") == id or name == "Basic Egg" and id == "Basic") then
			return 0
		end
	end
	local keep = math.max(cfg.supply_reserve or 0, if id == "Basic" then cfg.egg_reserve or 0 else 0)
	return math.max(0, (eggs[id] or 0) - keep)
end
local function queue(cfg)
	local jobs = {}
	for i = 1, 2 do
		local name = cfg["recipe_" .. i]
		if name and name ~= "None" then
			table.insert(jobs, { Recipe = name:gsub(" ", ""), Count = cfg["quantity_" .. i] })
		end
	end
	return jobs
end
local function canCraft(cfg, eggs, ingredients, count)
	local used = {}
	for _, item in ingredients do
		if item.Category ~= "Eggs" or item.Amount <= 0 then
			return false
		end
		local key = item.Type
		used[key] = (used[key] or 0) + item.Amount * count
		if used[key] > available(cfg, eggs, key) then
			return false
		end
	end
	return next(used) ~= nil
end
local function feed(job, bee, rarity, gifted, equipped)
	if job.left <= 0 then
		return nil, "Limit reached"
	end
	if job.mode == "Level" then
		if (bee.Lvl or 1) >= job.level then
			return nil, "Target reached"
		end
		return "Treat"
	end
	if bee.Mutas and next(bee.Mutas) then
		return nil, "Mutation present"
	end
	if job.mode == "Mutation" then
		return "Bitterberry"
	end
	if gifted or equipped or not rarity or rarity == "Mythic" or rarity == "Event" then
		return nil, "Protected bee"
	end
	if job.mode == "Gifted Basic" then
		return if bee.Type == "Basic" then "RoyalJelly" else "Basic"
	end
	if job.mode == "Royal Jelly" and job.target and bee.Type ~= job.target then
		return "RoyalJelly"
	end
	return nil, "Target reached"
end
local function gear(data)
	local rows = {}
	local function add(file, where)
		if type(file) == "table" and file.T then
			local q = if type(file.Q) == "number" then string.format(" %.2f/5", file.Q * 5) else ""
			table.insert(rows, where .. " · " .. tostring(file.T) .. q)
		end
	end
	for _, entry in (data.Beequips or {}).Case or {} do
		add(entry.File, "Case")
	end
	for _, name in { "Storage", "Permanents" } do
		for _, file in (data.Beequips or {})[name] or {} do
			add(file, name)
		end
	end
	for x, col in data.Honeycomb or {} do
		for y, bee in col do
			if type(bee) == "table" then
				for _, file in bee.Equips or {} do
					add(file, x .. y)
				end
			end
		end
	end
	table.sort(rows)
	return table.concat(rows, "\n")
end
return { Available = available, Queue = queue, CanCraft = canCraft, Feed = feed, Gear = gear }

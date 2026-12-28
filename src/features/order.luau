-- Only collection tasks trade slots. Safety, movement and conversion keep theirs.
local names = {
	combo = "Combo Coconuts", showers = "Showers", precise = "Precise",
	dupedsmiley = "Duped Smiley", dupedbear = "Duped Bear", petals = "Petals",
	dupedtokens = "Duped Tokens", coconuts = "Coconuts", lobs = "Lobs",
	prioritytoken = "Priority Tokens", clouds = "Clouds", blooms = "Blooms",
	fuzzbombs = "Fuzz Bombs", bubbles = "Bubbles", flames = "Fires",
	token = "Other Tokens", leaves = "Leaves",
}
local defaults = { "combo", "showers", "precise", "dupedsmiley", "dupedbear", "petals",
	"dupedtokens", "coconuts", "lobs", "prioritytoken", "clouds", "blooms",
	"fuzzbombs", "bubbles", "flames", "token", "leaves" }
local function sorted(order, allowed, fallback)
	local list, seen = {}, {}
	for _, source in { string.split(order or "", "|"), fallback } do
		for _, name in source do
			if allowed[name] and not seen[name] then
				seen[name] = true
				table.insert(list, name)
			end
		end
	end
	return list
end
local function farm(order)
	return sorted(order, names, defaults)
end
local function tokens(cfg)
	local fallback = {}
	for name, selected in cfg.priority_tokens do
		if selected then table.insert(fallback, name) end
	end
	table.sort(fallback)
	return sorted(cfg.token_order, cfg.priority_tokens, fallback)
end
local function visible(cfg, key)
	if key == "prioritytoken" or key == "token" then return true end
	if key == "dupedsmiley" then return cfg.smiley end
	if key == "dupedbear" or key == "dupedtokens" then return cfg.duped_tokens or cfg.quest_duped_tokens end
	if key == "flames" and cfg.ai_enabled and cfg.ai_flame > 0 then return true end
	if key == "bubbles" and (cfg.pop_star or cfg.ai_enabled and cfg.ai_bubble > 0) then return true end
	return cfg[key]
end

local function apply(manager, order)
	local slots, priorities, tasks = {}, {}, {}
	for i, entry in manager.Fallback do
		if names[entry.Name] or entry.Name == "tokenlink" then
			table.insert(slots, i)
			table.insert(priorities, entry.Priority)
			tasks[entry.Name] = entry
		end
	end
	local index = 0
	local function place(key)
		local entry = tasks[key]
		if not entry then return end
		index += 1
		entry.Priority = priorities[index]
		manager.Priorities[key] = entry.Priority
		manager.Fallback[slots[index]] = entry
	end
	for _, key in farm(order) do
		if key == "prioritytoken" then place("tokenlink") end
		place(key)
	end
end
return { Names = names, Tokens = tokens, Farm = farm, Visible = visible, Apply = apply }

-- Share the token names and icon IDs already shipped with the two selectors.
const names: { [string]: string } = {}
const choices: { { Name: string, Icon: string } } = {}

const function add(name: string, icon: string)
	const id = icon:match("%d+")
	-- One rank per unique icon.
	if not id or names[id] then
		return
	end
	names[id] = name
	table.insert(choices, { Name = name, Icon = "rbxassetid://" .. id })
end

for _, token in require("@s/utils/constants/duped_tokens") do
	add(token.Name, token.Icon)
end
for _, token in require("@s/utils/constants/lobs") do
	add(token.Name, token.Icon)
end
-- Atlas BSS 3830876 rare drops (Chris12089, AGPL-3.0-only).
const always = require("@s/utils/constants/always_tokens")
for name, icon in always do add(name, icon) end
add("Dark Heat", "4097473201")
-- All bear icons share one priority. Keep individual names for map labels and search.
const bears = require("@s/utils/constants/bear_morph")
const group = "Bear Morph"
const variants: { [string]: string } = {}
const aliases: { [string]: boolean } = { [group] = true }
add(group, assert(bears["Brown Bear Morph"]))
for name, icon in bears do
	const id = icon:match("%d+")
	if id then
		names[id], variants[id] = group, name
		aliases[name], aliases["#" .. id] = true, true
	end
end
for name, icon in {
	["Token Link"] = "1629547638", Smiley = "5877939956", Ticket = "1674871631",
	["Sunflower Seed"] = "1952682401",
	Pineapple = "1952796032", ["Royal Jelly"] = "1471882621", Gumdrops = "1838129169",
	["Moon Charm"] = "2306224708", ["Bitterberry"] = "4483236276", ["Neonberry"] = "4483267595",
	["Field Dice"] = "2863468407", ["Star Jelly"] = "2319943273",
	["Magic Bean"] = "2529092020", ["Impale"] = "2319083910",
	["Red Extract"] = "2495935291", ["Blue Extract"] = "2495936060", ["Oil"] = "2545746569",
	["Glue"] = "2504978518", ["Glitter"] = "2542899798", ["Coconut"] = "3012679515",
	["Tropical Drink"] = "3835877932", ["Purple Potion"] = "4935580111",
	["Star Treat"] = "2028603146",
} do
	add(name, icon)
end
-- Add missing upstream choices after Universe names, preserving saved ranks.
local imported = {}
for _, token in require("@s/utils/constants/priority_items") do
	add(token.Name, token.Icon)
	local canonical = names[token.Icon]
	if canonical then
		imported["#" .. token.Icon] = canonical
		if canonical ~= token.Name then imported[token.Name] = canonical end
	end
end
local function discover(icon: string): string?
	local id = icon:match("%d+")
	if not id then return nil end
	if not names[id] and #choices < 512 then add("#" .. id, id) end
	return names[id]
end
table.sort(choices, function(a, b)
	return a.Name < b.Name
end)

-- Merge only enabled variants, keeping the earliest selected rank in old profiles.
const function migrate(profile)
	const selected = profile.priority_tokens
	if type(selected) ~= "table" then return end
	local enabled, ranked = false, false
	local renamed = table.clone(imported)
	for old, canonical in imported do
		if selected[old] == true then selected[canonical] = true end
		selected[old] = nil
	end
	for name, icon in always do
		local old = "#" .. (icon:match("%d+") or "")
		if selected[old] then selected[name] = true end
		selected[old] = nil
		renamed[old] = name
	end
	if type(profile.token_order) == "string" then
		local order = {}
		for _, name in string.split(profile.token_order, "|") do
			if not aliases[name] then
				table.insert(order, renamed[name] or name)
			elseif selected[name] == true and not ranked then
				table.insert(order, group)
				ranked = true
			end
		end
		profile.token_order = table.concat(order, "|")
	end
	for name in aliases do
		if selected[name] == true then enabled = true end
		selected[name] = nil
	end
	if enabled then selected[group] = true end
end

return {
	Choices = choices,
	Always = always,
	Discover = discover,
	Migrate = migrate,
	Variant = function(icon: string): string?
		const id = icon:match("%d+")
		return if id then variants[id] else nil
	end,
	Matches = function(name: string, query: string): boolean
		if name:lower():find(query, 1, true) then return true end
		if name == group then
			for alias in aliases do
				if alias:lower():find(query, 1, true) then return true end
			end
			return query ~= "" and ("морфы медведей"):find(query, 1, true) ~= nil
		end
		return false
	end,
	Identify = function(icon: string): string?
		const id = icon:match("%d+")
		return if id then names[id] else nil
	end,
}

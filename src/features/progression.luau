-- Adapted from Kaitun Farm Atlas 86a8bb4 under AGPL-3.0. See THIRD_PARTY.md.
local order = {
	{ "Scissors", "BasicShop", "Collector" },
	{ "Port-O-Hive", "ProShop", "Accessory" },
	{ "Yellow Belt", "BasicShop", "Accessory" },
	{ "Yellow Boots", "BasicShop", "Accessory" },
	{ "Beekeeper's Mask", "Mountaintop", "Accessory" },
	{ "Propeller Hat", "ProShop", "Accessory" },
	{ "Bubble Wand", "BlueHQ", "Collector" },
	{ "Porcelain Dipper", "Mountaintop", "Collector" },
	{ "Bubble Mask", "BlueHQ", "Accessory" },
	{ "Cobalt Guard", "BlueHQ", "Accessory" },
	{ "Crimson Guard", "RedHQ", "Accessory" },
	{ "Diamond Mask", "DiamondMaskShop", "Accessory" },
	{ "Petal Belt", "Petal Shop", "Accessory" },
	{ "Petal Wand", "Petal Shop", "Collector" },
	{ "Coconut Canister", "CoconutShop", "Accessory" },
	{ "Coconut Clogs", "CoconutShop", "Accessory" },
	{ "Gummy Mask", "GummyBearShop", "Accessory" },
	{ "Tide Popper", "BlueHQ", "Collector" },
}
local names = {}
for _, item in order do
	table.insert(names, item[1])
end
local function plan(n)
	if n >= 45 then
		return if n >= 50 then 5 else 4, "Coconut Field"
	end
	if n >= 40 then
		return 3, "Coconut Field"
	end
	if n >= 25 then
		return 2, if n >= 35 then "Coconut Field" else "Mountain Top Field"
	end
	return 1, if n >= 15 then "Pine Tree Forest" elseif n >= 5 then "Bamboo Field" else "Blue Flower Field"
end
local function owns(data, name)
	for _, key in { "Accessories", "Collectors" } do
		for k, v in data[key] or {} do
			if v == name or k == name and v then
				return true
			end
		end
	end
	return false
end
local function find(data, chosen)
	for _, item in order do
		if chosen[item[1]] and not owns(data, item[1]) then
			return item
		end
	end
end
local function affordable(price, honey, remaining, requirements)
	if
		not price
		or price.Category ~= "Honey"
		or type(price.Amount) ~= "number"
		or price.Amount <= 0
		or price.Amount > math.min(honey, remaining)
	then
		return false
	end
	for _, req in requirements or {} do
		if req.Type ~= "Discover Bee Types" and req.Type ~= "Discover Gifted Types" and req.Type ~= "Have Bees" then
			return false
		end
	end
	return true
end
return { Plan = plan, Names = names, Find = find, Owns = owns, Affordable = affordable }

local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local function load(path, mods)
	local fn = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(
		fn,
		setmetatable({
			Vector3 = V,
			require = function(k)
				return assert(mods[k], k)
			end,
		}, { __index = getfenv() })
	)
	return fn()
end
local drill = load("features/boss_drill")
local battle = load("features/battle")
local count = 0
for key, profile in battle.Orbits do
	local passed, gap = drill(battle, key, profile.default, 24)
	assert(passed == 8 and gap >= profile.min, key)
	count += 1
end
assert(count >= 10)
local route = load("features/ai/route")
local options = {}
for i, x in { 10, 9, 14 } do
	options[i] = { Id = i, Pos = V.new(x, 0, 0), Cost = i == 1 and 0 or 100, Distance = x, Expires = 100 }
end
local function nextId(cost)
	return route(options, 2, 20, 0, 0.1, nil, false, nil, cost, V.zero)[2].Id
end
assert(nextId(0) == 2 and nextId(6) == 3)
options[2].Expires = 1
assert(nextId(6) == 2)
local items = {}
local function add(x, pollen, left)
	local model = {
		Pollen = pollen,
		Capacity = 100,
		TimeLeft = left,
		GetAttribute = function(self, k)
			return self[k]
		end,
		FindFirstChild = function() end,
	}
	items[model] = { Seen = os.clock(), Body = { Position = V.new(x, 25, 0), Size = V.new(6, 6, 6) } }
	return model
end
local old = add(-10, 100, 1)
local fresh = add(13, 20, 60)
local pick = load("features/ai/balloon", {
	["@s/state"] = { Root = { Position = V.zero }, FieldSize = V.new(100, 0, 100), FieldPosition = V.zero },
	["@s/core/config"] = { State = { smart_shadow = true, balloon_overlap = true } },
	["@s/listeners/state"] = { Items = { Balloon = items } },
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
})
assert(pick({}).X == 13)
items[fresh] = nil
assert(pick({}).X == -10)
items[old] = nil
assert(not pick({}))
local timers = load("features/dispenser_times")
local folder = {
	FindFirstChild = function(_, name)
		if name == "Honey Dispenser" then
			return {
				FindFirstChild = function(_, k)
					if k == "Cooldown" then
						return { Value = 30 }
					end
				end,
			}
		end
	end,
}
local data = { ToyTimes = { ["Honey Dispenser"] = 90 } }
assert(timers(folder, data, 100, 0, tostring, "ready"):find("Honey  ·  20"))
assert(timers(folder, data, 130, 0, tostring, "ready"):find("Honey  ·  ready"))
print(count, "boss profiles, routing, balloon fallback and cooldowns passed")

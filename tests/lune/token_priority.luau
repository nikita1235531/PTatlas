-- Run from project root with lune run tests/lune/token_priority.luau
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local config = { priority_tokens = {}, route_tween = true, route_tween_speed = 90 }
local field = { TokenLink = {}, TreatToken = {}, Token = {}, BuffToken = {}, PriorityToken = {}, PriorityTokenLoot = {} }
local records = {}
local chosen, selectToken
local modules = {
	["@s/utils/constants/priority_items"] = require("../../src/utils/constants/priority_items"),
	["@s/utils/constants/always_tokens"] = require("../../src/utils/constants/always_tokens"),
	["@s/features/ai/strategy"] = require("../../src/features/ai/strategy"),
	["@s/utils/constants/bear_morph"] = require("../../src/utils/constants/bear_morph"),
	["@s/types"] = {},
	["@s/core/config"] = { State = config },
	["@s/core/manager"] = {
		EnabledTasks = {},
		Add = function(name, callback)
			assert(name == "prioritytoken")
			selectToken = callback
		end,
	},
	["@s/state"] = { FieldName = "Test", Root = { Position = r.Vector3.zero }, Humanoid = { WalkSpeed = 20 } },
	["@s/listeners/state"] = { Items = { Field = { Test = field }, TokensIdMap = records } },
	["@s/movement/token_walk"] = {
		Reachable = function(record, distance, speed, now)
			assert(speed == 20)
			return record and record.End > now + distance / speed
		end,
		Collect = function(_, _, source, id)
			assert(source[id])
			chosen = id
		end,
	},
	["@s/tasks/farm/check_range"] = function()
		return true
	end,
	["@s/utils/hit"] = function()
		return false
	end,
	["@s/remotes"] = {
		GetBuffTile = function()
			return { TimerDur = 40, TimerStart = 0 }
		end,
	},
	["@s/utils/constants/duped_tokens"] = require("../../src/utils/constants/duped_tokens"),
	["@s/utils/constants/lobs"] = require("../../src/utils/constants/lobs"),
}
local function loadModule(path)
	local run = assert(loadstring(fs.readFile(path)))
	setfenv(
		run,
		setmetatable({
			require = function(id)
				return assert(modules[id], id)
			end,
			workspace = {
				GetServerTimeNow = function()
					return 0
				end,
			},
		}, { __index = getfenv() })
	)
	return run()
end
local catalog = loadModule("src/utils/constants/priority_tokens.luau")
for _,item in modules["@s/utils/constants/priority_items"] do assert(catalog.Identify(item.Icon), item.Name) end
print("Built-in tokens", #catalog.Choices)
local bears = modules["@s/utils/constants/bear_morph"]
local variants = 0
for name, icon in bears do
	variants += 1
	assert(catalog.Identify(icon) == "Bear Morph" and catalog.Discover(icon) == "Bear Morph")
	assert(catalog.Variant(icon) == name and catalog.Matches("Bear Morph", name:lower()))
end
assert(variants == 7 and #catalog.Choices + variants - 1 >= 61)
assert(catalog.Matches("Bear Morph", "морф") and not catalog.Matches("Focus", "panda"))
assert(catalog.Discover("rbxassetid://9876543210") == "#9876543210")
local seen = {}
for _, entry in catalog.Choices do
	assert(not seen[entry.Name] and catalog.Identify(entry.Icon) == entry.Name)
	seen[entry.Name] = true
end
assert(catalog.Identify("http://www.roblox.com/asset/?id=253828517") == "Melody")
assert(catalog.Identify("rbxassetid://1472135114") == "Honey Gift" and not catalog.Identify("unknown"))
assert(seen["Bear Morph"])
for name in bears do assert(not seen[name]) end
local profile = {
	priority_tokens = { ["Panda Bear Morph"]=true, ["Polar Bear Morph"]=true, Focus=true, Inspire=true },
	token_order = "Black Bear Morph|Focus|Panda Bear Morph|Inspire|Polar Bear Morph",
}
catalog.Migrate(profile)
catalog.Migrate(profile)
assert(profile.token_order == "Focus|Bear Morph|Inspire")
assert(profile.priority_tokens["Bear Morph"] and profile.priority_tokens.Focus and profile.priority_tokens.Inspire)
for name in bears do assert(profile.priority_tokens[name] == nil) end
local old = {priority_tokens={["#1472425802"]=true}}
catalog.Migrate(old)
assert(old.priority_tokens["Bear Morph"] and not old.priority_tokens["#1472425802"])

loadModule("src/tasks/farm/tokens/26.prioritytoken.luau")
field.Token[1] = r.Vector3.new(4, 0, 0)
field.BuffToken[2] = { Pos = r.Vector3.new(2, 0, 0), Name = "Focus" }
records[1] = { PriorityName = "Inspire", End = math.huge }
records[2] = { PriorityName = "Focus", End = math.huge }
local function expect(id, loot)
	chosen = nil
	selectToken({}, loot)
	assert(chosen == id, `expected {id}, got {chosen}`)
end
expect(nil)
config.priority_tokens = { ["Bear Morph"] = true }
for _, icon in bears do
	field.Token[5] = r.Vector3.new(7, 0, 0)
	records[5] = { PriorityName = catalog.Discover(icon), End = math.huge }
	expect(5)
end
config.priority_tokens = {}
expect(nil)
field.Token[5], records[5] = nil, nil
config.priority_tokens = { Inspire = true }
expect(1)
config.priority_tokens.Focus = true
expect(2)
expect(2, true)
field.TokenLink[4] = r.Vector3.new(1,0,0)
records[4] = { PriorityName = "Token Link", End = math.huge }
config.priority_tokens["Token Link"] = true
config.token_order = "Token Link|Inspire|Focus"
expect(4)
config.token_order = "Inspire|Focus|Token Link"
expect(1)
config.ai_enabled,config.smart_priority,config.ai_refresh=true,true,4
modules["@s/remotes"].GetBuffTile=function() return {TimerDur=40,TimerStart=-39} end
loadModule("src/tasks/farm/tokens/26.prioritytoken.luau")
expect(2)
expect(1,true)
config.smart_priority=false
modules["@s/remotes"].GetBuffTile=function() return {TimerDur=40,TimerStart=0} end
loadModule("src/tasks/farm/tokens/26.prioritytoken.luau")
field.TokenLink[4] = nil
config.token_order = "Focus|Inspire"
expect(2)
records[2].End = 0
expect(1)
field.Token[1] = r.Vector3.new(4, 12, 0)
expect(nil)
config.priority_tokens = {}
records[3] = { End = math.huge }
field.PriorityTokenLoot[3] = r.Vector3.new(6, 0, 0)
expect(3)
print("Token priority checks passed")
local total=0
for name,icon in catalog.Always do
	assert(catalog.Discover(icon)==name)
	total+=1
end
assert(total==8)
records[8]={End=math.huge,Rare=true,PriorityName="Mythic Egg"}
field.PriorityTokenLoot[8]=r.Vector3.new(12,0,0)
expect(8)
expect(8,true)
records[8].End=0
expect(3)
local legacy={priority_tokens={["#4520739302"]=true},token_order="Focus|#4520739302"}
catalog.Migrate(legacy)
assert(legacy.priority_tokens["Mythic Egg"] and not legacy.priority_tokens["#4520739302"])
assert(legacy.token_order=="Focus|Mythic Egg")

local imported={priority_tokens={["Smile Token"]=true,["#8054996680"]=true},token_order="Smile Token|#8054996680"}
catalog.Migrate(imported)
assert(imported.priority_tokens[catalog.Identify("5877939956")] and imported.priority_tokens["Smooth Dice"])
assert(imported.token_order==catalog.Identify("5877939956").."|Smooth Dice")
local screenshot = {
 ["1442764904"]="Buzz Bomb+", ["15460484620"]="Blowing Leaf (Sticker)", ["1671281844"]="Scratch",
 ["1753904608"]="Tabby Love", ["2305425690"]="Puppy Love", ["2319100769"]="Fetch",
 ["2863122826"]="Micro-Converter", ["3080529618"]="Jelly Bean", ["3080740120"]="Jelly Beans",
 ["6077147370"]="Warm Scarf", ["6077155760"]="Snowglobe", ["6077287882"]="Beesmas Top",
 ["8277778300"]="Soft Wax", ["8277901755"]="Honeysuckle",
}
for id,expected in screenshot do
 assert(catalog.Discover("rbxassetid://"..id)==expected)
 local old={priority_tokens={["#"..id]=true},token_order="#"..id}
 catalog.Migrate(old)
 assert(old.priority_tokens[expected] and old.token_order==expected)
end

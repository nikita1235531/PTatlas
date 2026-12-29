local fs = require("@lune/fs")
local serde = require("@lune/serde")
local files, modules = {}, {
	["@s/core/storage"] = {Folder = "test"},
	["@s/types"] = {},
	["@s/state"] = {ActiveConfig = "one"},
	["@s/utils/autoload"] = {},
	["@s/utils/constants/priority_tokens"] = {Migrate = function() end},
	["@s/movement/field"] = {FieldNames = {}},
	["@s/services"] = {HttpService = {
		JSONEncode = function(_, data) return serde.encode("json", data) end,
		JSONDecode = function(_, data) return serde.decode("json", data) end,
	}},
}
local function load(path)
	local fn = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(fn, setmetatable({
		require = function(id) return assert(modules[id],id) end,
		task = {delay=function(_,cb) return cb end, cancel=function() end, spawn=function(cb,...) cb(...) end},
		isfolder = function() return true end,
		isfile = function(path) return files[path] ~= nil end,
		writefile = function(path, bytes) files[path] = bytes end,
		readfile = function(path) return files[path] end,
	}, {__index=getfenv()}))
	return fn()
end
local config = load("core/config")
modules["@s/core/config"] = config
local profiles = load("utils/config")
local items = {}
for key in fs.readFile("src/core/config.types.luau"):gsub('[[]"%s*([%w_+]+)"%]', "%1"):gmatch("\n%s*([%w_+]+): boolean,") do
	table.insert(items, {Kind="switch", ID=key, Default=false})
end
assert(#items > 400)
table.insert(items,{Kind="dropdown", ID="priority_tokens", Default={}})
table.insert(items,{Kind="dropdown", ID="theme", Default="Standard", Values={"Standard","Blue","Red","Gummy","Ultra Black","Custom"}})
config.GenerateDefaults({{Children={{Children=items}}}})
local updates = 0
for _, item in items do
	if item.Kind ~= "switch" then continue end
	config.GetEvents(item.ID).Update = function() updates += 1 end
	assert(config.Set(item.ID,true))
	assert(not config.Set(item.ID,true))
end
config.Set("theme","Gummy")
assert(config.SaveConfig(true))
assert(profiles.ImportJSON("{}","two"))
assert(config.State.theme == "Standard")
assert(profiles.LoadConfig("one"))
assert(config.State.theme == "Gummy")
assert(not profiles.ImportJSON("{"))
for _, item in items do
	if item.Kind == "switch" then assert(config.State[item.ID] == true,item.ID) end
end
assert(updates == 3*(#items-2))
assert(profiles.ImportJSON('{"planters_nectar_harvest_at_percentage":true}',"atlas"))
assert(config.State.planters_nectar_harvest_atpercentage)
assert(profiles.ImportJSON('{"planters_nectar_harvest_at_percentage":true,"planters_nectar_harvest_atpercentage":false}',"both"))
assert(not config.State.planters_nectar_harvest_atpercentage)
print(#items-2,"boolean config keys, update events and profile roundtrip passed")
config.GenerateDefaults({{Children={{Children={
 {Kind="dropdown",ID="test_mode",Default="Level",Values={"Level","Mutation"}},
 {Kind="dropdown",ID="test_dynamic",Default="A",Values={"A"},Options={Values=function()return {"B"} end}},
}}}}})
local changed=0
config.OnChange("profile_changing",function()changed+=1 end)
assert(profiles.ImportJSON('{"test_mode":"Mutation","test_dynamic":"B"}'))
assert(config.State.test_mode=="Mutation" and config.State.test_dynamic=="B")
assert(not profiles.ImportJSON("[]"))
assert(config.State.test_mode=="Mutation" and changed==1)
assert(profiles.ImportJSON('{"test_mode":"unknown"}'))
assert(config.State.test_mode=="Level" and changed==2)
assert(profiles.ImportJSON('{"theme":"Dark"}'))
assert(config.State.theme=="Red")
assert(profiles.ImportJSON('{"theme":"Red"}'))
assert(config.State.theme=="Red")
assert(profiles.ImportJSON('{"theme":"Custom"}') and config.State.theme=="Custom")

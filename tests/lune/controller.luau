local fs = require("@lune/fs")
local serde = require("@lune/serde")
local V = require("@lune/roblox").Vector3
local disk, labels, events = {}, {}, {}
local function slot(name)
	local code = assert(loadstring(fs.readFile("src/core/storage.luau")))
	setfenv(code, setmetatable({ getgenv = function() return { PTatlasInstance = name } end }, {__index=getfenv()}))
	return code()
end
assert(slot("A").Folder ~= slot("B").Folder and slot("../").Folder == "atlas")
local services = {
	HttpService = {
		JSONEncode = function(_, value) return serde.encode("json", value) end,
		JSONDecode = function(_, text) return serde.decode("json", text) end,
	},
	LocalPlayer = { UserId = 71, CoreStats = { Pollen = {Value=1}, Capacity = {Value=100} } },
}
local cell = { FindFirstChild = function() return {Value="SpicyBee", IsA=function() return true end} end }
local cells = { GetChildren = function() return {cell,cell,cell} end }
services.LocalPlayer.FindFirstChild = function() return {Value={FindFirstChild=function() return cells end}} end
local modules = {
	["@s/types"] = {}, ["@s/state"] = {}, ["@s/services"] = services, ["@s/core/storage"] = slot("A"),
	["@s/remotes"] = { GetBuffInfo = function(k) return if k=="A Boost" then 55 else nil end },
	["@s/library/preferences"] = { Text = function(k) return k end },
}
local function load(path)
	local run = assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(run, setmetatable({
		require=function(key) return assert(modules[key],key) end,
		Vector3=V, isfile=function(p) return disk[p]~=nil end, isfolder=function() return true end,
		writefile=function(p,s) disk[p]=s end, readfile=function(p) return disk[p] end,
		task={delay=function() end},
	}, {__index=getfenv()}))
	local result = run()
	modules["@s/"..path] = result
	return result
end
load("ui_schema/builder")
load("utils/format")
local config = load("core/config")
config.GenerateDefaults({load("ui_schema/12.ai")})
load("features/ai/presets")(config)
config.Set("ai_enabled",true)
config.State.smart_hive = true
config.State.autofarm = true
config.GetUpdateEvent = function(k) return function(value) labels[k]=value end end
local function start()
	local history = load("features/ai/analytics")
	local session = load("features/ai/session")
	local controller = load("features/ai/controller")
	controller.Start({Destroying={Once=function(_,fn) table.insert(events,fn) end}})
	return history, session, controller
end
local a, s, c = start()
services.LocalPlayer.GetNetworkPing = function() return 0.18 end
c.Tick(1,"A",1,0,false)
assert(s.Performance.Ping==0.18 and labels.pickup_latency:find("412",1,true))
assert(config.State.ai_mode=="Red Hive" and s.Stats.Boost=="A")
s.Sample("A",V.zero, 60,10,os.clock(),120)
c.Tick(10,"A",1,30,true)
assert(labels.report_fields:find("1.8k", 1, true))
for _, fn in events do fn() end
assert(disk["atlas_A/_farm_71.json"] and not disk["atlas_B/_farm_71.json"])
local restored, session, controller = start()
assert(restored.Summary(os.time()).honey==30)
assert(#session.Heat("A",os.clock(),config.State)==1)
controller.Tick(30, nil, 1, 0,false)
assert(session.Stats.Boost==nil)
print("Controller integration, emulated slots, persistence and boost transitions passed")

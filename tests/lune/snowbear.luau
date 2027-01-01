local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local module = assert(loadstring(fs.readFile("src/features/battle.luau")))
setfenv(module, setmetatable({Vector3 = V}, {__index = getfenv()}))
local battle = module()
local zone = {Position = V.zero, Size = V.new(110, 1, 100)}
local start = V.new(26, 0, 0)
local shots = {}
local items = {Snowballs = shots, Avoid = {}, CrabCoconut = {}}
local function route(speed, now, key, open)
	return battle.Dodge(start, V.zero, V.zero, zone, key or "snowbear", items, now, speed, 1, nil, false, open)
end
local throw = battle.TrackSnowball
throw(shots, nil, 1)
throw(shots, {Start = V.zero, End = "bad"}, 1)
throw(shots, {Start = V.zero, End = V.zero, Scale = 0/0}, 1)
assert(#shots == 0)
for _, speed in {24, 55} do
	local normal = route(speed, 1)
	local windy = route(speed, 1, "windy")
	throw(shots, {Start = V.zero, End = normal, Scale = 2}, 1)
	assert(#shots == 1 and shots[1].size == 1.2)
	assert(math.abs(shots[1].impact - (1 + (normal.Magnitude ^ 0.7 / 10 + 0.2) * 0.95)) < 0.0001)
	assert(route(speed, 1, "windy") == windy)
	local safe = route(speed, 1)
	assert((safe - normal).Magnitude > 21 and battle.SafeEntry(start, safe, V.zero, "snowbear"))
	local blocked = route(speed, 1, nil, function(_, delta) return delta.Z >= 0 end)
	assert(blocked and blocked.Z >= 0)
	throw(shots, {Start = V.zero, End = safe}, 1)
	local both = route(speed, 1)
	assert(#shots == 2 and both ~= safe and both ~= normal)
	assert(route(speed, 5) == normal and #shots == 0)
end
for i = 1, 30 do throw(shots, {Start = V.zero, End = start}, 10) end
assert(#shots == 24)
table.clear(shots)
local handler, rendered = nil, 0
local cfg = {snowbear = true, hide_particles = true}
local mods = {
	["@s/features/battle"] = battle, ["@s/core/config"] = {State = cfg},
	["@s/listeners/state"] = {List = {}, Items = items},
	["@s/remotes"] = {Events = {LocalFX = {}}},
}
local listener = assert(loadstring(fs.readFile("src/listeners/functions/particles.luau")))
setfenv(listener, setmetatable({
	require = function(id) return mods[id] or {} end,
	workspace = {}, os = {clock = function() return 12 end},
	getconnections = function() return {{Function = function() rendered += 1 end}} end,
	newcclosure = function(fn) return fn end,
	hookfunction = function(fn, replacement) handler = replacement return fn end,
}, {__index = getfenv()}))
listener()
local data = {Start = V.zero, End = start}
handler("SnowballThrow", data)
assert(#shots == 1 and shots[1].start == 12 and rendered == 0)
cfg.hide_particles = false
handler("SnowballThrow", data)
assert(#shots == 2 and rendered == 1)
cfg.snowbear = false
handler("SnowballThrow", data)
assert(#shots == 2 and rendered == 2)
print("Snowbear forecast, particle listener and route checks passed")

items.Bubble={}
local interrupted=0
local state={Task2={Name="flower"},FieldName="Rose",Context={},FarmArea={field="Rose",center=V.zero,size=V.new(16,0,16)}}
mods["@s/state"]=state
mods["@s/core/manager"]={EnabledTasks={},CancelTask2=function() interrupted+=1 end}
mods["@s/movement/field"]={Find=function(p) return if p.Z>40 then "Pine" else "Rose" end}
mods["@s/features/atlas/inside"]=require("../../src/features/atlas/inside")
mods["@s/tasks/farm/check_range"]=require("../../src/tasks/farm/check_range")
mods["@s/features/ai/session"]={Stats={BlueBubbles=true}}
mods["@s/features/ai/under"]=function(p) return p.X<5 end
listener()
local function bubble(id,x,z)
	handler("Bubble",{ID=id,Pos=V.new(x,0,z)})
	assert(items.Bubble[id])
end
cfg.face_bubbles=true
bubble(1,2,1)
cfg.bubbles=true
bubble(2,2,50)
bubble(3,10,0)
assert(interrupted==0)
bubble(4,4,0)
assert(interrupted==1)
state.Context.BalloonFarm=true
bubble(5,6,0)
assert(interrupted==1)
bubble(6,4,0)
assert(interrupted==2)
state.Task2.Name="prioritytoken"
bubble(7,4,0)
assert(interrupted==2)
print("Idle movement only interrupted by eligible local bubbles")

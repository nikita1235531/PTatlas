local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local session = require("../../src/features/ai/session")
local route = require("../../src/features/ai/route")
local monitor = require("../../src/features/ai/monitor")
local cfg =
	{ balloon_overlap = true, ai_adapt = true, ai_honey = false, ai_miss = 1, ai_samples = 2, ai_yield = 4, ai_window = 120 }
local a, b, c = V.zero, V.new(20, 0, 0), V.new(40, 0, 0)
local candidates = {}
for i = 1, 12 do
	candidates[i] = { Id = i, Pos = V.new(i, 0, 0), Cost = i, Distance = i, Expires = 100 }
end
local plan = route(candidates, 10, 20, 0, 0.1, nil, true)
assert(#plan == 10 and plan[10].Id == 10)
candidates[4].Expires = 0.1
plan = route(candidates, 10, 20, 0, 0.1, nil, true)
assert(#plan == 10)
for _, p in plan do
	assert(p.Id ~= 4)
end
for i = 1, 10 do
	session.Sample("Field", a, 0, 1, 4 * i, 120)
	session.Sample("Field", b, 100, 1, 4 * i + 1, 120)
	session.Sample("Field", c, 0, 1, 4 * i + 2, 120)
	session.Sample("Field", b, 1, 1, 4 * i + 3, 120)
end
local saved = session.Snapshot(44)
session.Reset()
session.Restore(saved, 44, V.new)
local rates = session.TopRoutes("Field",44,cfg)
assert(#rates >= 2 and rates[1].from == a and rates[1].to == b and rates[1].rate == 6000)
assert(session.Score("Field", b, 44, cfg, a) > session.Score("Field", b, 44, cfg, c))
session.Prune(2000, 120)
assert(not next(session.Snapshot(2000)))
local state = { Root = { Position = a }, FieldSize = V.new(160, 0, 160), FieldPosition = a }
local balloons = {}
local mods = {
	["@s/state"] = state,
	["@s/core/config"] = { State = cfg },
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
	["@s/listeners/state"] = { Items = { Balloon = balloons } },
}
local chunk = assert(loadstring(fs.readFile("src/features/ai/balloon.luau")))
setfenv(
	chunk,
	setmetatable({
		Vector3 = V,
		require = function(k)
			return assert(mods[k])
		end,
	}, { __index = getfenv() })
)
local pick = chunk()
for i, p in { a, c, c + V.new(12, 0, 0), c + V.new(6, 0, 11) } do
	balloons[i] = { Body = { Position = p + V.yAxis * 50 } }
end
local point, step, group = pick({})
assert(#group == 3 and point.X > 35 and step.Y == 0)
for _, p in group do
	assert((point - p).Magnitude <= 10.001)
end
assert(pick({ Origin = a, Range = 15 }) == a)
balloons[4] = nil
local _, _, pair = pick({})
assert(#pair == 2)
cfg.balloon_overlap = false
assert(pick({}) == a)
monitor.record("token", 2, true, 1)
monitor.record("token", 3, false, 0)
assert(monitor.rows.token.time == 5 and monitor.rows.token.errors == 1 and monitor.rows.token.picked == 1)
monitor.skip("tasks", "reason", 1)
monitor.skip("tasks", "reason", 2)
assert(monitor.last.at == 1)
assert(not monitor.night(false, 0))
monitor.night(true, 20)
monitor.night(false, 100)
monitor.night(true, 1300)
assert(monitor.night(false, 1400) == 1200 and monitor.night(false, 1500) == 1100)
print(
	"AI 3.0: ten targets, expiry, directed yield, cleanup, three balloon overlap, task counters and observed day passed"
)
local perf = session.Performance
perf.FPS, perf.Ping = 20, 0.18
local latency = {ai_enabled=true,ai_wait=180,ping_pickup=true}
assert(math.abs(session.PickupWait(latency)-0.445)<0.001)
perf.Ping=2
assert(session.PickupWait(latency)==0.6)
latency.ping_pickup=false
assert(session.PickupWait(latency)==0.18)
local cluster={}
for i,x in {-1,6,6.5,7} do
	cluster[i]={Id=i,Pos=V.new(x,0,0),Distance=math.abs(x),Expires=100,Cost=math.abs(x)}
end
local function choose(magnet)
	return route(cluster,2,20,0,.1,nil,false,nil,nil,V.zero,magnet)[1].Id
end
assert(choose(false)==1 and choose(true)~=1)
cluster[3].Expires, cluster[4].Expires=.35,.35
assert(choose(true)==1)
print("Bounded ping adaptation and reachable cluster scoring passed")

-- Even a one-stop route has a deadline. An impossible first option with
-- the lowest explicit cost must not displace a reachable pickup.
local short = {
	{Id=1, Pos=a, Distance=20, Cost=-100, Expires=1},
	{Id=2, Pos=b, Distance=8, Cost=2, Expires=10},
	{Id=3, Pos=c, Distance=10, Cost=3, Expires=10},
}
for _,depth in {1, 2, 10} do
	local path = route(short, depth, 20, 0, .1)
	assert(path[1].Id == 2)
	for _,item in path do assert(item.Id ~= 1) end
	assert(#route(short, depth, 20, 10, .1) == 0)
end
assert(#short == 3 and short[1].Id == 1)
local budgetClock, calls = 0, 0
local timed = assert(loadstring(fs.readFile("src/features/ai/route.luau")))
setfenv(timed,setmetatable({os={clock=function() return budgetClock end}},{__index=getfenv()}))
local bounded = timed()(candidates,10,20,0,.1,function()
	calls+=1
	budgetClock+=0.00055
	return false
end,true,1)
assert(calls == 2 and #bounded == 1 and bounded[1].Id == 1)
table.clear(balloons)
cfg.balloon_overlap = true
balloons[1], balloons[2] = {Body={Position=a}}, {Body={Position=b}}
local edge, _, both = pick({})
assert(#both == 2 and edge.X == 10)
balloons[2].Body.Position = b+V.xAxis*0.2
local fresh, _, single = pick({})
assert(not single and fresh.X == 0, "tangent group must invalidate even after small movement")
print("Unreachable first leg, bounded hazard checks and drifting shadows passed")

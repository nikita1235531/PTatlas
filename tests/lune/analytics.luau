local A = require("../../src/features/ai/analytics")
local S = require("../../src/features/ai/session")
local O = require("../../src/features/order")
local serde = require("@lune/serde")
local V = require("@lune/roblox").Vector3
local t = 2100000
local cfg = { ai_enabled = true, ai_mode = "Balanced" }
local sliders = {}
for _, k in A.Keys do cfg[k] = 2 sliders[k] = { Min = 0, Max = 100 } end
A.Token(t, "A", true)
A.Token(t, "A", true)
A.Token(t, "A", false)
A.Token(t - 60, "B", true)
assert(A.Minute(t) == 2 and A.Minute(t+60) == 0)
A.Sample(t - 7*86400, "Expired", 999, 10, cfg, false)
A.Sample(t - 86400, "B", 600, 60, cfg, false)
A.Sample(t, "A", 600, 120, cfg, false)
cfg.ai_depth = 5
assert(not A.Sample(t, "A", 50, 119, cfg, false))
local best = A.Sample(t, "A", 0, 1, cfg, false)
assert(best and best.values.ai_depth == 2)
assert(not A.Sample(t, "A", 1, 120, cfg, true))
local day, week, fields, days, hours = A.Summary(t)
assert(day.honey == 651 and day.missed == 1 and day.picked == 3)
assert(week.honey == 1251 and #fields == 2 and fields[1].name == "B" and fields[1].rate == 600)
assert(days[2].honey == 600 and hours[1].honey == 651 and #hours == 24)
assert(A.Restore(serde.decode("json", serde.encode("json", A.Snapshot())), t, sliders))
assert(A.Summary(t).honey == 651)
assert(A.Hive({"Blue", "Gifted Buoyant Bee", "Tadpole", "NinjaBee"}) == "Blue Hive")
assert(A.Hive({"Spicy", "Precise", "Riley"}) == "Red Hive")
assert(A.Hive({"Gummy", "Vector", "Fuzzy"}) == "White Hive")
assert(A.Hive({"Spicy", "Vector", "Tadpole"}) == "Mixed Hive" and A.Hive({}) == nil)
local eta
for i = 0, 6 do eta = A.Forecast("A", i*10, 100, 1) end
assert(math.abs(eta-4) < 0.0001)
assert(not A.Forecast("A", 0, 100, 1))
S.Sample("A", V.zero, 500, 10, 15, 120)
S.Result("A", V.zero, true, 15, 120)
local memory = serde.decode("json", serde.encode("json", S.Snapshot(18)))
S.Reset()
S.Restore(memory, 1, V.new)
local heat, peak = S.Heat("A", 1, {ai_window=120, ai_samples=3})
assert(#heat == 1 and peak == 50 and heat[1].pos == V.zero)
S.Performance.FPS = 12
local r, b = S.Calibrate(1, 0.07, 36)
assert(r > 1 and b > 0.07)
local m = { Fallback = {}, Priorities = {} }
for i, key in {"convert", "combo", "avoid", "tokenlink", "prioritytoken", "token", "flower"} do
	table.insert(m.Fallback, { Name = key, Priority = i*2 })
end
O.Apply(m, "token|token|unknown|combo")
assert(m.Fallback[2].Name == "token" and m.Fallback[3].Name == "avoid" and m.Priorities.combo == 8)
O.Apply(m, "")
assert(m.Fallback[2].Name == "combo" and m.Priorities.token == 12)
assert(table.concat(O.Tokens({priority_tokens={A=true,B=true},token_order="B|B|C"}), "|") == "B|A")
print("Analytics, trials, hive, backpack, heatmap persistence, calibration and farm order passed")
local pos=V.new(12,0,0)
for i=0,3 do
	S.Observe("Rose",pos,i*4)
	S.Observe("Rose",pos,i*4+0.1)
end
assert(S.Predict("Rose",V.zero,12,15,2)==pos)
assert(not S.Predict("Rose",V.zero,2,15,2))
assert(not S.Predict("Rose",V.zero,12,17,2))
assert(not S.Predict("Elsewhere",V.zero,12,15,2))
S.Reset()
assert(not S.Predict("Rose",V.zero,12,15,2))
print("Spawn forecast rejects bursts, stale and unreachable predictions")
local supplies=require("../../src/features/ai/supplies")
for _=1,60 do
	supplies.Add("A",1,150,function(item) return item=="Oil" end)
	supplies.Add("A",1,100,function() return false end)
end
assert(supplies.Report("A"):find("+50.0%",1,true) and supplies.Report("B")=="")
supplies.Reset()
assert(supplies.Report("A")=="")

local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V, C = r.Vector3, r.CFrame
local f = assert(loadstring(fs.readFile("src/features/battle.luau")))
setfenv(f, setmetatable({ Vector3 = V }, { __index = getfenv() }))
local B = f()
local zone = { Position = V.zero, Size = V.new(140, 2, 120), CFrame = C.new() }
local items = { CrabCoconut = {}, Avoid = {} }
local function goal(p, key, open, others)
	return B.Dodge(p, V.zero, V.zero, zone, key, items, 0, 30, 1, nil, false, open, others)
end
local p = V.new(45, 0, 0)
local first = goal(p, "mondo")
assert(first.Z > 0)
local detour = goal(p, "mondo", function(_, d)
	assert(d.Magnitude <= 10.01)
	return d.Z < 0
end)
assert(detour and detour.Z < 0 and B.SafeEntry(p, detour, V.zero, "mondo"))
assert(not goal(p, "mondo", function()
	return false
end))
assert(not B.SafeEntry(V.new(100, 0, 0), p, V.new(32, 0, 0), "mondo"))
assert(not B.SafeEntry(V.new(100, 0, 0), p, V.new(88, 0, 0), "mondo"))
assert(B.SafeEntry(V.new(20, 0, 0), p, V.zero, "mondo"))
local side = goal(p, "mondo", nil, { { pos = first, radius = 20 } })
assert(B.Distance(side, first) > 20)
zone.Size = V.new(200, 2, 26)
zone.CFrame = C.Angles(0, math.pi / 2, 0)
local inTunnel = zone.CFrame:PointToWorldSpace(V.new(19, 0, 4))
local q = zone.CFrame:PointToObjectSpace(goal(inTunnel, "tunnel_bear"))
assert(q.X >= 24 and math.abs(q.Z) < 1)
local fields = {
	Find = function()
		return nil
	end,
	FieldNames = { Rose = true },
	FieldSearch = { { name = "Rose", min = V.new(-15, -5, -15), max = V.new(15, 100, 15) } },
}
assert(B.Nearest(V.new(20, 10, 20), fields) == "Rose")
assert(not B.Nearest(V.new(120, 10, 20), fields))
assert(not B.Nearest(V.new(20, -60, 20), fields))
local tokens = {}
for i = 1, 2 do
	tokens[i] = { Position = V.new(i, 0, 0), Bucket1 = { [i] = true }, Born = 1, End = 30 }
end
assert(B.Reward(tokens, V.zero, nil, true, 1, 2, V.zero, 30, function()
	return true
end, { [1] = 3 }) == 2)
print("Wall probes, Mondo intercept, additional enemies, rotated tunnel, field edges and loot retries passed")

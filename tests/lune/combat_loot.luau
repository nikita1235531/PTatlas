local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local now, records, order = 0, {}, {}
local root = { Position = V.zero }
local motion = V.zero
local hum = {
	WalkSpeed = 24,
	Health = 100,
	Move = function(_, v)
		motion = v
	end,
}
local state = { Root = root, Humanoid = hum, Active = true }
local cfg = { autofarm = true, ai_enabled = false }
local ctx = {}
local tick
local function step(dt)
	now += dt
	root.Position += motion * (hum.WalkSpeed * dt)
	tick()
	return dt
end
local mods = {
	["@s/types"] = {},
	["@s/state"] = state,
	["@s/core/config"] = { State = cfg },
	["@s/listeners/state"] = { Items = { TokensIdMap = records } },
	["@s/features/ai/session"] = require("../../src/features/ai/session"),
	["@s/features/atlas/inside"] = require("../../src/features/atlas/inside"),
	["@s/services"] = { RunService = { PreRender = {
		Wait = function()
			return step(1 / 60)
		end,
	} } },
	["@s/utils/hit"] = function()
		return false
	end,
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
}
local function load(path)
	local fn = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(
		fn,
		setmetatable({
			Vector3 = V,
			os = {
				clock = function()
					return now
				end,
			},
			task = { wait = step },
			require = function(k)
				return assert(mods[k], k)
			end,
		}, { __index = getfenv() })
	)
	return fn()
end
mods["@s/features/battle"] = load("features/battle")
mods["@s/movement/token_walk"] = load("movement/token_walk")
local loot = load("features/rewards")
local function spawn(id, x, y, rare)
	local p = V.new(x, y, 0)
	records[id] = { Field = "None", Position = p, End = now + 15, Born = now, Bucket1 = { [id] = p }, Rare = rare }
end
local function remove(id, success)
	local t = records[id]
	if success then
		table.insert(order, id)
		t.Collected = true
	end
	t.Bucket1[id] = nil
	records[id] = nil
end
spawn(1, -8, 0)
spawn(2, 56, 0, true)
records[2].Bucket2 = records[2].Bucket1
records[2].Bucket1 = {}
spawn(3, 10, 12, true)
spawn(4, -3, 0)
records[4].Born = -10
spawn(5, 9, 0)
local late = false
tick = function()
	if records[5] then
		remove(5, false)
	end
	if not late and now > 3.5 then
		late = true
		spawn(6, 33, 0)
	end
	for _, id in { 1, 2, 6 } do
		if records[id] and (records[id].Position - root.Position).Magnitude <= 1 then
			remove(id, true)
		end
	end
end
local n = loot(ctx, V.zero, nil, true, 0, 14, "tunnel_bear")
assert(n == 3)
assert(order[1] == 2 and records[3] and records[4] and not ctx.Loot and late)
table.clear(records)
root.Position = V.zero
local start = now
local phase = 0
tick = function()
	if phase == 0 and now - start > 2 then
		spawn(7, 4, 0)
		phase = 1
	end
	if records[7] and (records[7].Position - root.Position).Magnitude <= 1 then
		remove(7, phase ~= 1)
		if phase == 1 then
			phase = 2
			spawn(7, 8, 0)
		end
	end
end
assert(loot(ctx, V.zero, "X", false, start, 10) == 1 and order[4] == 7 and not records[7])
start = now
spawn(8, root.Position.X, 0)
tick = function()
	if records[8] and now - start >= 1.55 then
		remove(8, true)
	end
end
assert(loot(ctx, V.zero, "X", false, start, 10) == 1 and order[5] == 8)
tick = function()
	ctx.Cancelled = true
end
spawn(9, 10, 0)
assert(loot(ctx, V.zero, nil, true, now, 10) == 0 and not ctx.Loot and motion == V.zero)
print("Tunnel floor, late loot, priority fallback, retry, Destroy, ID reuse and cancellation passed")

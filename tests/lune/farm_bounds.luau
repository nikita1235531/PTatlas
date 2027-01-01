local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local field = "A"
local now = 0
local outside = V.xAxis * 2
local inside = V.xAxis * 18
local beyond = V.xAxis * 28
local state = {
	FieldName = field,
	FieldPosition = V.zero,
	FieldSize = V.new(80, 0, 80),
	FarmArea = { field = field, center = inside, size = V.new(12, 1, 12) },
	Root = { Position = V.zero },
	Humanoid = { WalkSpeed = 20, Health = 100 },
}
local cfg = { bubbles = true, combo_amount = 100, flames = true, perf_grid = 3, precise = true, scorching_score = 0 }
local items =
	{ Bubble = {}, Leaves = {}, ComboCoconut = {}, Flame = {}, TokensIdMap = {}, Field = { A = { BuffToken = {} } } }
local tasks = {}
local chosen
local function choose(p)
	chosen = p
	return true
end
local steps = 0
local mods = {
	["@s/state"] = state,
	["@s/core/config"] = { State = cfg, Values = cfg },
	["@s/listeners/state"] = { Items = items },
	["@s/core/manager"] = {
		EnabledTasks = {},
		Add = function(n, fn)
			tasks[n] = fn
		end,
	},
	["@s/tasks/farm/get_field"] = function()
		return field
	end,
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
	["@s/tasks/farm/avoid/32.overlap"] = function()
		return true
	end,
	["@s/utils/hit"] = function()
		return false
	end,
	["@s/movement"] = { FarmParticle = choose },
	["@s/tasks/farm/falling/farm"] = function(_, _, p)
		return choose(p)
	end,
	["@s/features/atlas/inside"] = require("../../src/features/atlas/inside"),
	["@s/features/ai/session"] = require("../../src/features/ai/session"),
	["@s/features/ai/route"] = require("../../src/features/ai/route"),
	["@s/services"] = { RunService = { Heartbeat = {
		Wait = function()
			steps += 1
			assert(steps < 20)
			now += 0.1
		end,
	} } },
	["@s/remotes"] = {
		GetBuffInfo = function(name)
			if name == "Scorching Star Aura" then
				return 1, 1
			end
			if name == "Precision" then
				return 1, 10
			end
		end,
	},
}
for _, name in { "falling/9.combo", "particles/34.leaves", "particles/30.bubbles", "red/31.flames", "red/13.xflame" } do
	local fn = assert(loadstring(fs.readFile("src/tasks/farm/" .. name .. ".luau")))
	setfenv(
		fn,
		setmetatable({
			os = {
				clock = function()
					return now
				end,
			},
			workspace = {
				GetServerTimeNow = function()
					return 100
				end,
			},
			require = function(k)
				return assert(mods[k], k)
			end,
			Vector3 = V,
		}, { __index = getfenv() })
	)
	fn()
end
for i, pos in { outside, inside, beyond } do
	items.Bubble[i] = { Position = pos, End = 10 }
	items.ComboCoconut[pos] = { End = 4 }
	items.Flame[pos] = { Active = true, End = 10 }
	items.Leaves[{ Position = pos }] = {}
end
for _, job in { "bubbles", "combo", "flames", "leaves" } do
	chosen = nil
	assert(tasks[job]({}))
	assert(chosen and math.abs(chosen.X - 18) <= 6 and math.abs(chosen.Z) <= 6, job)
end
assert(steps >= 15)
chosen = nil
assert(tasks.leaves({}) and not chosen, "missing leaf event must yield to other tasks")
items.ComboCoconut[inside].End = now + 0.2
assert(tasks.combo({}) and not chosen, "unreachable coconut")
-- A later burst in the same position is still eligible.
items.ComboCoconut[inside] = { End = now + 3 }
assert(tasks.combo({}) and chosen == inside)
local buff = items.Field.A.BuffToken
buff[12] = { Name = "Precision", Pos = inside }
items.TokensIdMap[12] = { End = now + 10 }
mods["@s/movement/token_walk"] = {
	Reachable = function(record)
		return record == items.TokensIdMap[12]
	end,
	Collect = function(_, pos, bucket, id)
		assert(id == 12 and pos == inside and bucket == buff)
		chosen = id
		return false
	end,
}
assert(tasks.xflame({}) and chosen == 12 and buff[12])
print("Map area, stale leaves, reachable coconuts and confirmed Precision pickup path passed")

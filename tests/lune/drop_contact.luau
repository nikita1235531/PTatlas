local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local session = require("../../src/features/ai/session")
local now, opened = 100, 0
local stats = { ToyTimes = {} }
local cfg = { toys_enabled = true, stockings = true, autofarm = true, planters_enabled = true }
local ctx = {}
local root = { Position = V.zero }
local hum = { WalkSpeed = 24, Health = 100, MoveDirection = V.zero }
function hum:Move(v)
	self.MoveDirection = v
end
local state = { Root = root, Humanoid = hum, Active = true, Context = ctx, FieldName = "Rose", Console = {
	Status = function() end,
} }
local records = {}
local function add(id, x, age)
	local pos = V.xAxis * x
	records[id] =
		{ Born = now - (age or 0), End = now + 23, Position = pos, Field = "Adjacent", Bucket1 = { [id] = pos } }
end
local departed, late, freeze, interrupt = false, false, 0, false
local step = {}
function step:Wait()
	local dt = 1 / 30
	now += dt
	assert(now < 180)
	assert(now >= freeze, "attempted collection during cutscene")
	root.Position += hum.MoveDirection * (hum.WalkSpeed * dt)
	if root.Position.Magnitude > 3.5 then
		departed = true
	end
	for id, t in records do
		if id ~= 3 and (root.Position - t.Position).Magnitude <= 0.4 and (id ~= 1 or departed) then
			t.Collected = true
			t.Bucket1[id] = nil
			records[id] = nil
		end
	end
	return dt
end
local wave
local function wait(dt)
	now += dt
	if interrupt then
		ctx.Cancelled = true
		interrupt = false
	end
	if wave and now >= wave then
		assert(not records[1], "no second approach to the stationary drop")
		wave = nil
		late = true
		add(2, if opened == 1 then 41 else 29)
	end
end
local deps = {
	["@s/types"] = {},
	["@s/state"] = state,
	["@s/core/config"] = { State = cfg },
	["@s/services"] = {
		RunService = { PreRender = step },
		WaitWhile = function(f)
			return not f()
		end,
	},
	["@s/tasks"] = {
		Farm = function()
			error("unexpected general farm")
		end,
	},
	["@s/listeners/state"] = { Items = { TokensIdMap = records, Sprout = {} } },
	["@s/movement"] = {
		Move = function()
			return true
		end,
	},
	["@s/movement/field"] = { Set = function() end },
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
	["@s/features/atlas/inside"] = require("../../src/features/atlas/inside"),
	["@s/utils/hit"] = function()
		return false
	end,
	["@s/features/ai/session"] = session,
	["@s/remotes"] = {
		IsPlayerFrozen = function()
			return now < freeze
		end,
		Cache = function()
			return stats
		end,
		Button = function(_, query)
			if query then
				return "Activate", if opened > 0 then "Red" else "Green"
			end
			opened += 1
			stats.ToyTimes.Stockings = now
			freeze = now + 1.5
			wave = now + 8
			add(1, 0)
			add(3, 3, 20)
		end,
	},
}
local function load(path)
	local f = assert(loadstring(fs.readFile("src/" .. path .. ".luau"), path))
	setfenv(
		f,
		setmetatable({
			Vector3 = V,
			os = {
				clock = function()
					return now
				end,
			},
			task = { wait = wait },
			workspace = {
				GetServerTimeNow = function()
					return now
				end,
			},
			require = function(key)
				return assert(deps[key], key)
			end,
		}, { __index = getfenv() })
	)
	deps["@s/" .. path] = f()
	return deps["@s/" .. path]
end
load("movement/token_walk")
local loot = load("features/planter_loot")
local toys = load("features/toys")
local toy = {
	Position = V.zero,
	Instance = {
		FindFirstChild = function(_, key)
			if key == "Cooldown" then
				return {
					Value = 1800,
					IsA = function()
						return true
					end,
				}
			end
		end,
	},
}
interrupt = true
assert(not toys.DoToy("Stockings", toy) and ctx.Cancelled and not ctx.DropOrigin)
ctx.Cancelled = false
assert(toys.ResumeStockings() and toys.ResumeStockings())
assert(opened == 1 and departed and late and not records[1] and not records[2] and records[3])
assert(not ctx.IgnoreHeight and not ctx.DropOrigin and not ctx.Loot)
root.Position = V.zero
opened, departed, late, wave = 0, false, false, now + 8
add(1, 0)
assert(loot.Start(ctx, V.zero, "Rose", now))
assert(departed and late and not records[1] and not records[2] and records[3])
assert(not ctx.DropOrigin and not ctx.Loot and session.Stats.Pickups == 4)
print(
	"Stockings and planters: underfoot re-entry, freeze, resume, field edges, late drops and confirmed pickups passed"
)

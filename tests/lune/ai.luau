local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V = r.Vector3
local session = require("../../src/features/ai/session")
local plan = require("../../src/features/ai/route")
local register = require("../../src/features/ai/presets")
local modules = { ["@s/core/storage"] = { Folder = "atlas" }, ["@s/types"] = {}, ["@s/features/ai/session"] = session }
modules["@s/features/atlas/inside"] = require("../../src/features/atlas/inside")
local world = {}
local function loadModule(path)
	local run = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(
		run,
		setmetatable({
			require = function(id)
				return assert(modules[id], id)
			end,
			Vector3 = V,
			workspace = world,
			task = { delay = function() end },
		}, { __index = getfenv() })
	)
	local value = run()
	modules["@s/" .. path] = value
	return value
end

local function event()
	local callbacks = {}
	return {
		Connect = function(_, fn)
			callbacks[fn] = true
			return {
				Disconnect = function()
					callbacks[fn] = nil
				end,
			}
		end,
		Once = function(_, fn)
			callbacks[fn] = true
		end,
		fire = function(...)
			for fn in callbacks do
				fn(...)
			end
		end,
	}
end
local light = { GlobalShadows = true, ChildAdded = event() }
local blur = {
	Enabled = true,
	IsA = function(_, class)
		return class == "BlurEffect"
	end,
}
function light:GetChildren()
	return { blur }
end
world.Terrain = { WaterWaveSize = 1, WaterWaveSpeed = 4, WaterReflectance = 0.3 }
world.GetPropertyChangedSignal = event
modules["@s/services"] = { HttpService = {
	JSONEncode = function(_, v)
		return v
	end,
}, Lighting = light }
modules["@s/state"] = {}
loadModule("ui_schema/builder")
local schema = loadModule("ui_schema/12.ai")
local config = loadModule("core/config")
config.GenerateDefaults({ schema })
local cfg = config.State
assert(cfg.ai_enabled == false and cfg.atlas_extended == false)
config.Set("ai_enabled", true)
register(config)
local screen = { Destroying = event() }
loadModule("features/ai/graphics")(screen)
for _, mode in { "Aggressive", "Precision", "Blue Hive", "Red Hive", "White Hive", "Mixed Hive", "Balanced" } do
	config.Set("ai_mode", mode)
	for key, slider in config.Sliders do
		assert(cfg[key] >= slider.Min and cfg[key] <= slider.Max, key)
	end
end
config.Set("ai_mode", "Blue Hive")
assert(cfg.ai_depth == 7 and cfg.ai_balloon == 8 and cfg.ai_bubble == 7)
config.Set("ai_radius", 0.7)
config.RunLoadedAction("ai_mode", "Blue Hive")
assert(config.Export().ai_radius == 0.7)
config.Set("perf_mode", "BlueStacks")
assert(not light.GlobalShadows and not blur.Enabled and world.Terrain.WaterWaveSize == 0)
assert(cfg.ai_radius == 0.7 and cfg.perf_candidates == 9)
for _ = 1, 16 do
	session.Frame(1 / 16, cfg)
end
assert(not session.Limited(cfg))
for _ = 1, 16 do
	session.Frame(1 / 16, cfg)
end
assert(session.Limited(cfg))
for _ = 1, 96 do
	session.Frame(1 / 32, cfg)
end
assert(not session.Limited(cfg))
config.Set("perf_mode", "Standard")
assert(light.GlobalShadows and blur.Enabled and world.Terrain.WaterWaveSpeed == 4)
config.Set("perf_mode", "Low Power")
assert(not cfg.perf_preview and cfg.perf_candidates == 7)
for _, profile in { "Ultra Low", "Multi-Instance" } do
	config.Set("perf_mode", profile)
	assert(cfg.perf_grid == 9 and cfg.perf_zones == 1000 and not cfg.perf_preview and cfg.perf_auto)
end
screen.Destroying.fire()
assert(light.GlobalShadows and blur.Enabled)
config.RunAction("ai_restore")
assert(cfg.ai_radius == 1.1 and cfg.ai_depth == 7)
print("Seven modes, profile overrides, FPS hysteresis and reversible device presets passed")

local options = {}
for i = 1, 14 do
	options[i] = { Id = i, Cost = i, Pos = V.new(i, 0, 0), Distance = i, Expires = 10 }
end
local path = plan(options, 7, 20, 0, 0.12)
assert(#path == 7)
for i, target in path do
	assert(i == target.Id)
end
options[2].Expires = 0.1
local limited = plan(options, 5, 20, 0, 0.12, function(a, b)
	return a.X == 1 and b.X == 3
end)
assert(limited[1].Id == 1 and limited[2].Id == 4)
for _, target in limited do
	assert(target.Id ~= 2)
end
assert(#plan(options, 7, 0, 0, 0) == 0)
local good, poor = V.new(17, 0, 0), V.zero
session.Sample("A", good, 600, 10, 10, cfg.ai_window)
session.Sample("A", poor, 10, 10, 20, cfg.ai_window)
assert(session.Score("A", good, 20, cfg) > session.Score("A", poor, 20, cfg))
cfg.ai_explore = 0
assert(session.Preferred("A", poor, 20, cfg) == good)
assert(session.Score("B", good, 20, cfg) == 0)
session.Result("A", poor, false, 21, cfg.ai_window)
assert(session.Score("A", poor, 21, cfg) < 0)
session.Reset()
assert(session.Stats.Attempts == 0 and session.Score("A", good, 22, cfg) == 0)

local items = {
	Balloon = { { Body = { Position = good } } },
	Mark = { { Position = good, Radius = 4 } },
	Bubble = { { Position = good, Gold = true, End = 12 } },
	Flame = { [good] = { Active = true, End = 15 } },
	Mob = {},
}
modules["@s/listeners/state"] = { Items = items }
modules["@s/movement/field"] = {
	Find = function()
		return "A"
	end,
}
cfg.ai_balloon, cfg.ai_mark, cfg.ai_bubble, cfg.ai_gold, cfg.ai_flame = 2, 3, 4, 2, 1
cfg.stay_under_balloons = true
local bonus = loadModule("features/ai/zones")
assert(bonus("A", good, 10) == 12 and bonus("A", poor, 10) == 0)
cfg.stay_under_balloons = false
assert(bonus("A", good, 10) == 10)
cfg.stay_under_balloons = true
assert(bonus("A", good, 10) == 12)
assert(bonus("A", good, 13) == 6 and bonus("B", good, 14) == 0)
local player = {}
modules["@s/services"].LocalPlayer = player
modules["@s/state"].Root = { Position = V.zero }
local run
modules["@s/core/manager"] = {
	EnabledTasks = {},
	Add = function(_, fn)
		run = fn
	end,
}
local body = {
	Position = good,
	AssemblyLinearVelocity = V.new(10, 0, 0),
	IsA = function()
		return true
	end,
}
local target = {
	Value = player,
	IsA = function()
		return true
	end,
}
local mob = {
	FindFirstChild = function(_, name)
		return if name == "Target" then target else body
	end,
}
items.Mob[mob] = true
loadModule("tasks/farm/avoid/8.mobs")
cfg.avoid_mobs = true
local context = {}
run(context)
local predicted = false
for key, radius in context.Avoid do
	if key ~= body then
		predicted = key == V.new(20.5, 0, 0) and radius == cfg.ai_clearance
	end
end
assert(context.Avoid[body] == cfg.ai_clearance and predicted)
target.Value = {}
context = {}
run(context)
assert(not context.Avoid)
print("Seven-stop plan, blocked legs, learning, expiry, field isolation and predicted obstacles passed")
local moved
modules["@s/features/ai/route"] = plan
modules["@s/movement"] = {
	FarmParticle = function(point)
		moved = point
		return true
	end,
}
modules["@s/remotes"] = {
	GetBuffInfo = function()
		return nil
	end,
}
modules["@s/utils/hit"] = function()
	return false
end
modules["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range")
modules["@s/tasks/farm/get_field"] = function()
	return "A"
end
local state = modules["@s/state"]
state.FieldName, state.FieldPosition, state.FieldSize = "A", V.zero, V.new(90, 0, 90)
state.Humanoid = { WalkSpeed = 24 }
local now = os.clock()
items.Bubble[1].End = now + 5
items.Bubble[2] = { Position = V.new(16, 0, 0), End = now + 5 }
cfg.ai_gold = 9
loadModule("tasks/farm/particles/30.bubbles")
run({})
assert(moved == good and #session.Stats.Route == 2 and session.Stats.Kind == "Bubble")
session.Stats.BlueBubbles = true
run({})
assert(moved == items.Bubble[2].Position)
session.Stats.BlueBubbles = false
moved = nil
items.Flame[good].End = now + 10
loadModule("tasks/farm/red/31.flames")
run({})
assert(moved and (moved - good).Magnitude <= 6 and session.Stats.Kind == "Flame")
print("Golden bubble chain and flame selection passed")

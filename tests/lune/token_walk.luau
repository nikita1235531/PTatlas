local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V = r.Vector3
local field =
	{ Token = {}, BuffToken = {}, PriorityToken = {}, PriorityTokenLoot = {}, TreatToken = {}, TokenLink = {} }
local records, tasks = {}, {}
local root = { Position = V.zero, AssemblyLinearVelocity = V.zero }
local movement = V.zero
local humanoid = { Health = 100, WalkSpeed = 24 }
function humanoid:Move(direction)
	assert(direction.Magnitude <= 1.001)
	movement = direction
end
local state =
	{ Root = root, Humanoid = humanoid, FieldName = "Test", FieldPosition = V.zero, FieldSize = V.new(48, 0, 48) }
local now, dt = 0, 1 / 60
local step = {}
local cfg = {
	ai_enabled = true,
	ai_radius = 1.1,
	ai_brake = 70,
	ai_wait = 180,
	ai_retry = 650,
	ai_stuck = 550,
	ai_window = 120,
	ai_urgency = 3,
	ai_turn = 1,
	ai_depth = 5,
	ai_spacing = 11,
	perf_candidates = 14,
	ai_correct = true,
	ai_detour = true,
	ai_side = 5,
}
local modules = {
	["@s/movement/pathfinding/route_tween"] = {},
	["@s/features/ai/route"] = require("../../src/features/ai/route"),
	["@s/features/ai/session"] = require("../../src/features/ai/session"),
	["@s/features/ai/zones"] = function()
		return 0
	end,
	["@s/remotes"] = {},
	["@s/types"] = {},
	["@s/state"] = state,
	["@s/services"] = { RunService = { PreRender = step } },
	["@s/listeners/state"] = { Items = { Field = { Test = field }, TokensIdMap = records } },
	["@s/core/manager"] = {
		EnabledTasks = {},
		Add = function(name, fn)
			tasks[name] = fn
		end,
	},
	["@s/core/config"] = { State = cfg },
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
	["@s/tasks/farm/avoid/32.overlap"] = function()
		return true
	end,
	["@s/utils/hit"] = function(avoid, _, pos)
		return avoid[pos.X]
	end,
}
local function loadModule(path)
	local run = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(
		run,
		setmetatable({
			require = function(name)
				return assert(modules[name], name)
			end,
			Vector3 = V,
			os = {
				clock = function()
					return now
				end,
			},
		}, { __index = getfenv() })
	)
	return run()
end
local walk = loadModule("movement/token_walk")
local context = {}
local function trial(mode, fps, speed, distance)
	now, dt = 0, 1 / fps
	root.Position, humanoid.WalkSpeed = V.zero, speed
	local pos = V.new(distance, 0, 0)
	local rec = { End = 10 }
	field.Token[1], records[1] = pos, rec
	context.Cancelled2 = false
	context.IgnoreFlower = false
	function step:Wait()
		now += dt
		assert(now < 2)
		if mode == "cancel" then
			context.Cancelled2 = true
		end
		if mode ~= "stuck" then
			root.Position += movement * (speed * dt)
		end
		if mode == "pickup" and (root.Position - pos).Magnitude <= 1.1 then
			field.Token[1], records[1] = nil, nil
		end
		return dt
	end
	local collected = walk.Collect(context, pos, field.Token, 1)
	assert(collected == (mode == "pickup") and context.IgnoreFlower == collected, mode)
	if mode ~= "pickup" then
		assert(records[1] == rec and field.Token[1] == pos)
		if mode ~= "cancel" then
			assert(not walk.Reachable(rec, 1, speed, now) and walk.Reachable(rec, 1, speed, now + 0.7))
			assert(walk.Reachable({ End = 10 }, 1, speed, now))
		end
	end
end
for _, fps in { 10, 15, 30, 60, 120 } do
	for _, speed in { 16, 40, 100 } do
		for _, distance in { 2, 4, 17 } do
			trial("pickup", fps, speed, distance)
		end
	end
end
trial("stuck", 30, 24, 8)
assert(modules["@s/features/ai/session"].Stats.Detours == 2)
trial("unconfirmed", 30, 24, 3)
trial("cancel", 30, 24, 8)
cfg.route_tween, cfg.route_tween_speed = true, 55
context.Cancelled2 = false
root.Position = V.zero
local goal = V.new(15, 0, 0)
field.Token[1], records[1] = goal, { End = 10 }
modules["@s/movement/pathfinding/route_tween"].Direct = function(destination, cancelled)
	assert(destination == goal and not cancelled())
	root.Position = goal
	records[1], field.Token[1] = nil, nil
	assert(cancelled())
	return false
end
assert(walk.Collect(context, goal, field.Token, 1))
cfg.route_tween = false
local chosen
modules["@s/movement/token_walk"] = {
	Reachable = walk.Reachable,
	Collect = function(_, _, source, id)
		assert(source[id])
		chosen = id
	end,
}
loadModule("tasks/farm/tokens/33.token")
root.Position, humanoid.WalkSpeed, now = V.zero, 20, 0
local function spawn(id, x, deadline)
	field.Token[id], records[id] = V.new(x, 0, 0), { End = deadline or 10 }
end
local function expect(id, options)
	chosen = nil
	tasks.token(options or {})
	assert(chosen == id, `expected {id}, got {chosen}`)
end
spawn(1, -5)
spawn(2, 6)
spawn(3, 7)
expect(2) -- two close pickups ahead instead of an isolated pickup
expect(1, { Range = 5, Origin = V.zero })
expect(1, { Avoid = { [6] = true, [7] = true } })
spawn(2, 6, 0.1)
spawn(3, 7, 0.1)
expect(1)
spawn(1, -5, 0.1)
expect(nil)
spawn(1, -5)
spawn(2, 6, 0.65)
expect(2)
spawn(2, 6)
root.AssemblyLinearVelocity = V.new(20, 0, 0)
expect(2)
local waypoint
local blocked = false
modules["@s/movement"] = {
	FarmParticle = function(pos)
		waypoint = pos
		return not blocked
	end,
}
modules["@s/movement/pathfinding"] = {}
modules["@s/movement/pathfinding/mesh_cache"] = {}
loadModule("tasks/farm/avoid/35.flower")
local visited = {}
for _ = 1, 60 do
	assert(tasks.flower({}))
	assert((waypoint - root.Position).Magnitude <= 12.01)
	assert(math.abs(waypoint.X) <= 22 and math.abs(waypoint.Z) <= 22)
	visited[tostring(waypoint)] = true
	root.Position = waypoint
end
local count = 0
for _ in visited do
	count += 1
end
assert(count == 25)
blocked = true
assert(not tasks.flower({}))
local failed = waypoint
blocked = false
assert(tasks.flower({}) and waypoint ~= failed)
assert(tasks.flower({ Origin = V.zero, Range = 16 }) and waypoint.Magnitude <= 16)
print("45 pickup simulations, retries, cancellation, target selection and field coverage passed")

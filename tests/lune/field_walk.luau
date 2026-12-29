-- Leave travel Tween on throughout arrival, field work and return to the hive.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local V = roblox.Vector3
local center = V.new(100, 4, 20)
local root = { Position = V.zero }
local humanoid = { WalkSpeed = 16 }
local state = { Root = root, Humanoid = humanoid, Context = {}, FieldName = "Test", FieldPosition = center }
local trips, steps, direction = 0, 0, V.zero
local moveToField
function humanoid:Move(dir)
	direction = dir
end
local frame = {}
function frame:Wait()
	steps += 1
	assert(steps < 100 and direction.Y == 0)
	root.Position += direction * (humanoid.WalkSpeed / 16)
	return 1 / 16
end
local modules = {
	["@s/types"] = {},
	["@s/core/config"] = { State = { route_tween = true, route_tween_speed = 90, tween_storm = true } },
	["@s/state"] = state,
	["@s/listeners/state"] = { Items = {} },
	["@s/services"] = { RunService = { PreRender = frame } },
	["@s/remotes"] = {},
	["@s/movement/shops"] = { GummyBearShop = V.new(273, 25270, -785) },
	["@s/movement/walk"] = {},
	["@s/tasks/main/2.menus"] = {},
	["@s/core/manager"] = { EnabledTasks = {}, Add = function(_, fn) moveToField = fn end },
	["@s/movement/field"] = { Find = function(pos)
		return if (pos - center).Magnitude <= 30 then "Test" else nil
	end },
	["@s/movement/pathfinding"] = { Pathfind = function(pos)
		assert(pos == center or pos == V.zero)
		trips += 1
		root.Position = pos
		return true
	end },
}
local function load(path)
	local fn = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(fn, setmetatable({
		require = function(name) return assert(modules[name], name) end,
		Vector3 = V, Enum = roblox.Enum, RaycastParams = { new = function() return {} end },
		workspace = { Cave = {} }, os = { clock = function() return steps / 16 end },
	}, { __index = getfenv() }))
	return fn()
end
local movement = load("movement/init")
modules["@s/movement"] = movement
load("tasks/farm/3.movetofield")
assert(moveToField({}) and trips == 1 and steps == 0)
local flower = center + V.xAxis * 10
assert(movement.FarmParticle(flower, 1) and steps == 10)
assert(moveToField({}) and trips == 1 and root.Position == flower)
local petal = flower + V.zAxis * 5
local petals = { [1] = petal }
assert(movement.FarmParticle(petal, 1, petals, 1, true) and not petals[1] and steps == 15)
local target = petal - V.xAxis * 4
local bucket = { [target] = true }
modules["@s/services"].RunService.Heartbeat = { Wait = function() bucket[target] = nil end }
local falling = load("tasks/farm/falling/farm")
assert(falling({}, bucket, target, 1) and steps == 19 and root.Position == target)
assert(movement.Move(V.zero, "Hive") and trips == 2 and steps == 19)
print("Tween travel to field and hive, walking to flowers, petals and falling targets passed")

state.Task2={Name="flower"}
humanoid.WalkSpeed=100
function frame:Wait()
	steps+=1
	assert(steps<80)
	root.Position+=direction*10
	return 0.1
end
assert(movement.FarmParticle(root.Position+V.xAxis*15,2))
assert(math.abs(root.Position.X-15)<2)
print("Low FPS flower walk crosses the field without oscillating")

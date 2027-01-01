-- Leave travel Tween on throughout arrival, field work and return to the hive.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local V = roblox.Vector3
local center = V.new(100, 4, 20)
local root = { Position = V.zero }
local humanoid = { WalkSpeed = 16, Health = 100 }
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

local cfg = modules["@s/core/config"].State
state.Task2 = {Name="bubbles"}
-- Without adaptive strides these arrivals alternate between x=0 and x=10.
local function reset()
	root.Position = V.zero
	steps = 0
	direction = V.zero
end
for _,fps in {8,10,15,30,60} do
	for _,speed in {24,60,100} do
		humanoid.WalkSpeed = speed
		function frame:Wait()
			steps += 1
			assert(steps < 120 and direction.Magnitude <= 1.001)
			root.Position += direction * (speed/fps)
			return 1/fps
		end
		local aim=V.xAxis*15
		reset()
		assert(movement.FarmParticle(aim, 1))
		assert(direction == V.zero and (root.Position-aim).Magnitude<1)
		reset()
		local bucket = {[aim]={End=5}}
		modules["@s/services"].RunService.Heartbeat = { Wait = function() bucket[aim] = nil end }
		assert(falling({},bucket,aim,1))
		assert(direction == V.zero and (root.Position-aim).Magnitude<1)
	end
end
reset()
local targets = {[2]={}}
function frame:Wait()
	steps+=1
	targets[2]={}
	return .1
end
assert(not movement.FarmParticle(V.xAxis*20,1,targets,2,true))
assert(steps==1 and targets[2] and direction==V.zero)
reset()
function frame:Wait()
	state.Context.Cancelled = true
	return .1
end
assert(not movement.FarmParticle(V.xAxis*20,1) and direction==V.zero)
state.Context.Cancelled=nil
reset()
modules["@s/services"].RunService.Heartbeat = {Wait=function() steps+=1 assert(steps<20) end}
assert(not falling({}, {[V.zero]={End=.2}}, V.zero, 1))
print("30 high-speed particle and coconut approaches, replacement, cancellation and timeout passed")

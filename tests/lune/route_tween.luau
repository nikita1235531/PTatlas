-- Run from project root with lune run tests/lune/route_tween.luau
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local Vector3, CFrame = r.Vector3, r.CFrame
local source = fs.readFile("src/movement/pathfinding/route_tween.luau")
local function scenario(mode)
	local added
	local character = {
		Parent = true,
		FindFirstChild = function() return nil end,
		DescendantAdded = {Connect = function(_, fn)
			added = fn
			return { Disconnect = function() added = nil end }
		end},
	}
	local function part(collide)
		return {
			CanCollide = collide, Parent = character,
			IsA = function(_, name) return name == "BasePart" end,
			IsDescendantOf = function(self, ancestor) return self.Parent == ancestor or self.Parent.Parent == ancestor end,
		}
	end
	local root, accessory, hat = part(true), part(false), part(true)
	root.Position = Vector3.new(0, 3, 0)
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, 1)
	root.Size = Vector3.new(2, 2, 1)
	character.GetDescendants = function() return {root, accessory} end
	local humanoid = {Parent = character, Health = 100, HipHeight = 2, AutoRotate = mode ~= "off", Move = function() end}
	hat.Parent = accessory
	if mode == "r6" then
		local leg = part(false)
		leg.Size = Vector3.new(1, 2, 1)
		character.FindFirstChild = function() return leg end
		humanoid.HipHeight = 0
		humanoid.RigType = r.Enum.HumanoidRigType.R6
	end
	local state = {Active = true, Character = character, Root = root, Humanoid = humanoid}
	local config = {tween_storm = true, route_tween = true, route_tween_speed = 10}
	config.flight_model = if mode == "glider" then "Glider" else "Storm Shadow"
	config.flight_fx = mode ~= "quiet"
	config.reduce_motion = mode == "reduced"
	local impacts = 0
	local fast = mode == "max" or mode == "cap"
	if fast then config.route_tween_speed = if mode == "max" then 100 else 150 end
	local tick = 0
	local route
	local function waitStep()
		tick += 1
		assert(root.CFrame.Position.Z == 0)
		assert(tick < 20 and not humanoid.AutoRotate)
		if tick == 2 then
			assert(not root.CanCollide and not accessory.CanCollide)
			assert(root.CFrame.UpVector.Y > 0.999)
			added(hat)
			root.CanCollide = true
		elseif tick == 3 then
			assert(not root.CanCollide and not hat.CanCollide)
			if mode == "off" then config.route_tween = false end
			if mode == "death" then humanoid.Health = 0 end
			if mode == "respawn" then state.Root = {} end
			if mode == "unload" then route.Cancel() route.Cancel() end
			if mode == "error" then error("simulated failure") end
			if mode == "stop" or mode == "wallstop" then state.cancel = true end
		end
		return if fast then 0.01 else 0.1
	end
	local closed = 0
	local mocks = {
		["@s/movement/field"] = {Find=function() return if mode == "outside" then nil else "Bamboo" end},
		["@s/movement/landing_fx"] = function(point,_,airborne)
			assert(closed == 1 and root.CanCollide)
			assert(airborne==(mode=="noFloor"))
			assert(point==(if airborne then root.CFrame.Position else Vector3.zero))
			impacts += 1
		end,
		["@s/movement/storm_shadow"] = function(_,origin,delta)
			assert(origin == root.Position and delta.X == 8)
			return { Move=function(pos) assert(pos.Z==0) end, Hide=function() end, Close=function() closed+=1 end }
		end,
		["@s/types"] = {}, ["@s/state"] = state, ["@s/core/config"] = {State = config},
		["@s/services"] = {RunService = {PreSimulation = {Wait = waitStep}}},
		["@s/movement/walk"] = {Stopped = function() return state.cancel or humanoid.Health == 0 end},
	}
	local world = {
		Raycast = function() if mode=="noFloor" and tick>0 then return nil end return {Position = Vector3.zero, Normal = Vector3.yAxis} end,
		GetPartsInPart = function(_, body)
			return if mode == "blocked" or mode == "wallstop" or body.CFrame.Position.X == 4 then {true} else {}
		end,
	}
	local chunk = assert(loadstring(source))
	local warnings = 0
	setfenv(chunk, setmetatable({
		Vector3 = Vector3, CFrame = CFrame, Enum = r.Enum, workspace = world,
		require = function(name) return assert(mocks[name], name) end,
		RaycastParams = {new = function() return {} end}, OverlapParams = {new = function() return {} end},
		warn = function(_, err) assert(string.find(err, "simulated failure", 1, true), err) warnings += 1 end,
	}, {__index = getfenv()}))
	route = chunk()
	local path = {{Position = Vector3.new(4, 0, 50)}, {Position = Vector3.new(8, 0, 0)}}
	local impact = fast or mode == "outside" or mode=="noFloor" or mode == "pass" or mode == "r6" or mode=="boss" or mode=="steer" or mode=="field"
	local success = impact or mode == "glider" or mode == "quiet" or mode == "reduced"
	if mode=="field" or mode=="cancelField" then
		config.route_tween,config.boss_rush=false,false
		assert(route.ToField(path[2].Position,function() return mode=="field" or tick<3 end)==success)
		assert(not config.route_tween and not config.boss_rush)
	elseif mode=="steer" then
		config.boss_rush=true
		assert(route.ToBoss(path[2].Position,function() return true end,function(goal)
			if tick<=6 then return Vector3.new(8+tick%2,0,0) end
		end))
	elseif mode=="boss" or mode=="lost" then
		config.route_tween,config.boss_rush=false,true
		assert(route.ToBoss(path[2].Position,function() return mode=="boss" or tick<3 end)==success)
		assert(not config.route_tween)
	else
		assert(route.Run(character, humanoid, root, path, 1, 2) == success, mode)
	end
	assert(closed == 1, mode)
	assert(impacts == (if impact then 1 else 0), mode)
	assert(root.CanCollide and not accessory.CanCollide and hat.CanCollide and not added, mode)
	assert(humanoid.AutoRotate == (mode ~= "off") and warnings == (if mode == "error" then 1 else 0))
	if fast then assert(tick == 8, mode) end
	local position = root.CFrame.Position
	assert(position.Y == 3 and position.X == (if success then 8 elseif mode == "blocked" or mode == "wallstop" then 0 else 2), mode)
end
for _, mode in {"noFloor","outside","glider","quiet","reduced","pass", "max", "cap", "off", "stop", "death", "respawn", "error", "blocked", "unload", "r6", "wallstop"} do scenario(mode) end
scenario("steer")
scenario("boss")
scenario("lost")
scenario("field")
scenario("cancelField")
print("Route Tween passed 22 simulations")

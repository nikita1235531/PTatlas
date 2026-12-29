local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local V = roblox.Vector3
local cave = V.new(273,25270,-785)
local glue = cave + V.xAxis * 20
local root = {Position=V.zero, AssemblyLinearVelocity=V.zero}
local items, config = {}, {route_tween=true}
local state = {Root=root, Context={}, Humanoid={}}
local prompt, teleport, protected = true, true, false
local used, walked, clock = 0, 0, 0
local platform = {Position=V.new(80,30,10), IsA=function() return true end}
local world = {
	Toys={FindFirstChild=function(_,name)
		assert(name=="Gummy Bee Claimer")
		return {FindFirstChild=function() return platform end}
	end},
	GetServerTimeNow=function() return 100 end,
	NPCs={["Gummy Bear"]={Platform={Position=cave}}},
}
local modules = {
	["@s/types"]={}, ["@s/state"]=state, ["@s/core/config"]={State=config},
	["@s/listeners/state"]={Items=items}, ["@s/movement/shops"]={GummyBearShop=cave},
	["@s/services"]={
		RunService={Heartbeat={Wait=function() clock+=1 return 1 end}},
		WaitWhile=function(test) return not test() end,
	},
	["@s/tasks/main/2.menus"]={Dialog={Visible=true}, DoDialog=function() root.Position=V.zero return true end},
	["@s/features/economy"]={Protected=function() return protected end},
	["@s/remotes"]={
		Cache=function() return {PlayerActiveTimes={},Eggs={Gumdrops=5},Accessories={"Gummy Mask"}} end,
		Button=function() assert(root.Position==cave) end,
		Event={PlayerActivesCommand=function(cmd)
			assert(cmd.Name=="Gumdrops" and items.GummyBee)
			used+=1
			if teleport then root.Position=cave end
		end},
	},
	["@s/movement/pathfinding"]={Pathfind=function(pos,name)
		assert((root.Position-pos).Magnitude<500)
		assert(name=="Gummy Bee Claimer" or name=="Gummy Bear")
		root.Position=pos
		return true
	end},
	["@s/movement/walk"]={
		Stopped=function() return false end, WaitUntilLanded=function() return true end,
		Jump=function() items.GummyBee=if prompt then clock else nil end,
		WalkTo=function(_,_,pos)
			assert(pos==glue and (root.Position-glue).Magnitude<500)
			walked+=1
			root.Position=pos
			return true
		end,
	},
}
local loadMovement=assert(loadstring(fs.readFile("src/movement/init.luau")))
setfenv(loadMovement,setmetatable({
	require=function(name) return assert(modules[name],name) end,
	workspace=world, Vector3=V, Enum=roblox.Enum, RaycastParams={new=function() return {} end},
	os={clock=function() return clock end},
},{__index=getfenv()}))
local movement=loadMovement()
local function visit() return movement.Move(glue,"Glue Dispenser",nil,true) end
assert(visit() and used==1 and walked==1)
assert(visit() and used==1 and walked==2)
assert(movement.GummyLeave() and root.Position==V.zero)
prompt=false
assert(not visit() and used==1)
prompt,protected=true,true
assert(not visit() and used==1)
protected,teleport=false,false
assert(not visit() and used==2 and walked==2)
config.route_tween,teleport=false,true
assert(visit() and used==3 and walked==3)
print("Gummy Bee portal, prompt, reserves, failed teleport, exit and walking passed")

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local now,run,watch=0
local state={Root={Position=V.zero},Context={},Task1={Name="guiding"},Active=true}
local cfg={autofarm=true,puffs_enabled=true,puffs_min_time=30,puffs_min_lvl=1,puffs_max_lvl=15,
	puffs_min_rarity="Common",puffs_fields_bl={},puffs_priority_fields={}}
local function puff(x)
	local stem={IsA=function(_,name) return name=="BasePart" end,
		GetPivot=function() return {Position=V.new(x,2,0)} end}
	return {Parent=true,Name="Lv. 8 Rare Puffshroom 1:15",
		FindFirstChild=function() return stem end,GetDescendants=function() return {} end}
end
local far,near=puff(100),puff(35)
local folder={GetChildren=function()
	local list={}
	for _,obj in {far,near} do if obj.Parent then table.insert(list,obj) end end
	return list
end}
local modules={
	["@s/core/manager"]={EnabledTasks={},Add=function(_,fn) run=fn end,Priorities={combo=10}},
	["@s/core/config"]={State=cfg,Subscribe=function() end},
	["@s/state"]=state,["@s/listeners/state"]={Items={}},
	["@s/movement/field"]={Find=function() return "Rose" end,FieldNames={Rose=true},Set=function(k) state.FieldName=k end},
	["@s/remotes"]={InRoboRound=function() return false end,GetBuffTile=function() end},
	["@s/features/opportunities"]=require("../../src/features/opportunities"),
	["@s/core/listeners"]={Add=function() end},
	["@s/services"]={RunService={Heartbeat={Connect=function(_,fn) watch=fn end},
		PreRender={Wait=function() now+=0.05 assert(now<10) return 0.05 end}}},
}
local function load(path)
	local fn=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(fn,setmetatable({Vector3=V,require=function(k) return assert(modules[k],k) end,
		workspace={FindFirstChild=function(_,key) if key=="Puffshrooms" then return folder end end},
		os={clock=function() return now end}},{__index=getfenv()}))
	return fn()
end
load("tasks/main/14.guiding")
local guiding=run
local c=state.Context
local function tick()
	table.clear(c)
	return guiding(c)
end
assert(tick()=="farm" and c.Origin.X==35 and c.CenterFarm and c.Range==12)
state.Humanoid={Health=100,WalkSpeed=25,Move=function(_,v) state.Root.Position+=v*1.25 end}
modules["@s/tasks/farm/center_walk"]=load("tasks/farm/center_walk")
modules["@s/tasks/farm/check_range"]=load("tasks/farm/check_range")
load("tasks/farm/10.center")
assert(run(c) and math.abs(state.Root.Position.X-35)<2)
near.Name="Lv. 8 Rare Puffshroom 0:09"
far.Name="Level 12 Mythic Puffshroom 1:00"
assert(tick()=="farm" and c.Origin.X==35)
near.Parent=nil
watch()
assert(c.Cancelled)
assert(tick()=="farm" and c.Loot and c.IgnoreFlower and c.Origin.X==35)
now+=3.1
assert(tick()=="farm" and not c.Loot and c.Origin.X==100)
far.Parent=nil
assert(tick()==true and not c.Loot)
print("Nearest stem, independent center walk, finish under threshold, local drops and retarget passed")

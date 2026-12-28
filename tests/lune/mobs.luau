local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local drops=0
local now,run,moves,walks=0,nil,0,0
local pos=V.new(40,0,40)
local spawn={Name="Ladybug Bush",FindFirstChild=function() end,IsA=function() return true end,GetPivot=function() return {Position=pos} end}
local folder={GetChildren=function() return {spawn} end}
local mob={Name="Ladybug (Lvl 2)",FindFirstChild=function(_,name) if name=="HumanoidRootPart" then return {Position=pos} end end,GetPivot=spawn.GetPivot}
local cfg={autofarm=true,ladybug=false}
local mobs={}
local state={Root={Position=V.zero},Humanoid={Health=100,Move=function(_,v) if v.Magnitude>0 then walks+=1 end end}}
local mods={
	["@s/features/rewards"]=function(_,origin,field,scatter) assert(origin==pos and field=="X" and not scatter) drops+=1 end,
	["@s/core/manager"]={Add=function(_,fn) run=fn end,EnabledTasks={}},
	["@s/state"]=state,["@s/core/config"]={State=cfg},
	["@s/movement/field"]={FieldNames={X=true},Find=function() return "X" end},
	["@s/movement"]={Move=function(p) moves+=1 state.Root.Position=p mobs[mob]=true return true end},
	["@s/remotes"]={IsMobReady=function(name) return name==spawn.Name end},
	["@s/listeners/state"]={Items={Mob=mobs,LastKill={}}},["@s/services"]={LocalPlayer={}},
}
local chunk=assert(loadstring(fs.readFile("src/tasks/main/24.monsters.luau")))
setfenv(chunk,setmetatable({require=function(k) return assert(mods[k]) end,Vector3=V,
	workspace={FindFirstChild=function() return folder end},os={clock=function() return now end},
	task={wait=function(dt) now+=dt mobs[mob]=nil end}},{__index=getfenv()}))
chunk()
assert(run({}) and moves==0)
cfg.ladybug=true now=5
assert(not run({}) and moves==1 and walks==1)
now=11
assert(run({}) and moves==1)
print("Monster opt-in, travel, engagement and cooldown passed")
local territory={IsA=spawn.IsA,GetPivot=function() return {Position=pos} end}
spawn.GetPivot=function() error("Use the territory when available") end
spawn.FindFirstChild=function(_,name)
	if name=="Territory" then return {IsA=function(_,s) return s=="ObjectValue" end,Value=territory} end
end
cfg.beetle=true
spawn.Name="King Beetle Cave"
now=70
assert(run({}) and moves==1)
spawn.Name="Ladybug Bush"
now=80
assert(not run({}) and moves==2 and walks==2)
print("Spawn territory and boss separation passed")
assert(drops==2)

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local drops=0
local expected
local onWait
local now,run,moves,walks=0,nil,0,0
local pos=V.new(40,0,40)
local spawn={Name="Ladybug Bush",FindFirstChild=function() end,IsA=function() return true end,GetPivot=function() return {Position=pos} end}
local folder={GetChildren=function() return {spawn} end}
local mob={Name="Ladybug (Lvl 2)",FindFirstChild=function(_,name) if name=="HumanoidRootPart" then return {Position=pos} end end,GetPivot=spawn.GetPivot}
local cfg={autofarm=true,ladybug=false}
local mobs={}
local state={Root={Position=V.zero},Humanoid={Health=100,Move=function(_,v) if v.Magnitude>0 then walks+=1 end end}}
local mods={
	["@s/features/rewards"]=function(_,origin,field,scatter) assert(origin==(expected or pos) and field=="X" and not scatter) drops+=1 end,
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
	task={wait=function(dt) now+=dt mobs[mob]=nil if onWait then onWait() end end}},{__index=getfenv()}))
chunk()
assert(run({}) and moves==0)
local kills=mods["@s/listeners/state"].Items.LastKill
onWait=function() kills[spawn.Name]=now end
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

-- Arrive after a long flight. The spawn and combat clocks must start independently.
local function travel(p)
	moves+=1
	now+=40
	state.Root.Position=p
	return true
end
mods["@s/movement"].Move=travel
now=150
onWait=function()
	if now>=230 then kills[spawn.Name]=now end
	if now>=205 and now<230 and not (now>=210 and now<210.6) then mobs[mob]=true end
end
assert(not run({}) and moves==3 and now>=230 and now<232 and drops==3)
assert(run({}) and moves==3)
-- A stale ready timer must not send us back even if the spawner streams back in.
now=300
onWait=nil
assert(not run({}) and moves==4 and now>=360 and now<361 and drops==3)
spawn=table.clone(spawn)
now+=15
assert(run({}) and moves==4)
-- Live mobs override the stale timer without waiting for another trip.
now+=5
onWait=function() kills.Ladybug=now end
mobs[mob]=true
assert(not run({}) and moves==4 and drops==4)
-- Stop interrupts the wait without handing out loot or a new timeout.
now=500
local ctx={}
onWait=function() ctx.Cancelled=true end
assert(not run(ctx) and moves==5 and now<541 and drops==4)
now+=5
onWait=function()
	mods["@s/listeners/state"].Items.LastKill[spawn.Name]=now
end
assert(not run({}) and moves==6 and drops==5)
print("Delayed spawn, full fight, temporary loss, stale timer, live override, stop and rapid kill passed")
now+=60
onWait=nil
mobs[mob]=true
assert(not run({}) and drops==5)
-- Keep the same live target even if a closer mob appears on the other side.
now+=10
local hp={Health=10}
local function make(x,health)
	return {Name=mob.Name,FindFirstChild=function(_,name)
		if name=="Humanoid" then return health end
		if name=="HumanoidRootPart" then return {Position=pos+V.new(x,0,0)} end
	end}
end
local first,second=make(5,hp),make(-2,{Health=10})
mobs[first]=true
local ticks=0
state.Humanoid.Move=function(_,v)
	if v.Magnitude>0 then assert(v.X<0) ticks+=1 end
end
onWait=function()
	mobs[second]=true
	if ticks>=3 then hp.Health=0 end
end
expected=pos+V.new(5,0,0)
assert(not run({}) and drops==6 and ticks==3)
now+=5
assert(not run({Cancelled=true}) and drops==6)
print("Unconfirmed despawn, target lock, zero HP and pre-cancel passed")
local items=mods["@s/listeners/state"].Items
state.Humanoid.Move=function() end
state.FieldName="X"
expected=pos
for key,name in {ladybug="Ladybug",beetle="Rhino Beetle",spider="Spider",mantis="Mantis",scorpion="Scorpion",werewolf="Werewolf",aphid="Armored Aphid"} do
	table.clear(mobs)
	local hp={Health=50}
	local enemy=make(0,hp)
	enemy.Name=name.." (Lvl 5)"
	cfg[key]=true
	if key=="aphid" then items.Aphid={[enemy]={Root={Position=pos},Field="X"}} else mobs[enemy]=true end
	now+=10
	local before=drops
	onWait=function() hp.Health=0 end
	assert(not run({}) and drops==before+1,name.." missed loot")
	cfg[key]=false
end
print("Loot dispatch after confirmed kills for all seven monster switches passed")

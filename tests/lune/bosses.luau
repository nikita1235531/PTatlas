local fs=require("@lune/fs")
local r=require("@lune/roblox")
local V=r.Vector3
local script=assert(loadstring(fs.readFile("src/features/battle.luau")))
setfenv(script,setmetatable({Vector3=V},{__index=getfenv()}))
local battle=script()
local zone={Position=V.zero,Size=V.new(110,1,100)}
local field="Coconut Field"
local now,run,ticks,pickups=100,nil,0,0
local items={CrabCoconut={},Avoid={},LastKill={},WindyMob={},TokensIdMap={}}
local start=V.new(30,0,0)
local target=battle.Dodge(start,V.zero,V.zero,zone,true,items,now,42,1)
assert(target.Z>0 and target.Magnitude>26)
items.CrabCoconut[target]={End=now+0.65}
local escape=battle.Dodge(start,V.zero,V.zero,zone,true,items,now,42,1)
assert((escape-target).Magnitude>22 and escape.Magnitude>26)
items.CrabCoconut[target]=nil
local cfg={crab=true,autofarm=true,boss_tween=true,boss_speed=42,boss_loot_time=12,windy_min=1,windy_max=25}
local root={Position=start,CFrame=r.CFrame.new(start),Parent=true}
local state={Root=root,Active=true,Humanoid={Health=100,WalkSpeed=24,Move=function() end}}
local body={Position=V.zero,AssemblyLinearVelocity=V.zero}
local model={Name="Coconut Crab (Lvl 12)",Parent=true,PrimaryPart=body,FindFirstChild=function() end,FindFirstChildOfClass=function() end}
items.CocoCrab=model
local function spawn(id,age)
	local pos=V.new(-30,0,0)
	items.TokensIdMap[id]={Position=pos,Field=field,Born=now-age,End=now+20,Bucket1={[id]=pos}}
end
local onWait
local mods={
	["@s/core/manager"]={Add=function(_,fn) run=fn end,EnabledTasks={}},
	["@s/core/config"]={State=cfg,GetUpdateEvent=function() end},["@s/state"]=state,
	["@s/library/preferences"]={Text=function(v) return v end},
	["@s/features/battle"]=battle,["@s/listeners/state"]={Items=items},
	["@s/movement/field"]={Set=function() end,FieldNames={[field]=true},Find=function() return field end},
	["@s/remotes"]={InRoboRound=function() return false end,IsMobReady=function() return false end},
	["@s/movement"]={Move=function() return true end},["@s/services"]={TweenService={Create=function(_,_,_,goals)
		return {Play=function() ticks+=1 root.CFrame=goals.CFrame root.Position=root.CFrame.Position end,Cancel=function() end}
	end}},
	["@s/movement/token_walk"]={Reachable=function() return true end,Collect=function(ctx,pos,b,id)
		assert(ctx.Loot and id~=3)
		items.TokensIdMap[id]=nil
		pickups+=1
		return true
	end},
}
local function load(path)
	local fn=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(fn,setmetatable({Vector3=V,Enum=r.Enum,TweenInfo={new=function() end},
		workspace={FlowerZones={FindFirstChild=function() return zone end}},
		require=function(key) return assert(mods[key],key) end,os={clock=function() return now end,time=os.time},
		task={wait=function(dt) now+=dt assert(now<300) onWait() end}},{__index=getfenv()}))
	return fn()
end
mods["@s/features/rewards"]=load("features/rewards")
load("tasks/main/21.bosses")
local late=false
onWait=function()
	if ticks==2 and not items.LastKill.CoconutCrab then
		items.LastKill.CoconutCrab=now
		spawn(1,0) spawn(3,10)
	elseif now>103 and not late then late=true spawn(2,0) end
end
assert(run({})==false and pickups==2 and ticks==2 and late)
cfg.crab=false cfg.windy=true
items.WindyMob[model]=true
model.Name="Windy Bee (Lvl 12)"
now=170
onWait=function() if not items.LastKill["Windy Bee"] then items.LastKill["Windy Bee"]=now spawn(4,0) end end
assert(run({})==false and pickups==3)
local escaped=table.clone(model)
items.WindyMob={[escaped]=true}
onWait=function() escaped.Parent=nil spawn(5,0) end
assert(run({})==false and pickups==3)
print("Crab hazard dodge, Windy Tween, delayed drops, stale tokens and despawn without kill passed")
items.WindyMob={}
now=175
items.LastKill["Windy Bee"]=now
items.TokensIdMap[5]=nil
spawn(6,0)
onWait=function() end
assert(run({})==false and pickups==4)
assert(run({})==true and pickups==4)
print("Late kill delivery triggers a single pickup pass")
cfg.windy=false
for index,row in {{"snail","StumpSnail"},{"king_beetle","KingBeetle"},{"tunnel_bear","TunnelBear"},{"commando","Commando"},{"stick_bug","StickBug"},{"snowbear","Snowbear"}} do
	local boss=table.clone(model)
	local hp={Health=100}
	boss.FindFirstChildOfClass=function() return hp end
	items[row[2]]=if index<4 then boss else {[boss]=true}
	cfg[row[1]]=true
	now+=2
	onWait=function() hp.Health=0 end
	assert(run({})==false,row[1])
	cfg[row[1]]=false
end
print("Six additional live boss targets and HP completion passed")

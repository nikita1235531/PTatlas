local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local now=1800000000
local cfg={planters_rewards_selected={Glue=true}}
local mods={["@s/core/config"]={State=cfg},["@s/services"]={LocalPlayer={UserId=5}}}
local function load(name,env)
	local fn=assert(loadstring(fs.readFile("src/"..name..".luau")))
	local scope=env or {}
	scope.require=function(id) return assert(mods[id],id) end
	scope.os={clock=function() return now end,time=function() return now end}
	setfenv(fn,setmetatable(scope,{__index=getfenv()}))
	mods["@s/"..name]=fn()
	return mods["@s/"..name]
end
load("features/planters_core")
load("features/planter_policy")
local rewards=load("features/planter_rewards")
local store=load("features/planter_rewards_store")
local recipes=load("features/reward_recipes")
local eggs,fields={CandyPlanter=1},{["Stump Field"]=true}
local function choose(pots) return recipes.Choose(cfg,pots or {},eggs,fields) end
local name,field=choose()
assert(name=="Candy Planter" and field=="Stump Field")
local p={name=name,field=field,id=1,percent=99}
assert(recipes.Due(cfg,p) and not choose({p}))
recipes.Harvest(p)
assert(not store.History("Candy"))
p.percent=100
for i=1,3 do
	p.id=i
	recipes.Harvest(p)
	recipes.Harvest(p)
	if i<3 then assert(#store.History("Candy")==i and choose()) end
end
assert(not choose() and store.Timers().candy_glue==now)
local snapshot=rewards.New()
snapshot.Harvest("Candy",field,1,now)
local copy=rewards.New()
copy.Import(snapshot.Export())
assert(copy.History("Candy")[1]==field)
now+=7*86400
assert(choose())
local rotate=load("features/field_rotation").New()
local valid={A=true,B=true,C=true}
local function selectField(t) return rotate({"A","B","C"},30,function(f) return valid[f] end,t) end
assert(selectField(0)=="A" and selectField(29)=="A")
valid.B=false
assert(selectField(30)=="C" and selectField(60)=="A")
table.clear(valid)
assert(not selectField(61))
local sent={}
mods["@s/remotes"]={Event={PromoCodeEvent=function(code) table.insert(sent,code) end}}
local codes=load("features/codes")
assert(#codes.Safe()>0 and not codes.Redeem("Unknown"))
for _,item in codes.List do
	if not item.Safe then assert(not codes.Redeem(item.Name)) end
end
assert(#sent==0 and codes.Redeem("Wax") and not codes.Redeem("Wax") and #sent==1)

local handlers={}
local taskFn,started,looted,farms=nil,0,0,0
cfg.autofarm,cfg.roboparty,cfg.roboparty_spawn,cfg.roboparty_mobs_bl=true,true,true,{}
mods["@s/core/config"].OnChange=function() end
mods["@s/core/manager"]={Add=function(_,fn) taskFn=fn end,Cancel=function() end,CancelTask1=function() end}
mods["@s/core/listeners"]={Add=function() end,Get=function() end}
local function remote(name)
	return {OnClientEvent={Connect=function(_,fn) handlers[name]=fn end}}
end
mods["@s/remotes"]={IsBeesmas=true,Cache=function() return {} end,Events={FindFirstChild=function(self,k) return self[k] end,RoboPartyStart=remote("start"),RoboPartyEnd=remote("stop")}}
mods["@s/services"].RunService={Heartbeat={Wait=function() now+=1 end}}
mods["@s/listeners/state"]={Items={PartyCog={[1]={Pos=V.zero}}}}
mods["@s/listeners/functions/rbc_mobs"]=function() end
mods["@s/state"]={Console={Status=function() end},Root={Position=V.zero}}
mods["@s/movement/field"]={FieldNames={Rose=true},Set=function(f) assert(f=="Rose") end}
mods["@s/features/fight"]={Running=function() return true end,InRobo=function() return false end,NearestField=function() return "Rose" end,FlatDistance=function() return 0 end}
mods["@s/features/arena"]={IsReady=function() return true end,Start=function() started+=1 end}
mods["@s/features/materials"]={}
mods["@s/features/loot"]=function(field) assert(field=="Rose") looted+=1 end
mods["@s/tasks"]={Farm=function() farms+=1 handlers.stop() end}
load("tasks/main/8.roboparty")
taskFn()
assert(started==1)
handlers.start({RoundTime=10})
taskFn()
assert(farms==1 and looted==1)
print("Recipes, rotation, codes and Robo Party passed")
local services=mods["@s/services"]
local state=mods["@s/state"]
local remotes=mods["@s/remotes"]
local player=services.LocalPlayer
player.GetNetworkPing=function() return 0 end
state.Active,state.Humanoid,state.Context=true,{Health=100},{}
remotes.IsPlayerFrozen=function() return false end
mods["@s/movement/pathfinding"]={}
mods["@s/movement/walk"]={}
local watch=load("features/token_watch")
local attempts={}
mods["@s/movement"]={FarmParticle=function(_,_,_,id)
	table.insert(attempts,id)
	watch.Removed(id,true)
	return true
end}
local collect=load("features/collect",{Vector3=V})
local session=watch.Begin(V.zero,60)
watch.Spawned(1,V.new(8,0,0),10)
watch.Spawned(2,V.new(3,0,0),10)
watch.Spawned(3,V.new(1,0,0),0)
assert(collect.All(session,V.zero,20))
assert(attempts[1]==2 and attempts[2]==1 and session.Collected==2 and session.Missed==1)
state.Context.Cancelled=true
assert(not collect.All(session,V.zero,10))
state.Context.Cancelled=nil
watch.Finish()

local events={}
services.ReplicatedStorage={Events={FindFirstChild=function(_,name)
	return {OnClientEvent={Connect=function(_,fn) events[name]=fn end}}
end}}
mods["@s/features/runes"]={NearestField=function() return "Rose Field" end}
local own=load("features/anomaly_state",{Vector3=V,workspace={GetServerTimeNow=function() return now end}})
own.Start()
events.RuneActivatedEvent({UserId=6,To=V.zero})
assert(not own.IsMine("Rose Field"))
events.RuneActivatedEvent({UserId=5,To=V.zero})
assert(own.IsMine("Rose Field"))
events.BrambleAnomalyEvent({Action="Start",TimeLeft=33})
assert(own.Get("Rose Field").End==now+33)
events.BambooMinigameEvent({Action="Start",Centre=V.zero})
assert(own.Get("Bamboo Field").TokenPos.Y==31)
events.SunflowerBeamsAnomalyEvent({Action="Start",EndTime=now+50})
assert(own.Get("Sunflower Field").End==now+50)
now+=301
assert(not own.IsMine("Rose Field"))
local heartbeat
services.RunService.Heartbeat.Connect=function(_,fn)
	heartbeat=fn
	return {Disconnect=function() heartbeat=nil end}
end
player.Name,player.DisplayName="Tester","Tester"
player.CoreStats={Honey={Value=20},Pollen={Value=10}}
state.Task1,state.FieldName={Name="setfield"},"Rose"
mods["@s/movement/field"].Find=function() return "Rose" end
mods["@s/library/preferences"]={Text=function(v) return v end}
local stats={}
mods["@s/features/ai/session"]={Stats=stats}
services.HttpService={JSONEncode=function() return "{}" end}
load("features/recorder")
local test=load("features/test_run")
cfg.ai_enabled,cfg.recorder_marks,cfg.ai_mark=true,true,4
test.Toggle(true)
for i=1,62 do
	now+=1
	player.CoreStats.Pollen.Value+=5
	heartbeat()
end
assert(stats.TestMarkWeight==0 and table.concat(test.Report()," "):find("5 Pollen/s",1,true))
test.Toggle(false)
assert(heartbeat==nil and stats.TestMarkWeight==nil)
print("Present loot, rune events and recorder passed")
local phase="Start"
local clicks=0
local platform={Position=V.zero,IsA=function() return true end}
local machine={FindFirstChild=function() return platform end}
local sticker={Position=V.zero,Parent=true,IsA=function() return true end,FindFirstChildOfClass=function()
	return {MaxActivationDistance=50,MouseClick={}}
end}
local world={Toys={FindFirstChild=function() return machine end},FindFirstChild=function()
	return {GetChildren=function() return {sticker} end}
end}
services.ReplicatedStorage.Quests="quest_module"
services.ReplicatedStorage.Stickers={HiddenStickers={}}
services.WaitWhile=function(fn) return not fn() end
state.Bees=30
state.Console.Log=function() end
cfg.quest_enabled,cfg.quest_stickerseeker=true,true
mods["@s/types"]={}
mods["@s/core/config"].Subscribe=function() end
mods["@s/features/tools"]={CanWear=function() return true end,Wear=function() return true end}
mods["@s/features/reach"]=function() return true end
mods.quest_module={Progress=function()
	if phase=="Start" then return nil end
	return {{0,if phase=="Active" then 0 else 1,1}}
end}
remotes.SecureCall=function(fn) fn() end
remotes.Button=function()
	clicks+=1
	phase=if phase=="Start" then "Active" else "Start"
end
load("tasks/main/17.sticker_seeker",{workspace=world,getconnections=function()
	return {{Function=function() sticker.Parent=nil phase="Finish" end}}
end})
taskFn()
assert(clicks==1 and phase=="Active")
taskFn()
assert(not sticker.Parent and phase=="Finish")
now+=6
taskFn()
assert(clicks==2 and phase=="Start")
print("Sticker-Seeker start, pickup and hand-in passed")

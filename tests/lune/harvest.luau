local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local ready=require("../../src/features/planters").Ready
local cfg={planters_enabled=true,planters_full=false,autofarm=true,planters_method="Manual",route_tween=true}
local prefix="planters_manual_planter1_"
cfg[prefix.."harvest"]=true
cfg[prefix.."planter"]="Blue Clay Planter"
cfg[prefix.."field1"]="X"
cfg[prefix.."harvest_at_percentage"]=true
cfg[prefix.."harvest_at"]=95
cfg[prefix.."ignore_smoking"]=true
local pot={id=11,mine=true,name="BlueClay",field="X",percent=95,age=20}
assert(ready(cfg,pot))
pot.smoking=true
assert(not ready(cfg,pot))
pot.smoking=false
pot.percent=80
assert(not ready(cfg,pot))
cfg[prefix.."harvest_after_time"]=true
cfg[prefix.."time_to_harvest"]=1
pot.age=3601
assert(ready(cfg,pot))
pot.mine=false
assert(not ready(cfg,pot))
cfg.planters_method="Cycles"
cfg.planters_cycles_cycle2_planter1="Blue Clay Planter"
cfg.planters_cycles_cycle2_field1="X"
cfg.planters_cycles_cycle2_harvest_at_percentage=true
cfg.planters_cycles_cycle2_harvest_at=80
pot.mine=true
assert(ready(cfg,pot))
cfg.planters_method="Nectar"
cfg.planters_nectar_allowed_planters={["Plastic Planter"]=true}
cfg.planters_nectar_fields_bl={}
assert(not ready(cfg,pot))
cfg.planters_full=true
local status, run, elapsed, requests, confirm = "", nil, 0, 0, false
local part = {Parent=true,Position=V.new(40,2,40),IsA=function(_,s) return s=="BasePart" end}
local list = {{IsMine=true,ActorID=71,PotModel=part,GrowthPercent=1},{IsMine=false,ActorID=72,PotModel=part,GrowthPercent=1}}
local root={Position=V.zero}
local press=function() return false end
local modules={
	["@s/services"]={},
	["@s/features/planter_mobile"]=require("../../src/features/planter_mobile"),
	["@s/features/planter_input"]=function() return press() end,
	["@s/core/manager"]={Add=function(_,fn) run=fn end,Cancel=function() end},
	["@s/core/config"]={State=cfg,OnChange=function() end,GetUpdateEvent=function() return function(v) status=v end end},
	["@s/state"]={Root=root,Humanoid={Health=100,WalkSpeed=24}},
	["@s/movement/field"]={Find=function() return "X" end,Set=function() end},
	["@s/movement"]={Move=function(pos) root.Position=pos return true end},
	["@s/movement/token_walk"]={},["@s/listeners/state"]={Items={TokensIdMap={}}},
	["@s/remotes"]={PlanterRecords=function() return list end,Event={PlanterModelCollect=function(id)
		assert(id==71 and (root.Position-part.Position).Magnitude<=9)
		requests+=1
		if confirm then list[1]=nil else part.Parent=nil end
	end}},
	["@s/features/wax"]=require("../../src/features/wax"),
	["@s/features/planter_policy"]=require("../../src/features/planter_policy"),
	["@s/features/planters"]=require("../../src/features/planters"),["@s/library/preferences"]={Text=function(v) return v end},
}
local code=assert(loadstring(fs.readFile("src/tasks/main/22.planters.luau")))
setfenv(code,setmetatable({
	require=function(k) return assert(modules[k],k) end,
	debug={getupvalue=function() return list end},os={clock=function() return elapsed end},
	task={wait=function(dt) elapsed+=dt end},Vector3=V,
},{__index=getfenv()}))
local sweep=assert(loadstring(fs.readFile("src/features/planter_loot.luau")))
setfenv(sweep,getfenv(code))
modules["@s/features/planter_loot"]=sweep()
code()
run({})
assert(requests==1 and status=="Harvest unconfirmed")
part.Parent=true
elapsed=10
run({})
assert(requests==1)
local label={Text="Blue Clay Planter (100.0%)", IsA=function(_,kind) return kind=="TextLabel" end}
local bulb={IsA=part.IsA,FindFirstChildWhichIsA=function() end,
	FindFirstChild=function(self,name) if name=="TextLabel" then return label end return self end}
list[1].GrowthPercent=nil
list[1].Bulb=bulb
elapsed=31
confirm=true
run({})
assert(requests==2 and status=="Planter harvested")
elapsed=80
run({})
assert(requests==2)
print("Harvest rules, ownership, range, retry cooldown and confirmation passed")
cfg.planters_method="Manual"
cfg.pot_repeat=true
cfg[prefix.."harvest"]=false
modules["@s/features/planting"]=require("../../src/features/planting")
modules["@s/movement/field"].FieldNames={X=true}
getfenv(code).workspace={FlowerZones={FindFirstChild=function() return part end}}
modules["@s/remotes"].Cache=function() return {Eggs={BlueClayPlanter=1}} end
local plants=0
modules["@s/remotes"].Event.PlayerActivesCommand=function(request)
	assert(request.Name=="Blue Clay Planter")
	plants+=1
	list[1]={IsMine=true,ActorID=73,PotModel=part,GrowthPercent=0,Type="BlueClay"}
end
list[1]={IsMine=true,ActorID=71,PotModel=part,GrowthPercent=1,Type="BlueClay"}
elapsed=90
run({})
assert(requests==3 and plants==0)
elapsed=110
run({})
assert(plants==1 and status=="Planter planted")
elapsed=140
run({})
assert(plants==1)
cfg[prefix.."plant"]=true
list[1].Pos=part.Position
list[1].PotModel=nil
elapsed+=10
run({})
assert(plants==1,"Unloaded pot allowed a duplicate planting request")
list[1]=nil
elapsed+=10
getfenv(code).task.wait=function(dt)
	elapsed+=dt
	list[1]={IsMine=true,Active=true,Type="BlueClay",Pos=part.Position,ActorID=73}
end
run({})
assert(plants==1,"Actor streamed in during approach")
cfg[prefix.."plant"]=false
print("Confirmed full harvest followed by one reusable replant passed")
-- Simulate streamed replacement, a dropped request, temporary disappearance and delayed loot.
cfg.pot_repeat=false
cfg[prefix.."harvest"]=true
local env=getfenv(code)
local function mature()
	return {IsMine=true,ActorID=77,PotModel=part,GrowthPercent=1,Type="BlueClay"}
end
list[1]=mature()
local first,second,looted
local items=modules["@s/listeners/state"].Items.TokensIdMap
local walker=modules["@s/movement/token_walk"]
walker.Reachable=function() return true end
walker.Collect=function(_,_,_,id) looted=id items[id]=nil end
modules["@s/remotes"].Event.PlanterModelCollect=function(id)
	assert(id==77 and (root.Position-part.Position).Magnitude<=8)
	if not first then first=elapsed else assert(not second) second=elapsed end
end
local replacement={Parent=true,Position=part.Position,IsA=part.IsA}
elapsed=200
env.task.wait=function(dt)
	elapsed+=dt
	if not first then list[1].PotModel=replacement
	elseif not second then
		if elapsed-first<0.25 then list[1]=nil else list[1]=mature() end
	elseif elapsed-second>0.5 then
		list[1]=nil
		if elapsed-second>4 and not looted then items[42]={Position=part.Position,Field="X",Born=elapsed,End=elapsed+10,Bucket1={[42]=true}} end
	end
end
assert(run({})==false)
assert(first>=200.5 and second-first>=5 and looted==42 and status=="Planter harvested")
local ctx={}
list[1]=mature()
elapsed=250
env.task.wait=function(dt) elapsed+=dt ctx.Cancelled=true end
assert(run(ctx)==false and elapsed<251)
print("Replaced planter part, dropped request, delayed loot and cancellation passed")
local keyCount,direct=0,0
elapsed=300
env.task.wait=function(dt) elapsed+=dt end
modules["@s/remotes"].Event.PlanterModelCollect=function() direct+=1 list[1]=nil end
press=function() keyCount+=1 list[1]=nil return true end
assert(run({})==false and keyCount==1 and direct==0 and status=="Planter harvested")
elapsed=350
list[1]=mature()
press=function() keyCount+=1 return true end
assert(run({})==false and keyCount==2 and direct==1 and status=="Planter harvested")
elapsed=400
list[1]=mature()
press=function() error("Input unavailable") end
assert(run({})==false and direct==2 and status=="Planter harvested")
print("Confirmed E, no double activation, unconfirmed E and missing input fallback passed")
-- Client records use Pos, BulbPart, Collecting and PlanterModelCollect.
local remote=modules["@s/remotes"]
local originalPos=part.Position
local function newPot()
	local p=mature()
	bulb.Parent=true
	p.BulbPart=bulb
	p.Pos=originalPos
	p.PotModel=nil
	p.Active=true
	return p
end
-- BlueStacks can retain the actor and position while streaming out its mesh.
cfg.perf_mode="BlueStacks"
elapsed=450
list[1]=newPot()
list[1].BulbPart=nil
local mobileCalls=0
remote.LocalPlanters=function() return list[1] end
remote.PromptCollect=function(id)
	assert(id==77 and not list[1].Collected)
	mobileCalls+=1
	list[1].Collected=true
end
press=function() keyCount+=1 end
env.task.wait=function(dt)
	elapsed+=dt
	if mobileCalls>0 and elapsed>462 then list[1].Active=false end
end
assert(run({})==false and mobileCalls==1 and keyCount==2 and direct==2)
assert(elapsed>=462 and status=="Planter harvested")
cfg.perf_mode="Standard"
modules["@s/services"].UserInputService={TouchEnabled=true}
list[1]=newPot()
elapsed=480
env.task.wait=function(dt) elapsed+=dt end
remote.PromptCollect=function() error("touch action unavailable") end
assert(run({})==false and direct==3 and keyCount==2 and status=="Planter harvested")
modules["@s/services"].UserInputService=nil
remote.PromptCollect=nil
print("BlueStacks mesh streaming, delayed confirmation and touch fallback passed")
list[1]=newPot()
elapsed=500
local last,starts=nil,0
press=function() error("Wrong actor") end
remote.LocalPlanters=function() return {ActorID=99} end
remote.InRoboRound=function() return true end
remote.Event.PlanterModelCollect=function(id)
	assert(id==77)
	starts+=1
	last=elapsed
	list[1].Collecting={}
end
assert(run({})==true and starts==0)
remote.InRoboRound=function() return false end
elapsed=505
env.task.wait=function(dt)
	elapsed+=dt
	if last and elapsed-last>9 then list[1]=nil end
end
assert(run({})==false and starts==1 and elapsed>=518 and status=="Planter harvested")
list[1]=newPot()
list[1].GrowthPercent=0.96
label.Text="Blue Clay Planter (96.0%)"
last=nil
elapsed=550
local asked=0
remote.PromptCollect=function(id) assert(id==77) asked+=1 end
assert(run({})==false and asked==1 and starts==1)
print("Game record layout, guarded early harvest, Robo Bear and nine-second collection passed")

cfg.planters_rewards_enabled=true
modules["@s/library/preferences"].Extra={}
modules["@s/services"].LocalPlayer={UserId=1}
env.os.time=function() return 500 end
remote.InRoboRound=function() return true end
elapsed=700
assert(run({})==true)
print("Monthly reward forecast does not abort planter task")
local saves=0
modules["@s/library/preferences"].Save=function() saves+=1 end
cfg.planters_full=false
cfg[prefix.."harvest"]=false
cfg.planters_rewards_caustic=true
cfg.planters_rewards_caustic_fields={X=true}
cfg.planters_rewards_caustic_p={["Blue Clay Planter"]=true}
label.Text="Blue Clay Planter (100.0%)"
list[1]=newPot()
list[1].ActorID=85
local sent,robo=0,false
elapsed=800
remote.InRoboRound=function() return robo end
env.task.wait=function(dt) elapsed+=dt end
remote.Event.PlanterModelCollect=function() error("Unexpected fallback") end
press=function() sent+=1 list[1]=nil return true end
remote.LocalPlanters=function() return {ActorID=85} end
assert(run({})==false and sent==1 and saves==1)
do
	local previousCache,previousPress=remote.Cache,press
	local cancel,wax={},0
	cfg.wax_interval=30
	remote.Cache=function() return {Eggs={CausticWax=wax}} end
	list[1]=newPot()
	list[1].ActorID=85
	list[1].GrowthPercent=0.90
	elapsed+=8
	assert(run({})==true and sent==1,"Stale 100% label overrode actual growth")
	list[1].GrowthPercent=1
	press=function()
		wax+=1
		items[51]={Bucket1={[51]=true},Position=part.Position,Field="X",Born=elapsed,End=elapsed+30}
		list[1]=nil
		return true
	end
	env.task.wait=function(dt) elapsed+=dt if wax>0 then cancel.Cancelled=true end end
	elapsed+=8
	assert(run(cancel)==false and wax==1 and saves==1)
	root.Position=V.new(300,0,0)
	local previousCollect=walker.Collect
	walker.Collect=function(c,pos,b,id)
		assert(c.Loot and (root.Position-pos).Magnitude<=40)
		previousCollect(c,pos,b,id)
	end
	env.task.wait=function(dt) elapsed+=dt end
	for i=1,3 do elapsed+=2 run({}) end
	assert(saves==2 and wax==1 and not items[51])
	assert(modules["@s/library/preferences"].Extra.wax_1.caustic==500+30*86400)
	walker.Collect=previousCollect
	remote.Cache,press=previousCache,previousPress
end
cfg.planters_rewards_enabled=false
cfg.planters_full=true
list[1]=newPot()
list[1].ActorID=85
elapsed=900
env.task.wait=function(dt) elapsed+=dt robo=true end
assert(run({})==false and sent==1 and list[1])
print("Monthly-only harvest and Robo transition passed")
robo=false
cfg.quest_enabled,cfg.quest_planters,cfg.planters_enabled=true,true,false
cfg.quest_allowed_planters={["Blue Clay Planter"]=true}
cfg.quest_planters_ignore_smoking=true
local goals={{Type="Planter Tokens",Field="X"}}
modules["@s/features/quests"]={State={Planters=goals},Refresh=function() end}
env.task.wait=function(dt) elapsed+=dt end
list[1].Smoking=true
elapsed=950
assert(run({})==true and sent==1)
list[1].Smoking=false
elapsed+=2
assert(run({})==false and sent==2)
goals[1]={Type="Planter Nectar",NectarType="Comforting"}
local field=modules["@s/movement/field"]
field.FieldNames={["Bamboo Field"]=true}
field.Find=function() return "Bamboo Field" end
elapsed+=5
assert(run({})==false and list[1] and plants==2)
print("Standalone quest harvest, smoke protection and planting passed")
-- Reload the scheduler with the same persisted per-player settings.
cfg.planters_method,cfg.pot_repeat,cfg.planters_enabled="Cycles",true,true
cfg.quest_enabled=false
cfg.planters_full=false
local prefix1="planters_cycles_cycle1_"
cfg[prefix1.."planter1"]="Blue Clay Planter"
cfg[prefix1.."field1"]="Bamboo Field"
cfg[prefix1.."harvest_after_time"]=true
cfg[prefix1.."time_to_harvest"]=1
cfg.planters_cycles_cycle2_field1="X"
local wall=20000
env.os.time=function() return wall end
local function reload()
	local f=assert(loadstring(fs.readFile("src/tasks/main/22.planters.luau")))
	setfenv(f,env)
	f()
end
list[1]=nil
reload()
elapsed+=10
assert(run({})==false and plants==3)
local book=modules["@s/library/preferences"].Extra.cycle_1
assert(book.cycle==2 and book.active==1 and book.started==wall)
wall+=3590
elapsed+=10
reload()
assert(run({})==true and plants==3)
local timer
modules["@s/core/config"].GetUpdateEvent=function(id)
	if id=="pot_eta" then return function(value) timer=value end end
end
modules["@s/state"].RefreshPlanterTimers()
assert(timer:find("00:00:10",1,true),timer)
wall+=11
elapsed+=5
local prompts=0
remote.PromptCollect=function() prompts+=1 end
assert(run({})==false and prompts==1)
print("Cycle resume, timed threshold and live forecast passed")
local old=prompts
list[1].ActorID=992
list[1].GrowthPercent=0.01
list[1].PlantedAt=wall-71
env.workspace.GetServerTimeNow=function() return wall end
reload()
elapsed+=10
assert(run({}) and prompts==old)
modules["@s/state"].RefreshPlanterTimers()
assert(timer:find("00:58:49",1,true),timer)
print("Replacement cycle pot keeps its own age")

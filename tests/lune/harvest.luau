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
	["@s/features/planter_input"]=function() return press() end,
	["@s/core/manager"]={Add=function(_,fn) run=fn end,Cancel=function() end},
	["@s/core/config"]={State=cfg,OnChange=function() end,GetUpdateEvent=function() return function(v) status=v end end},
	["@s/state"]={Root=root,Humanoid={Health=100}},
	["@s/movement/field"]={Find=function() return "X" end,Set=function() end},
	["@s/movement"]={Move=function(pos) root.Position=pos return true end},
	["@s/movement/token_walk"]={},["@s/listeners/state"]={Items={TokensIdMap={}}},
	["@s/remotes"]={Event={PlanterModelCollect=function(id)
		assert(id==71 and (root.Position-part.Position).Magnitude<=9)
		requests+=1
		if confirm then list[1]=nil else part.Parent=nil end
	end}},
	["@s/features/planters"]={Ready=ready},["@s/library/preferences"]={Text=function(v) return v end},
}
local code=assert(loadstring(fs.readFile("src/tasks/main/22.planters.luau")))
setfenv(code,setmetatable({
	require=function(k) return assert(modules[k],k) end,
	debug={getupvalue=function() return list end},os={clock=function() return elapsed end},
	task={wait=function(dt) elapsed+=dt end},Vector3=V,
},{__index=getfenv()}))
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
		if elapsed-second>4 and not looted then items[42]={Position=part.Position,Field="X"} end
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

local selectPot=require("../src/features/planting")
local policy=require("../src/features/field_policy")
local groups={
	ListRed=function() return {"Rose"} end,
	ListWhite=function() return {"Spider"} end,
	ListBlue=function() return {"Bamboo"} end,
}
local cfg={theme="Ultra Black",theme_field=true,field="Bamboo",autofarm=true}
assert(policy.Theme(cfg,"Rose",groups)=="Dark")
assert(policy.Theme(cfg,"Spider",groups)=="Gummy")
assert(policy.Theme(cfg,nil,groups)=="Standard")
assert(policy.Theme(cfg,"Mixed",groups)=="Ultra Black")
cfg.theme_field=false
assert(policy.Theme(cfg,"Rose",groups)=="Ultra Black")
local fields={Rose=true,Spider=true,Bamboo=true}
local tiles={
	["Rose Boost"]={TimerStart=5,TimerDur=50},
	["Spider Boost"]={TimerStart=10,TimerDur=15},
	["Bamboo Boost"]={TimerStart=12,TimerDur=1},
	["Locked Boost"]={TimerStart=14,TimerDur=10},
}
local function get(name) return tiles[name] end
assert(policy.Boost(fields,get,15)=="Spider")
assert(policy.Boost(fields,get,25)=="Rose")
assert(policy.Boost(fields,get,55)==nil)
local eggs={BlueClayPlanter=1,PaperPlanter=3}
local key="planters_manual_planter1_"
cfg.planters_method="Manual"
cfg.pot_repeat=true
cfg[key.."harvest"]=true
cfg[key.."planter"]="Blue Clay Planter"
cfg[key.."field1"]="Rose"
cfg[key.."field2"]="Spider"
local function choose(list,cursor)
	return selectPot(cfg,list,eggs,fields,function(n) return if n=="Comforting" then 0 else 36000 end,cursor or {})
end
local name,field,i,index=choose({})
assert(name=="Blue Clay Planter" and field=="Rose" and i==1 and index==2)
assert(select(2,choose({},{[i]=index}))=="Spider")
assert(select(2,choose({{field="Rose",name="Plastic"}}))=="Spider")
assert(choose({{field="Bamboo",name="BlueClay"}})==nil)
assert(choose({{},{},{}})==nil)
cfg[key.."planter"]="Paper Planter"
assert(choose({})==nil)
cfg[key.."plant"]=true
assert(choose({})=="Paper Planter")
cfg.planters_method="Nectar"
cfg.pot_all=true
cfg.planters_nectar_fields_bl={}
fields["Dandelion Field"],fields["Rose Field"]=true,true
assert(select(2,choose({}))=="Dandelion Field")
cfg.planters_nectar_fields_bl["Dandelion Field"]=true
assert(select(2,choose({}))=="Rose Field")
cfg.planters_method="Cycles"
cfg.planters_cycles_cycle1_planter1="Blue Clay Planter"
cfg.planters_cycles_cycle1_field1="Bamboo"
assert(select(2,choose({}))=="Bamboo")
print("Field themes, active boost selection, planter inventory, manual rotation, nectar and cycles passed")
cfg.planters_cycles_cycle1_planter2="Plastic Planter"
cfg.planters_cycles_cycle1_field2="Rose"
eggs.PlasticPlanter=1
local _,_,cycle,first=choose({})
assert(cycle=="cycle" and first==1)
local secondPot,_,_,nextCycle=choose({{name="Blue Clay",field="Bamboo"}},{cycle=first})
assert(secondPot=="Plastic Planter" and nextCycle==2)
cfg.planters_method="Nectar"
cfg.planters_nectar_fields_bl={}
cfg.pot_targets=true
cfg.planters_nectar_comforting_target=50
cfg.planters_nectar_motivating_target=0
local function plan(hours, now)
	return selectPot(cfg,{},eggs,fields,function() return hours*3600 end,{harvested={["Dandelion Field"]=10}},now)
end
assert(plan(12,4000)==nil)
assert(plan(11,100)==nil)
assert(select(2,plan(11,3700))=="Dandelion Field")
cfg.planters_nectar_ignore_field_degradation=true
assert(select(2,plan(11,100))=="Dandelion Field")
print("Nectar targets, disabled nectar and field rest passed")

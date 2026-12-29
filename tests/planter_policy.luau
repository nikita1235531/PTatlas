local policy=require("../src/features/planter_policy")
local rules=require("../src/features/planters")
local choose=require("../src/features/planting")
local cfg,actions={},{}
local config={OnChange=function(id,f) actions[id]=f end,Set=function(id,v,silent) assert(silent) cfg[id]=v end}
policy.Bind(config,function() end)
for name,first in {Red="invigorating",Blue="comforting",White="satisfying"} do
	actions.planters_nectar_preset(name)
	assert(cfg["planters_nectar_"..first.."_p"]==1 and cfg["planters_nectar_"..first.."_min"]==18)
end
actions.planters_nectar_preset("White")
actions.planters_nectar_preset("Red",nil,true)
assert(cfg.planters_nectar_satisfying_p==1)
actions.planters_nectar_refreshing_min()
assert(cfg.planters_nectar_preset=="Custom")
local types={Candy={GrowthMultipliers={Zones={["Rose Field"]=3},Colors={Blue=2}},NectarMultipliers={Comforting=2}}}
local colors={["Bamboo Field"]="Blue"}
local allowed={["Candy Planter"]=true,["Plastic Planter"]=true}
local fields={["Bamboo Field"]=true,["Dandelion Field"]=true,["Rose Field"]=true,["Stump Field"]=true}
local eggs={CandyPlanter=1,PlasticPlanter=1}
local function quest(q,list)
	return policy.ChooseQuest({q},allowed,list or {},eggs,fields,types,colors)
end
local goal={Type="Planter Items",Item="Glue"}
local name,zone=quest(goal)
assert(zone=="Stump Field" and name=="Candy Planter")
assert(not quest(goal,{{name="Candy",field="Stump Field"}}))
assert(not quest({Type="Planter Items",Item="Unknown"}))
name,zone=quest({Type="Planter Nectar",NectarType="Comforting"})
assert(zone=="Bamboo Field" and name=="Candy Planter")
name,zone=quest({Type="Planter Tokens",Planter="Candy Planter"})
assert(zone=="Rose Field")
local settings={planters_enabled=true,planters_method="Nectar",pot_repeat=true,
	planters_nectar_allowed_planters=allowed,planters_nectar_fields_bl={}}
assert(policy.Validate(settings))
settings.planters_nectar_comforting=true
assert(not policy.Validate(settings))
name,zone=choose(settings,{},eggs,fields,function() return 0 end,{},0,function(p,f,n)
	return policy.Score(policy.Metadata(types,p),f,colors,n)
end)
assert(name=="Candy Planter" and zone=="Bamboo Field")
settings.planters_nectar_harvest_atpercentage=true
settings.planters_nectar_harvest_at=85
settings.planters_nectar_harvest_after_time=true
settings.planters_nectar_time_to_harvest=2
local pot={name=name,field=zone,age=7150,percent=75}
assert(rules.ETA(settings,pot,0.1,false)==50)
assert(rules.ETA(settings,pot,0.1,true)==250)
pot.age=100
assert(rules.ETA(settings,pot,0.1,false)==100)
print("Planter multipliers, presets, quest sources, validation and timers passed")
settings.planters_nectar_harvest_atpercentage=false
assert(rules.ETA(settings,pot,1,false)==7100)
settings.planters_full=true
assert(rules.ETA(settings,pot,1,false)==25)
local q={Type="Planter Nectar",NectarType="Comforting",Progress={0,10,1010}}
types.Candy.MaxGrowth=500
local growing={{name="Candy Planter",field="Bamboo Field"}}
assert(not quest(q,growing))
q.Progress[3]=1011
assert(quest(q,growing)=="Plastic Planter")
print("Timed-only harvest and partial nectar coverage passed")
local plenty="The Planter Of Plenty"
settings.planters_nectar_allowed_planters={[plenty]=true}
eggs.PlentyPlanter=1
assert(choose(settings,{},eggs,fields,function() return 0 end,{},0)==plenty)
assert(not choose(settings,{{name="Plenty",field="Rose Field"}},eggs,fields,function() return 0 end,{},0))
settings.planters_method="Manual"
assert(choose(settings,{},eggs,fields,nil,{replant={plenty="Bamboo Field"}},0)==plenty)

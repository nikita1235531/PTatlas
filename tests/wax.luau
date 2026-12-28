local W=require("../src/features/wax")
local cfg={planters_rewards_caustic=true,planters_rewards_caustic_p={["Blue Clay Planter"]=true},
	planters_rewards_caustic_fields={Rose=true,Bamboo=true},wax_interval=30,pot_rest=60}
local book={}
local eggs={BlueClayPlanter=1}
local now=100000
local function choose(list) return W.Choose(cfg,book,list,eggs,{Rose=true,Bamboo=true},now) end
local pot,field=choose({})
assert(field=="Bamboo" and not choose({{name="BlueClay",field="Rose"}}))
assert(W.Record(cfg,book,pot,field,eggs,eggs,now)=="")
assert(select(2,choose({}))=="Rose")
assert(W.Record(cfg,book,"BlueClay","Rose",eggs,{CausticWax=1},now)=="CausticWax")
assert(not choose({}))
now+=30*86400
assert(choose({})==pot)
print("Wax field rotation, inventory confirmation and reward cooldown passed")

local O=require("../src/features/offering")
local cfg={windshrine_item="Blue Extract",windshrine_amount=2,shrine_cap=4,shrine_reserve=10,supply_reserve=2,locked_materials={},
	condenser_nectars={Motivating=true,Comforting=true},condense_hours=18}
local inventory={BlueExtract=12}
assert(O.Donation(cfg,inventory,2)=="Blue Extract")
assert(not O.Donation(cfg,inventory,3))
cfg.locked_materials["Blue Extract"]=true
assert(not O.Donation(cfg,inventory,0))
cfg.locked_materials={}
assert(not O.Donation(cfg,{BlueExtract=11},0))
cfg.windshrine_amount=0.5
assert(not O.Donation(cfg,inventory,0))
local function get(n) return {TimerStart=1,TimerDur=if n=="Comforting Nectar" then 72000 else 69000} end
assert(O.Nectar(cfg,get,10)=="Comforting")
assert(not O.Nectar(cfg,get,9000))
print("Nectar minimum, donation quantity, session cap and reserves passed")

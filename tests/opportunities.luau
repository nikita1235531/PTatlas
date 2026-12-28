local P=require("../src/features/opportunities")
local cfg={puffs_min_rarity="Rare",puffs_min_time=30,puffs_min_lvl=2,puffs_max_lvl=20,puffs_priority_fields={},puffs_fields_bl={}}
local function rank(label) return P.Score(cfg,"Rose",label) end
assert(not rank("Level 8 Puffshroom 44s"))
assert(not rank("Lvl 7 Epic Puffshroom 0:29"))
assert(rank("Level 5 Epic Puffshroom 1:15")>rank("Rare Puffshroom Lvl. 12 35s"))
cfg.puffs_high_lvl_priority=true
assert(rank("Level 5 Epic Puffshroom 1:15")<rank("Rare Puffshroom Lvl. 12 35s"))
cfg.puffs_fields_bl.Rose=true
assert(not rank("Rare Puffshroom Lvl. 12 35s"))
local list={{field="Blue",NPC="A"},{field="Rose",NPC="B"},{field="Rose",NPC="C"}}
local function resolve(q) return q.field end
assert(P.Quests(list,resolve,"A",true).field=="Blue")
assert(#P.Quests(list,resolve,nil,true).rows==2)
assert(P.Quests(list,resolve,nil,false).field=="Blue")
cfg.boosters_fields_bl={Pine=true}
cfg.boosters_allowed={["Field Dice"]=true,Glitter=true}
cfg.boost_limit=1 cfg.boost_reserve=10 cfg.boosters_min=1 cfg.boosters_wanted=3 cfg.boosters_dice_time=90
local data={Eggs={FieldDice=11,Glitter=12},PlayerActiveTimes={}}
local field,level,left=P.Boost(cfg,{Rose=true,Pine=true},function() return {TimerStart=1,TimerDur=61,Combo=2} end,5)
assert(field=="Rose" and left==57 and level==2)
assert(P.Item(cfg,data,0,field,level,left,"Rose",5)=="Glitter")
assert(not P.Item(cfg,data,0,field,level,left,"Pine",5))
assert(not P.Item(cfg,data,1,nil,0,0,"Rose",5))
assert(P.Item(cfg,data,0,nil,0,0,"Rose",5)=="Field Dice")
data.Eggs.FieldDice=10
assert(not P.Item(cfg,data,0,nil,0,0,"Rose",5))
print("Puffshroom ranking, quest batching, boost targeting and resource reserves passed")

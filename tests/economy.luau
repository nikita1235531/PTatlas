local E=require("../src/features/economy")
local cfg={protect_eggs=true,egg_reserve=2,locked_materials={Oil=true},supply_reserve=5}
assert(not E.Egg(cfg,"Gifted Gold Egg",100) and not E.Egg(cfg,"Basic Egg",2) and E.Egg(cfg,"Silver Egg",3))
assert(E.Protected(cfg,"Oil",100))
assert(E.Protected(cfg,"Glue",5) and not E.Protected(cfg,"Glue",6))
assert(E.Protected(cfg,"Stinger",9,10))
cfg.recipe_1="Oil" cfg.quantity_1=2 cfg.recipe_2="Glue" cfg.quantity_2=3
assert(E.Craft(cfg,{RoyalJelly=40}):find("RoyalJelly   50 / 10"))
local report=E.Inventory({Oil=2,Glue=1},{Glue=1,Enzymes=4},true)
assert(report:find("Oil") and report:find("Enzymes") and not report:find("Glue"))
print("Inventory deltas, ingredient totals, locked supplies and eggs passed")

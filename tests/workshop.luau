local W = require("../src/features/workshop")
local E = require("../src/features/economy")
local cfg = {
	supply_reserve = 3,
	egg_reserve = 7,
	locked_materials = { ["Royal Jelly"] = true },
	recipe_1 = "Red Extract",
	recipe_2 = "Glue",
	quantity_1 = 2,
	quantity_2 = 1,
}
local eggs = { RoyalJelly = 30, Basic = 8 }
assert(W.Available(cfg, eggs, "Basic") == 1 and W.Available(cfg, eggs, "RoyalJelly") == 0)
local jobs = W.Queue(cfg)
assert(#jobs == 2 and jobs[1].Recipe == "RedExtract" and jobs[2].Count == 1)
local items = { { Category = "Eggs", Type = "RoyalJelly", Amount = 10 } }
assert(not W.CanCraft(cfg, eggs, items, 1))
cfg.locked_materials = {}
assert(W.CanCraft(cfg, eggs, items, 2) and not W.CanCraft(cfg, eggs, items, 3))
assert(E.Craft(cfg, eggs, function()
	return { Ingredients = items }
end) == "RoyalJelly   30 / 0")
local j = { mode = "Royal Jelly", left = 2, target = "Lion" }
local b = { Type = "Basic" }
assert(W.Feed(j, b, "Common") == "RoyalJelly")
assert(not W.Feed(j, b, "Event") and not W.Feed(j, b, "Mythic"))
assert(not W.Feed(j, b, "Common", true) and not W.Feed(j, b, "Common", false, true))
assert(not W.Feed(j, { Type = "Lion" }, "Legendary"))
j.mode = "Gifted Basic"
assert(W.Feed(j, b, "Common") == "RoyalJelly" and W.Feed(j, { Type = "Lion" }, "Legendary") == "Basic")
j.mode = "Mutation"
assert(not W.Feed(j, { Mutas = { Attack = 1 } }) and W.Feed(j, b) == "Bitterberry")
j.mode = "Level"
j.level = 5
assert(not W.Feed(j, { Lvl = 5 }) and W.Feed(j, { Lvl = 4 }) == "Treat")
j.left = 0
assert(not W.Feed(j, b))
assert(W.Gear({ Beequips = { Case = { { File = { T = "Hat", Q = 0.5 } } } } }) == "Case · Hat 2.50/5")
print("Workshop queue, inventory, cell protection, targets and potential passed")
local P = require("../src/features/progression")
local stage, field = P.Plan(50)
assert(stage == 5 and field == "Coconut Field")
assert(select(2, P.Plan(5)) == "Bamboo Field" and P.Plan(41) == 3)
assert(P.Find({ Collectors = { "Scissors" } }, { Scissors = true, ["Bubble Wand"] = true })[1] == "Bubble Wand")
assert(P.Affordable({ Category = "Honey", Amount = 20 }, 100, 20))
assert(not P.Affordable({ Category = "Honey", Amount = 20 }, 100, 19))
assert(not P.Affordable({ Category = "Tickets", Amount = 20 }, 100, 40))
assert(not P.Affordable({ Category = "Honey", Amount = 20 }, 100, 40, { { Type = "Eggs" } }))

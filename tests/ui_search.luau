-- Run with luau tests/ui_search.luau
const Query = require("../src/library/features/search/query")

const function match(text: string, title: string, path: string)
	const words = Query.Parse(text)
	return Query.Score(Query.Normalize(title), Query.Normalize(path), words, table.concat(words, " "))
end

assert(#Query.Parse(" \t / % . + ") == 0)
assert(match("  ФАРМ   РОСТКИ ", "Farm Sprouts", "Farming / Events"))
assert(match("ЭФФЕКТЫ", "Reduce Motion", "Settings / User Interface"))
assert(match("анимации", "Reduce Motion", "Settings / User Interface"))
assert(match("МЁД", "Session Honey", "Home"))
assert(match("рюкзак", "Backpack", "Home"))
assert(match("Боссы", "Coconut Crab", "Combat / Bosses"))
assert(match("combat crab", "Auto Kill Coconut Crab", "Combat / Bosses"))
assert(match("crab combat", "Auto Kill Coconut Crab", "Combat / Bosses"))
assert(match("convert_honey_at", "Convert Honey At", "Farming / Convert") == 0)
assert(match("field", "Field", "Farming") < match("field", "Farm In Field", "Planters"))
assert(not match("combat backpack", "Backpack", "Home"))
assert(not match("foo.*", "Clouds", "Farming"))
print("Search checks passed")

const Ru = require("../src/library/ru")
assert(Ru("Home") == "Главная")
assert(Ru("Planter 2") == "Горшок 2")
assert(Ru("custom_id") == "custom_id")
assert(match("ПЕРЕРАБОТКА", Ru("Convert Settings"), "Farming"))
assert(match("ТВИН", "Tween Твин", "Movement"))

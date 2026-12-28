-- Match the same English labels the user sees, with shortcuts for common Russian queries.
const aliases: { [string]: string } = {
	["главная"] = "home",
	["мед"] = "honey",
	["рюкзак"] = "backpack",
	["ферма"] = "farming",
	["фарм"] = "farm",
	["автофарм"] = "autofarm",
	["поле"] = "field",
	["поля"] = "field",
	["маска"] = "mask",
	["цвет"] = "color",
	["сбор"] = "collect",
	["токены"] = "token",
	["приоритеты"] = "priorit",
	["события"] = "events",
	["ростки"] = "sprout",
	["росток"] = "sprout",
	["грибы"] = "puffshroom",
	["пузыри"] = "bubble",
	["шары"] = "balloon",
	["конвертация"] = "convert",
	["движение"] = "movement",
	["огонь"] = "fire",
	["босс"] = "boss",
	["боссы"] = "boss",
	["бой"] = "combat",
	["монстры"] = "monster",
	["квесты"] = "quest",
	["задания"] = "quest",
	["игрушки"] = "toys",
	["плантеры"] = "planter",
	["горшки"] = "planter",
	["нектар"] = "nectar",
	["настройки"] = "settings",
	["интерфейс"] = "interface",
	["анимации"] = "motion",
	["эффекты"] = "motion",
	["плавность"] = "motion",
	["конфиг"] = "config",
	["вебхук"] = "webhook",
	["дискорд"] = "discord",
	["таймеры"] = "timer",
	["скрыть"] = "hide",
	["лаг"] = "lag",
	["курсор"] = "cursor",
}

const function normalize(text: string): string
	return (text:lower():gsub("[_%s%p]+", " "):gsub("^ +", ""):gsub(" +$", ""))
end

const function parse(text: string): { string }
	-- string.lower only folds ASCII in Luau.
	const folded = text:gsub(utf8.charpattern, function(char)
		const n = utf8.codepoint(char)
		if n == 0x401 or n == 0x451 then
			return "е"
		end
		if n >= 0x410 and n <= 0x42F then
			return utf8.char(n + 32)
		end
		return char
	end)
	const words = {}
	for word in normalize(folded):gmatch("%S+") do
		table.insert(words, aliases[word] or word)
	end
	return words
end

const function score(title: string, context: string, words: { string }, phrase: string): number?
	if title == phrase then
		return 0
	end
	local rank = if title:find(phrase, 1, true) == 1 then 1 else 2
	for _, word in words do
		if title:find(word, 1, true) then
			continue
		end
		if not context:find(word, 1, true) then
			return nil
		end
		rank += 2
	end
	return rank
end

return { Normalize = normalize, Parse = parse, Score = score }

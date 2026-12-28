-- Match the bilingual search index, with shortcuts for common Russian queries.
const aliases: { [string]: string } = {
	["твин"] = "tween",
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
	text = text:gsub(utf8.charpattern, function(c)
		const n = utf8.codepoint(c)
		if n == 1025 or n == 1105 then return "е" end
		return if n >= 1040 and n <= 1071 then utf8.char(n + 32) else c
	end)
	return (text:lower():gsub("[_%s%p]+", " "):gsub("^ +", ""):gsub(" +$", ""))
end

const function parse(text: string): { string }
	const words = {}
	for word in normalize(text):gmatch("%S+") do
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

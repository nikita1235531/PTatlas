const Remotes = require("@s/remotes")
const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer

export type Code = {
	read Name: string,
	read Reward: string,
	--- Only ever true when every reward is a material and none of it is a boost or a buff.
	read Safe: boolean,
	read Note: string?,
}

--rewards were compared on several sites in December 2026
--anything with a boost, a buff, a bee that boosts, or a reward the sites do not agree on has to stay `Safe = false`
const List: { Code } = {
	{ Name = "38217", Reward = "5 Tickets", Safe = true },
	{ Name = "BopMaster", Reward = "5 Tickets", Safe = true },
	{ Name = "Connoisseur", Reward = "5 Tickets", Safe = true },
	{ Name = "Crawlers", Reward = "5 Tickets", Safe = true },
	{ Name = "Roof", Reward = "5 Tickets", Safe = true },
	{ Name = "Nectar", Reward = "5,000 Honey", Safe = true },
	{ Name = "Wax", Reward = "5 Tickets, 5,000 Honey", Safe = true, Note = "may be expired" },
	{ Name = "BeesBuzz123", Reward = "Cloud Vial, 5 Bitterberries, Gumdrops", Safe = true },

	{
		Name = "FOURtunate",
		Reward = "Marshmallow Bee, 4 each of berries, seeds, Micro-Converters, Field Dice, Gumdrops, Jelly Beans, Stingers",
		Safe = false,
		Note = "boost",
	},
	{
		Name = "15MMembers",
		Reward = "Marshmallow Bee, Red Balloon, 15 each of berries, Bamboo, Rose and Coconut boosts",
		Safe = false,
		Note = "boost, needs the BSS Club group",
	},
	{
		Name = "ClubBean",
		Reward = "Magic Bean, 2 Pineapple Patch boosts",
		Safe = false,
		Note = "boost, needs the BSS Club group",
	},
	{
		Name = "ThreeBeeVee",
		Reward = "Marshmallow Bee, Loaded Dice, Mountain Top boosts",
		Safe = false,
		Note = "boost, may be expired",
	},
	{ Name = "summersmas", Reward = "Field boosts, Wealth Clocks, Super Smoothie", Safe = false, Note = "boost, may be expired" },
	{ Name = "CarmenSanDiego", Reward = "7-Pronged Cog, code buff", Safe = false, Note = "boost, may be expired" },
	{
		Name = "Cubly",
		Reward = "Bumble Bee Jelly, 10 Bitterberries, Micro-Converter, capacity buff",
		Safe = false,
		Note = "boost, may be expired",
	},
	{ Name = "Wink", Reward = "Sites do not agree on it", Safe = false, Note = "probably a boost" },
	{ Name = "1MLikes", Reward = "Sites do not agree on it", Safe = false, Note = "probably a boost" },
	{ Name = "DiscordMillion", Reward = "Sites do not agree on it", Safe = false, Note = "probably a boost" },
	{ Name = "777", Reward = "Sites do not agree on it", Safe = false, Note = "probably a boost" },
	{ Name = "LatePresents", Reward = "Sites do not agree on it", Safe = false, Note = "may be expired" },
	{ Name = "Cog", Reward = "5 Tickets", Safe = false, Note = "only on one site" },
	{ Name = "Buzz", Reward = "5,000 Honey", Safe = false, Note = "only on one site" },
	{ Name = "GumdropsForScience", Reward = "15 Gumdrops", Safe = false, Note = "only on one site" },
}

--the only thing that may ever be sent to the game
const allowed: { [string]: boolean? } = table.freeze({
	["38217"] = true,
	BopMaster = true,
	Connoisseur = true,
	Crawlers = true,
	Roof = true,
	Nectar = true,
	Wax = true,
	BeesBuzz123 = true,
}) :: any

--codes count for the account, so this is not part of a config that can be shared
const path = `Universe/codes_{Player.UserId}.json`
const done: { [string]: boolean? } = {}

const ok, saved = pcall(function()
	return if isfile(path) then HttpService:JSONDecode(readfile(path)) else nil
end)
if ok and type(saved) == "table" then
	for name, value in saved :: any do
		done[tostring(name)] = value == true or nil
	end
end

const function IsDone(name: string): boolean
	return done[name] == true
end

const function SetDone(name: string, value: boolean)
	done[name] = value or nil
	pcall(function()
		if not isfolder("Universe") then
			makefolder("Universe")
		end
		writefile(path, HttpService:JSONEncode(done))
	end)
end

const function IsSafe(name: string): boolean
	if not allowed[name] then
		return false
	end
	for _, code in List do
		if code.Name == name then
			return code.Safe
		end
	end
	return false
end

--- Names of the codes that only give materials.
const function Safe(): { string }
	const names: { string } = {}
	for _, code in List do
		if IsSafe(code.Name) then
			table.insert(names, code.Name)
		end
	end
	return names
end

--- Codes that were not redeemed yet, the ones with only materials first.
const function Left(): { Code }
	const left: { Code } = {}
	for _, safe in { true, false } do
		for _, code in List do
			if code.Safe == safe and not IsDone(code.Name) then
				table.insert(left, code)
			end
		end
	end
	return left
end

--- Only for a click of the user on this very code. Nothing that runs by itself may use this.
const function RedeemByHand(name: string): boolean
	if IsDone(name) then
		return false
	end;
	(Remotes.Event :: any).PromoCodeEvent(name)
	SetDone(name, true)
	return true
end

--- Redeems one code. Refuses everything that is not known to be materials only.
const function Redeem(name: string): boolean
	if not IsSafe(name) or IsDone(name) then
		return false
	end;
	(Remotes.Event :: any).PromoCodeEvent(name)
	SetDone(name, true)
	return true
end

return {
	List = List,
	Safe = Safe,
	Left = Left,
	RedeemByHand = RedeemByHand,
	IsSafe = IsSafe,
	IsDone = IsDone,
	SetDone = SetDone,
	Redeem = Redeem,
}

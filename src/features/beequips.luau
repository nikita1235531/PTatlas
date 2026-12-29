-- Adapted from MadbukScripts/BSSX 0164491, AGPL-3.0. See THIRD_PARTY.md.
const Names = require("@s/utils/constants/beequips")

const SLOTS = 5

--- Every beequip type named anywhere in an offer from the server.
const function find_beequip(value: unknown, depth: number): string?
	if type(value) == "string" then
		return if table.find(Names, value) then value else nil
	elseif type(value) == "table" and depth > 0 then
		for _, child in value :: { [any]: any } do
			const found = find_beequip(child, depth - 1)
			if found then
				return found
			end
		end
	end
	return nil
end

const function FindOffer(
	selected: { [string]: boolean? },
	slots: number,
	skipped: { [string]: boolean }?
): (string?, string?)
	const offers = require(game.ReplicatedStorage.ShopTools.CyclingShopTools).GetCache() :: { [string]: any }

	for i = 1, math.min(slots, SLOTS) do
		const bundle = `Dapper Bundle {i}`
		const beequip = find_beequip(offers[bundle], 5)

		if beequip and selected[beequip] and not (skipped and skipped[bundle]) then
			return bundle, beequip
		end
	end
	return nil, nil
end

const function ListOffers(): { string }
	const offers = require(game.ReplicatedStorage.ShopTools.CyclingShopTools).GetCache() :: { [string]: any }
	const names = {}
	for i = 1, SLOTS do
		const beequip = find_beequip(offers[`Dapper Bundle {i}`], 5)
		if beequip then
			table.insert(names, beequip)
		end
	end
	return names
end

return { FindOffer = FindOffer, ListOffers = ListOffers }

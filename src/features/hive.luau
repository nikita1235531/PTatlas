-- Adapted from MadbukScripts/BSSX 0164491, AGPL-3.0. See THIRD_PARTY.md.
const Types = require("@s/types")
const Services = require("@s/services")
const ReplicatedStorage: any = Services.ReplicatedStorage

const Remotes = require("@s/remotes")

export type Cell = {
	read X: number,
	read Y: number,
	read Bee: any,
}

const function Cells(data: Types.ClientStatCache): { Cell }
	const cells: { Cell } = {}
	for x_name, column in (data :: any).Honeycomb do
		for y_name, bee in column do
			const x, y = tonumber(string.match(x_name, "%d+")), tonumber(string.match(y_name, "%d+"))
			if x and y and type(bee) == "table" and bee.Type then
				table.insert(cells, { X = x, Y = y, Bee = bee })
			end
		end
	end
	return cells
end

const function Get(data: Types.ClientStatCache, x: number, y: number): Cell?
	const column = (data :: any).Honeycomb[`x{x}`]
	const bee = if column then column[`y{y}`] else nil
	return if type(bee) == "table" and bee.Type then { X = x, Y = y, Bee = bee } else nil
end

const function IsGifted(bee: any): boolean
	return bee.Gifted == true or type(bee.Traits) ~= "table" or table.find(bee.Traits, "Gifted") ~= nil
end

const function WearsBeequip(bee: any): boolean
	return bee.Equips ~= nil and next(bee.Equips) ~= nil
end

const function RarityOf(name: string): string?
	const BeeTypes = require(ReplicatedStorage.BeeTypes)
	const ok, rarity = pcall(BeeTypes.GetStat, BeeTypes, name, "Rarity")
	return if ok and type(rarity) == "string" then rarity else nil
end

const function GameRollsAlone(data: Types.ClientStatCache): boolean
	const ok, on = pcall(function()
		const AutoJellyTools = require(ReplicatedStorage.AutoJellyTools)
		return AutoJellyTools.IsOn(AutoJellyTools.GetSettings(data))
	end)
	return not ok or on == true
end

const function InChallenge(data: Types.ClientStatCache): boolean
	const ok, active = pcall((Remotes.StatTools :: any).CheckIfRoboBearChallengeIsActive, data)
	return not ok or active == true
end

--- Uses an item on a bee and saves the answer like the game does.
const function Use(cell: Cell, egg: string, amount: number, until_mutation: boolean?): boolean
	const left, done, honeycomb, discovered, uses = (Remotes.Event :: any).ConstructHiveCellFromEgg(
		cell.X,
		cell.Y,
		egg,
		amount,
		if until_mutation then "Mutation" else false
	)
	if not done or type(left) ~= "number" or type(honeycomb) ~= "table" then
		return false
	end

	const data = Remotes.Cache() :: any
	data.Eggs[egg] = left
	data.Honeycomb = honeycomb
	if discovered then
		data.DiscoveredBees = discovered
	end
	if data.Totals and uses then
		data.Totals.EggUses = uses
	end
	return true
end

--- How many of a treat it takes for the next level.
const function ToLevelUp(cell: Cell, egg: string): number
	const bond, multiplier = (Remotes.Event :: any).GetBondToLevel(cell.X, cell.Y, egg)
	const def = require(ReplicatedStorage.EggTypes).Get(egg)
	const value = (if def then def.TreatValue or 10 else 10) * (tonumber(multiplier) or 1)
	return math.max(1, math.ceil((tonumber(bond) or 0) / math.max(value, 1)))
end

return {
	Get = Get,
	Cells = Cells,
	IsGifted = IsGifted,
	WearsBeequip = WearsBeequip,
	RarityOf = RarityOf,
	GameRollsAlone = GameRollsAlone,
	InChallenge = InChallenge,
	Use = Use,
	ToLevelUp = ToLevelUp,
}

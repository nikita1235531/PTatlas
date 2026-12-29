-- Adapted from MadbukScripts/BSSX 0164491, AGPL-3.0. See THIRD_PARTY.md.
const Types = require("@s/types")
const Remotes = require("@s/remotes")

const function get_state(data: Types.ClientStatCache): any
	return (data :: any).BlenderState
end

const function IsDone(data: any): boolean
	const state = get_state(data)
	const recipe = if state then require(game.ReplicatedStorage.BlenderRecipes).Get(state.Recipe) else nil
	if not recipe or not data.PlaytimeAtLoad or not data.LoadTime then
		return false
	end
	const playtime = data.PlaytimeAtLoad
		+ (data.OfflineProgressTime or 0)
		+ workspace:GetServerTimeNow()
		- data.LoadTime
	return playtime - state.StartTime >= state.Count * recipe.Time
end

--- Something is in it, and it is not finished.
const function IsBusy(data: Types.ClientStatCache): boolean
	return get_state(data) ~= nil and not IsDone(data)
end

--- Some recipes need badges.
const function IsUnlocked(name: string, data: Types.ClientStatCache): boolean
	const recipe = require(game.ReplicatedStorage.BlenderRecipes).Get(name)
	const requirements = if recipe then recipe.Requirements else nil
	return recipe ~= nil and (not requirements or Remotes.StatTools.CheckReqs(data, requirements) == true)
end

--- What is in the way of making one, in words. Nil when nothing is.
const function Missing(name: string, data: Types.ClientStatCache, keep: number): string?
	const recipe = require(game.ReplicatedStorage.BlenderRecipes).Get(name)
	if not recipe then
		return "unknown recipe"
	elseif not IsUnlocked(name, data) then
		return "not unlocked yet, it needs a badge"
	end

	const parts: { string } = {}
	for _, item in recipe.Ingredients do
		const owned = if item.Category == "Eggs" then data.Eggs[item.Type] or 0 else 0
		if owned - keep < item.Amount then
			table.insert(parts, `{owned} of {item.Amount + keep} {item.Type}`)
		end
	end
	return if #parts > 0 then `only {table.concat(parts, ", ")}` else nil
end

--- How many can be made while `keep` of every ingredient stays.
const function CanMake(name: string, data: Types.ClientStatCache, keep: number): number
	const recipe = require(game.ReplicatedStorage.BlenderRecipes).Get(name)
	if not recipe or not IsUnlocked(name, data) then
		return 0
	end

	local count = math.huge
	for _, item in recipe.Ingredients do
		const owned = if item.Category == "Eggs" then data.Eggs[item.Type] or 0 else 0
		count = math.min(count, math.floor(math.max(owned - keep, 0) / item.Amount))
	end
	return if count == math.huge then 0 else count
end

return { GetState = get_state, IsDone = IsDone, IsBusy = IsBusy, CanMake = CanMake, Missing = Missing }

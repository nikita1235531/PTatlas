local Rewards = require("@s/features/planter_rewards")
local Store = require("@s/features/planter_rewards_store")
local Key = require("@s/features/planter_policy").Key

local function due(cfg,pot)
	local now = Store.Now()
	for _,entry in Rewards.Candidates(cfg,Store.Timers(),now) do
		if Rewards.Matches(pot.name,entry.Planter) and Rewards.FieldMatches(entry,pot.field,Store.History(entry.Planter)) then
			return true
		end
	end
	return false
end

local function choose(cfg,records,eggs,fields)
	local world = {Defs={},Inventory={},Fields=fields,Blocked={},Planted={}}
	local names = {}
	for _,entry in Rewards.List do
		local kind = entry.Planter
		names[Key(kind)] = kind
		world.Defs[kind] = true
	end
	for name,count in eggs do
		local kind = names[Key(name)]
		if kind and type(count)=="number" then world.Inventory[kind]=count end
	end
	for id,p in records do
		table.insert(world.Planted,{ID=id,Type=names[Key(p.name)] or p.name,Field=p.field,Growth=p.percent/100})
	end
	local action = Rewards.NextAction(cfg,world,Store.Timers(),Store.History,Store.Now())
	if action and action.Kind=="plant" then return Rewards.DisplayName(action.Type),action.Field end
end

local function harvest(p)
	if p.percent>=100 and p.id and p.name and p.field then
		Store.Observe(p.id,p.name,p.field,p.percent/100)
		Store.Finish(p.id)
		Store.Unload(p.id)
	end
end
return {Due=due, Choose=choose, Harvest=harvest}

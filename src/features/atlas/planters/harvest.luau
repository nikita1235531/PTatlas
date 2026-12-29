-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only
-- Atlas 3830876, adapted for the shared Universe scheduler and config.
const Types = require("@s/types")
const Values = require("@s/core/config").Values
const Items = require("@s/listeners/state").Items

const State = require("@s/state")
const Context = State.Context

const Planters = require("@s/features/atlas/planters")
const PlantersState = Planters.State
const RetryAt = Planters.RetryAt

const Services = require("@s/services")
const Heartbeat = Services.RunService.Heartbeat
const WaitWhile = Services.WaitWhile

const Remotes = require("@s/remotes")
const PlanterTypes = Remotes.PlanterTypes

const Field = require("@s/movement/field")
const Move = require("@s/movement").Move
const Farm = require("@s/tasks").Farm

const FULLY_GROWN_ONLY: { [string]: boolean? } = {
	Ticket = true,
	Sticker = true,
	Festive = true,
}

export type HarvestConfig = {
	AtPercentage: boolean,
	Percentage: number,
	AfterTime: boolean,
	Hours: number,
	IgnoreSmoking: boolean,
}

const function GetName(planter: Types.Planter): string
	const data = PlanterTypes[planter.Type]
	return if data then data.DisplayName else planter.Type
end

const function GetConfig(prefix: string): HarvestConfig
	return {
		AtPercentage = Values[prefix .. "harvest_at_percentage"] == true,
		Percentage = Values[prefix .. "harvest_at"] :: number,
		AfterTime = Values[prefix .. "harvest_after_time"] == true,
		Hours = Values[prefix .. "time_to_harvest"] :: number,
		IgnoreSmoking = Values[prefix .. "ignore_smoking"] == true,
	}
end

const function IsSmoking(planter: Types.Planter): boolean
	const spores = planter.BulbPart and planter.BulbPart:FindFirstChild("PuffshroomSpores")
	return planter.Puffshroom or planter.IsSmoking or planter.Smoking or (spores ~= nil and spores.Enabled)
end

const function IsGrown(planter: Types.Planter, config: HarvestConfig): boolean
	const growth = planter.GrowthPercent
	if growth >= 1 then
		return true
	end

	if config.AtPercentage and growth * 100 >= config.Percentage then
		return true
	end

	if config.AfterTime then
		const data = PlanterTypes[planter.Type]

		if data then
			const hours = growth * data.MaxGrowth / 3600
			return hours >= config.Hours
		end
	end

	return false
end

const function CanHarvest(planter: Types.Planter, config: HarvestConfig): boolean
	if config.IgnoreSmoking and IsSmoking(planter) then
		return false
	end

	if FULLY_GROWN_ONLY[planter.Type] then
		return planter.GrowthPercent >= 1
	end

	return true
end

const function has_loot(field: string): boolean
	const bucket = Items.Field[field]

	return bucket ~= nil
		and (
			next(bucket.Token) ~= nil
			or next(bucket.TreatToken) ~= nil
			or next(bucket.BuffToken) ~= nil
			or next(bucket.PriorityToken) ~= nil
			or next(bucket.PriorityTokenLoot) ~= nil
		)
end

const function Harvest(planter: Types.Planter): boolean
	if Context.Cancelled or os.clock() < (RetryAt[planter.ActorID] or 0) then
		return false
	end

	const name = GetName(planter)
	const field = Field.Find(planter.Pos)

	if not field then
		const console = assert(State.Console)
		console.Warn("Failed to find field for", name)

		RetryAt[planter.ActorID] = os.clock() + 60
		return false
	end

	const console = assert(State.Console)
	console.Status(nil, "Harvesting", name, "in", field)

	if not Move(planter.Pos, name) then
		if not Context.Cancelled then
			RetryAt[planter.ActorID] = os.clock() + 60
			console.Warn("Failed to reach", name, "in", field)
		end

		return false
	end

	if Context.Cancelled or not planter.Active or not planter.IsMine or Remotes.InRoboRound() then return false end
	planter.Collected = true
	Remotes.Event.PlanterModelCollect(planter.ActorID)
	WaitWhile(function()
		return not Context.Cancelled and planter.Active == true
	end, 10)

	if planter.Active then
		if not Context.Cancelled then
			RetryAt[planter.ActorID] = os.clock() + 60
			console.Warn("Failed to harvest", name, "in", field)
		end

		planter.Collected = nil
		return false
	end

	if State.DiscordEvent then State.DiscordEvent("pot",name.." · "..field) end
	PlantersState.LastFields[name] = field
	const nectar = Planters.GetNectar(field)

	if nectar then
		PlantersState.LastFields[nectar] = field
	end

	Planters.SaveState()
	Field.Set(field)

	const options: Types.Context = {
		Loot = true,
		Loot2 = true,
		IgnoreFlower = true,
		IgnoreMask = true,
		IgnoreMats = true,
		IgnoreConvert = true,
		IgnoreStatus = true,
	}

	const end_time = os.clock() + 8
	local last_loot: number?

	while not Context.Cancelled and os.clock() < end_time do
		if has_loot(field) then
			last_loot = os.clock()
		elseif last_loot and os.clock() - last_loot > 0.5 then
			break
		end

		Farm(options)
		Heartbeat:Wait()
	end

	return true
end

return {
	GetName = GetName,
	GetConfig = GetConfig,

	IsSmoking = IsSmoking,
	IsGrown = IsGrown,

	CanHarvest = CanHarvest,
	Harvest = Harvest,
}

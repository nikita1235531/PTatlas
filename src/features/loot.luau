const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Context = State.Context

const Services = require("@s/services")
const RunService = Services.RunService
const Player = Services.LocalPlayer

const TokenState = require("@s/features/token_state")
const Field = require("@s/movement/field")
const Farm = require("@s/tasks").Farm

export type LootOptions = {
	--- Leaves treats and honey on the ground.
	SkipTreats: boolean?,

}

--collects tokens in a field until all items are gone, or none came for `quiet` seconds; false when cancelled or dead
return function(field: string, max_seconds: number, quiet: number, options: LootOptions?): boolean
	const skip_treats = options ~= nil and options.SkipTreats
	Field.Set(field)

	const start = os.clock()
	const filter: TokenState.LootFilter = { Field = field, SkipTreats = skip_treats or nil }
	local done = TokenState.LootTimer(filter, quiet)

	while os.clock() - start < max_seconds and RunService.Heartbeat:Wait() do
		--Farm clears the context, so a cancel that came during the wait has to be seen first
		if not State.Active or not StateConfig.autofarm or Context.Cancelled and State.Humanoid.Health > 0 then
			return false
		end

		if State.Humanoid.Health <= 0 then return false end

		Farm({
			Loot = true,
			Loot2 = not skip_treats or nil,
			IgnorePrio = true,
			--loot on a slope would never count as collected
			IgnoreHeight = true,
			ItemsOnly = TokenState.NewestItem(filter) ~= nil or nil,
			IgnoreFlower = true,
			IgnoreConvert = true,
			IgnoreSprinklers = true,
			IgnoreMats = true,
		})

		if Context.Cancelled and State.Humanoid.Health > 0 then
			return false
		end

		if done() then
			break
		end
	end
	return true
end

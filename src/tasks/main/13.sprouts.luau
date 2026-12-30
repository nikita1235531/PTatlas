const Types = require("@s/types")
const Manager = require("@s/core/manager")

const StateConfig = require("@s/core/config").State

const State = require("@s/state")
const Context = State.Context

const Items = require("@s/listeners/state").Items
const Sprouts = Items.Sprout

const Services = require("@s/services")
const Lighting = Services.Lighting
const RunService = Services.RunService
const WaitWhile = Services.WaitWhile

const Remotes = require("@s/remotes")
const IsMobReady = Remotes.IsMobReady
const Cache = Remotes.Cache

const Field = require("@s/movement/field")
const FindField = Field.Find
const SetField = Field.Set

const Movement = require("@s/movement")
const Pathfind = require("@s/movement/pathfinding").Pathfind

const Farm = require("@s/tasks").Farm
const Config = require("@s/core/config")

local plant_amount_left = 0
local current_sprout: Instance?
local current_data: Types.Sprout?

const function update_amount_label()
	const update = Config.GetUpdateEvent("sprouts_left")
	if update then
		update(`Amount Left: {plant_amount_left}`)
	end
end

Config.OnChange("sprouts_amount", function(value)
	if type(value) == "number" and value >= 0 and value % 1 == 0 then
		plant_amount_left = value
		update_amount_label()

		if value > 0 and StateConfig.sprouts_plant then
			Manager.EnabledTasks.sprouts = true
		end
	end
end)

local planted
local nextPlant = 0
local pending = false

const function sprout_in_field(field: string): boolean
	for _, data in Sprouts do
		if data.Field == field then
			return true
		end
	end
	return false
end

const function farm_sprout(instance: Instance, data: Types.Sprout): boolean
	SetField(data.Field, true)
	local origin = Vector3.new(data.Pos.X, State.FieldPosition.Y, data.Pos.Z)
	local options = { SproutTarget = instance, CenterFarm = true, Origin = origin, Range = 24, OneSprinkler = true }
	while instance.Parent and Sprouts[instance] and State.Active and StateConfig.autofarm and State.Humanoid.Health > 0 do
		RunService.Heartbeat:Wait()
		if Context.Cancelled then return false end
		if not instance.Parent or not Sprouts[instance] then break end
		Farm(options)
		if Context.Cancelled then return false end
	end

	local own = planted == instance
	if own then planted = nil end
	current_sprout, current_data, Items.SproutCurrentRarity = nil, nil, nil
	if Context.Cancelled or not StateConfig.autofarm or State.Humanoid.Health <= 0 then return false end
	if own and not StateConfig.sprouts_collect then return true end
	if FindField(State.Root.Position) ~= data.Field then return true end

	Items.SproutLooting = true
	table.clear(Context)
	Context.Priority, Context.Loot, Context.Loot2, Context.IgnorePrio = 0, true, true, true
	local ok, result = pcall(function()
		return require("@s/features/sprout_loot")(Context, data.Field, StateConfig.sprout_loot_time or 20)
	end)
	Items.SproutLooting = nil
	Context.Priority, Context.Loot, Context.Loot2, Context.IgnorePrio, Context.IgnoreFlower = nil, nil, nil, nil, nil
	if not ok then error(result, 0) end
	local update = Config.GetUpdateEvent("sprout_last_loot")
	if update then update(data.RarityName .. " · " .. data.Field .. " · ×" .. tostring(result)) end
	return not Context.Cancelled
end

const function plant_sprout(): boolean
	local field = StateConfig.field
	if pending or os.clock() < nextPlant or sprout_in_field(field) then return true end
	local function blocked()
		local data = Cache()
		local last = data.PlayerActiveTimes["Magic Bean"]
		return not StateConfig.sprouts_plant or plant_amount_left <= 0 or Context.Cancelled
			or not StateConfig.autofarm or StateConfig.field ~= field or sprout_in_field(field)
			or last and workspace:GetServerTimeNow() - last < 5
			or require("@s/features/economy").Protected(StateConfig,"Magic Bean",data.Eggs.MagicBean or 0)
	end
	if blocked() then return true end
	SetField(field)
	if FindField(State.Root.Position) ~= field then
		if not Movement.GummyLeave() or not Pathfind(assert(State.FieldPosition), field) then return false end
	end
	if blocked() or FindField(State.Root.Position) ~= field then return false end
	local before = Cache().Eggs.MagicBean
	nextPlant = os.clock() + 8
	pending = true
	local ok, err = pcall(function()
		Remotes.Event.PlayerActivesCommand({ Name = "Magic Bean" })
		WaitWhile(function()
			return not Context.Cancelled and StateConfig.sprouts_plant and not sprout_in_field(field)
		end, 5)
	end)
	pending = false
	if not ok then error(err, 0) end
	for id, entry in Sprouts do
		if entry.Field == field then planted = id break end
	end
	local after = Cache().Eggs.MagicBean
	if planted or after and after < before then
		plant_amount_left = math.max(0,plant_amount_left-1)
		update_amount_label()
	else
		-- Do not blindly spend another bean after an ambiguous response.
		plant_amount_left = 0
		update_amount_label()
		local update = Config.GetUpdateEvent("sprout_last_loot")
		if update then update(require("@s/library/preferences").Text("Planting unconfirmed")) end
		if State.Console then State.Console.Log("Magic Bean unconfirmed. Auto planting paused.") end
	end
	return not Context.Cancelled
end

Manager.Add("sprouts", function(context)
	if planted and not Sprouts[planted] then planted = nil end
	if not next(Sprouts) and not (StateConfig.sprouts_plant and plant_amount_left > 0) then
		Manager.EnabledTasks.sprouts = nil
		return true
	end

	if current_sprout and (not current_sprout.Parent or not Items.SproutCurrentRarity) then
		current_sprout = nil
		current_data = nil
		Items.SproutCurrentRarity = nil
	end

	const old = current_sprout ~= nil
	if not old then
		local id
		local nearest, nearestd
		const start_pos = State.Root.Position

		for i, data in Sprouts do
			const field = data.Field
			const rarity = data.Rarity

			if
				(
					i == planted or StateConfig.sprouts_enabled and not StateConfig.sprouts_rarity_bl[data.RarityName] and not StateConfig.sprouts_fields_bl[field]
				)
				and not (
					field == "Stump Field" and IsMobReady("StumpSnail")
					or field == "Coconut Field" and IsMobReady("CoconutCrab")
					or field == "Mountain Top Field" and Items.Mondo
				)
			then
				const pos = data.Pos
				const dx = pos.X - start_pos.X
				const dz = pos.Z - start_pos.Z
				const distance = dx * dx + dz * dz

				if
					not nearest
					or not nearestd
					or rarity > nearest.Rarity
					or rarity == nearest.Rarity and distance < nearestd
				then
					id = i
					nearest = data
					nearestd = distance
				end
			end
		end

		if id and nearest then
			current_sprout = id
			current_data = nearest
			Items.SproutCurrentRarity = nearest.Rarity
		end
	end

	const sprout = current_sprout
	const data = current_data

	if not sprout or not data then
		if
			StateConfig.sprouts_plant
			and plant_amount_left > 0
			and (StateConfig.field ~= "Stump Field" or not IsMobReady("StumpSnail"))
			and (StateConfig.field ~= "Coconut Field" or not IsMobReady("CoconutCrab"))
			and (StateConfig.field ~= "Mountain Top Field" or not Items.Mondo)
			and (
				not StateConfig.sprouts_plant_day and not StateConfig.sprouts_plant_night
				or StateConfig.sprouts_plant_night and (Lighting.ClockTime >= 19 or Lighting.ClockTime <= 5)
				or StateConfig.sprouts_plant_day and Lighting.ClockTime < 19 and Lighting.ClockTime > 5
			)
		then
			return plant_sprout()
		end

		return true
	end

	if not old then
		--todo webhook.stats["Total Sprouts"] += 1
		const console = assert(State.Console)
		console.Status(nil, "Farming", data.RarityName, "Sprout in", data.Field)
	end

	return farm_sprout(sprout, data)
end)
return nil

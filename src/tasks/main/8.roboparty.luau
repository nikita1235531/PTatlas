const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Remotes = require("@s/remotes")
const Listeners = require("@s/core/listeners")
const Items = require("@s/listeners/state").Items
const MobsToggle = require("@s/listeners/functions/rbc_mobs")
const Heartbeat = require("@s/services").RunService.Heartbeat

const Field = require("@s/movement/field")
const Farm = require("@s/tasks").Farm
const Loot = require("@s/features/loot")
const Fight = require("@s/features/fight")
const Arena = require("@s/features/arena")
const Materials = require("@s/features/materials").Run

const TOY = "Robo Party Cake"
const CHECK_SECONDS = 5
const GRACE_SECONDS = 10

local next_check = 0
local party_end = 0

const buckets = {
	["Party Cogmower"] = Items.PartyCog,
	["Party Cogturret"] = Items.PartyCogTurret,
	["Party Mechsquito"] = Items.PartyMech,
	["Party Mega Mechsquito"] = Items.PartyMegaMech,
}

const function find_field(): string?
	const pos = State.Root.Position
	local best: string?
	local best_distance = math.huge

	for name, bucket in buckets :: { [string]: { [any]: any } } do
		if (StateConfig.roboparty_mobs_bl :: any)[name] then
			continue
		end

		for _, entity in bucket do
			--robots that were there before the listener are wrapped in another table
			const data = entity :: any
			const at = if data then data.Pos or data.Entity and data.Entity.Pos else nil

			if typeof(at) == "Vector3" then
				const field = Fight.NearestField(at)
				const distance = Fight.FlatDistance(at, pos)

				if field and Field.FieldNames[field] and distance < best_distance then
					best, best_distance = field, distance
				end
			end
		end
	end
	return best
end

Manager.Add("roboparty", function()
	if os.clock() < next_check and os.clock() > party_end then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	if Fight.InRobo() then
		return true
	end

	if os.clock() > party_end then
		if StateConfig.roboparty_spawn and Arena.IsReady(TOY, Remotes.Cache()) then
			Arena.Start(TOY)
			return false
		end
		return true
	end

	if not StateConfig.roboparty then
		return true
	end

	local field = find_field()
	if not field then
		return true
	end

	assert(State.Console).Status(nil, "Doing Robo Party in", field)
	const stingers = StateConfig.stingers and StateConfig.stingers_wl["Robo Party"] == true
	const star_saw = StateConfig.starsaw and StateConfig.starsaw_wl["Robo Party"] == true
	local last_field = field

	while StateConfig.roboparty and field and os.clock() < party_end do
		if not Fight.Running() or not StateConfig.autofarm then
			return false
		end

		if field ~= State.FieldName then
			Field.Set(field, true)
		end
		last_field = field

		Farm()
		if stingers or star_saw then
			Materials(nil, { Skip = true, Stingers = stingers, StarSaw = star_saw })
		end
		Heartbeat:Wait()
		field = find_field()
	end

	if Fight.Running() then
		Loot(last_field, 15, 2)
	end
	return false
end, nil, { "Passive" })

const function refresh()
	const enabled = Remotes.IsBeesmas and (StateConfig.roboparty or StateConfig.roboparty_spawn)
		and Remotes.Events:FindFirstChild("RoboPartyStart") ~= nil and Remotes.Events:FindFirstChild("RoboPartyEnd") ~= nil
	next_check = 0

	if enabled and not Listeners.Get("roboparty1") then
		MobsToggle(true)

		Listeners.Add("roboparty1", Remotes.Events.RoboPartyStart.OnClientEvent:Connect(function(info: unknown)
			const seconds = if type(info) == "table" then (info :: any).RoundTime else nil
			party_end = os.clock() + (if type(seconds) == "number" then seconds else 180) + GRACE_SECONDS

			if StateConfig.roboparty then
				Manager.CancelTask1("roboparty")
			end
		end))
		Listeners.Add("roboparty2", Remotes.Events.RoboPartyEnd.OnClientEvent:Connect(function()
			party_end = 0
		end))
	elseif not enabled and Listeners.Get("roboparty1") then
		Listeners.Disconnect("roboparty1")
		Listeners.Disconnect("roboparty2")

		--Auto RBC and Destroy Bees use the same hooks
		if not StateConfig.rbc_enabled and not StateConfig.hide_bees then
			MobsToggle(false)
		end
	end

	Manager.Cancel("roboparty", enabled, State.Task1, "Cancelled", true)
end

refresh()
Config.OnChange("roboparty", refresh)
Config.OnChange("roboparty_spawn", refresh)
return nil

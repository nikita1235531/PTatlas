const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/remotes")

const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const Watch = require("@s/features/token_watch")
const Collect = require("@s/features/collect")
const Reach = require("@s/features/reach")
const Fight = require("@s/features/fight")

const SUFFIX = " Gift Box"
const CHECK_SECONDS = 5
const RETRY_SECONDS = 300
const LOOT_RANGE = 60
const LOOT_SECONDS = 120

type Present = {
	read Name: string,
	read Toy: Instance,
	read Position: Vector3,
}

local next_check = 0
const retry_at: { [string]: number? } = {}

const function opened(name: string, data: Types.ClientStatCache): boolean
	const totals = (data :: any).Totals
	const uses = if totals and totals.ToyUses then totals.ToyUses[name] else nil
	return type(uses) == "number" and uses > 0
end

--- The closest present that can be opened now.
const function find_present(): Present?
	const data = Remotes.Cache()
	const now = os.clock()
	local best: Present?
	local best_distance = math.huge

	for _, toy in workspace.Toys:GetChildren() do
		const name = toy.Name
		if string.sub(name, -#SUFFIX) ~= SUFFIX or now < (retry_at[name] or 0) or opened(name, data) then
			continue
		end

		const platform = toy:FindFirstChild("Platform")
		if not platform or not platform:IsA("BasePart") or not Remotes.MeetsRequirements(toy, data) then
			continue
		end

		const distance = (platform.Position - State.Root.Position).Magnitude
		if distance < best_distance then
			best = { Name = name, Toy = toy, Position = platform.Position }
			best_distance = distance
		end
	end
	return best
end

const function open(present: Present): boolean
	const name, toy = present.Name, present.Toy
	const console = assert(State.Console)
	console.Status(true, "Opening", name)

	if not Reach(present.Position, name) then
		if not Context.Cancelled then
			console.Warn("Could not get to", name)
			retry_at[name] = os.clock() + RETRY_SECONDS
		end
		return false
	end

	--from before the press, so that no token can appear unseen
	const session = Watch.Begin(present.Position, LOOT_RANGE)
	Remotes.Button("Toys", false, Player, toy)

	const pressed = WaitWhile(function()
		const _, color = Remotes.Button("Toys", true, Player, toy)
		return not Context.Cancelled and color ~= "Red" and not session.LastSpawn
	end, 5)

	if Context.Cancelled or not StateConfig.autofarm then return false end
	if not pressed then
		console.Warn("Could not open", name)
		retry_at[name] = os.clock() + RETRY_SECONDS
		return not Context.Cancelled
	end

	console.Status(nil, "Collecting everything from", name)
	const finished = Collect.All(session, present.Position, LOOT_SECONDS)

	local missed = session.Missed
	for _ in session.Tokens do
		missed += 1
	end
	console.Log(`Opened {name}: {session.Collected} tokens collected{if missed > 0 then `, {missed} missed` else ""}`)

	--the total can take a moment to arrive
	retry_at[name] = os.clock() + RETRY_SECONDS
	return finished
end

Manager.Add("presents", function()
	if os.clock() < next_check then
		return true
	end
	next_check = os.clock() + CHECK_SECONDS

	const present = if Fight.InRobo() then nil else find_present()
	if not present then
		return true
	end

	next_check = 0
	const ok, result = pcall(open, present)
	Watch.Finish()
	if not ok then
		retry_at[present.Name] = os.clock() + RETRY_SECONDS
		error(result, 0)
	end
	return result
end, nil, { "Passive" })

const function refresh()
	next_check = 0
	table.clear(retry_at)
	Manager.Cancel("presents", Remotes.IsBeesmas and StateConfig.presents, State.Task1, "Cancelled", true)
end

refresh()
Config.OnChange("presents", refresh)
return nil

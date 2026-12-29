const Types = require("@s/types")
const State = require("@s/state")
const Remotes = require("@s/remotes")

const Services = require("@s/services")
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const Reach = require("@s/features/reach")
const Toys = require("@s/features/toys")
const Fight = require("@s/features/fight")

const RETRY_SECONDS = 300
const retry_at: { [string]: number? } = {}

const function find(name: string): (Instance?, BasePart?)
	const toy = workspace.Toys:FindFirstChild(name)
	const platform = if toy then toy:FindFirstChild("Platform") else nil
	return toy, if platform and platform:IsA("BasePart") then platform else nil
end

const function is_busy(toy: Instance): boolean
	const busy = toy:FindFirstChild("Busy")
	return busy ~= nil and busy:IsA("BoolValue") and busy.Value
end

--- Whether a fight toy (Ant Challenge, Snowbear, Robo Party Cake) can be started now.
const function IsReady(name: string, data: Types.ClientStatCache): boolean
	const toy, platform = find(name)
	if not toy or not platform or os.clock() < (retry_at[name] or 0) or is_busy(toy) then
		return false
	end
	return Toys.GetCooldown(name, toy, data) <= 0
end

--- Walks to a fight toy and presses it. False when it did not start.
const function Start(name: string): boolean
	const toy, platform = find(name)
	if not toy or not platform then
		return false
	end

	--cleared again below, so a failure of any kind is not retried right away
	retry_at[name] = os.clock() + RETRY_SECONDS
	assert(State.Console).Status(nil, "Starting", name)

	if not Reach(platform.Position, name) then
		if State.Context.Cancelled then
			retry_at[name] = nil
		end
		return false
	end

	if is_busy(toy) or Toys.GetCooldown(name, toy, Remotes.Cache()) > 0 then
		return false
	end

	Remotes.Button("Toys", false, Player, toy)

	const started = WaitWhile(function()
		const _, color = Remotes.Button("Toys", true, Player, toy)
		return Fight.Running() and color ~= "Red" and not is_busy(toy)
	end, 8)

	if started and Fight.Running() then
		retry_at[name] = nil
		return true
	end
	return false
end

return {
	Find = find,
	IsBusy = is_busy,
	IsReady = IsReady,
	Start = Start,
}

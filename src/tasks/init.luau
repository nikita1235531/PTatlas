const Monitor = require("@s/features/ai/monitor")
const Order = require("@s/features/order")
const Study = require("@s/features/ai/study")
const Stats = require("@s/features/ai/session").Stats
local appliedOrder: string?
local chooseFarm
const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const State = require("@s/state")
const Context = State.Context

const Manager = require("@s/core/manager")
const EnabledTasks = Manager.EnabledTasks
const Queue = Manager.Queue
const Fallback = Manager.Fallback

const IsPlayerFrozen = require("@s/remotes").IsPlayerFrozen
const Tasks = require("@s/core/tasks")

const Services = require("@s/services")
const Player = Services.LocalPlayer
const RunService = Services.RunService


const TASK_ERROR_INTERVAL = 1
const last_task_error: { [string]: number? } = {}

const function should_skip(skip_conditions: { Types.TaskSkipCondition? }): boolean
	for _, v in skip_conditions do
		if Context[v] then
			return true
		end
	end

	return false
end

const function running(): boolean
	return State.Active and StateConfig.autofarm and State.Character == Player.Character and State.Humanoid.Health > 0 and State.Root.Parent ~= nil
end

const function run_task(data: Types.Task, fallback: boolean): (boolean | string)?
	Context.Cancelled = nil
	Context.Cancelled2 = nil

	if fallback then
		State.Task2 = data
		const prio = Manager.Priorities.movetofield

		if prio and data.Priority > prio then
			State.Status = "farm"
		end
	else
		State.Task1 = data
		State.Task2 = nil
	end

	local universe = StateConfig.ai_enabled
	if fallback and universe and StateConfig.compare_farms and State.FieldName and State.Task1 and State.Task1.Name=="setfield" then
		universe=Study.UseAI(State.FieldName,Stats.Boost==State.FieldName)
	end
	const callback = if fallback and chooseFarm and not Context.BalloonFarm then chooseFarm(data.Name, universe, data.FN) else data.FN
	Study.Active = if fallback then universe else nil
	const begin,picked,balance=os.clock(),Stats.Pickups,Player.CoreStats.Honey.Value
	const ok, result = xpcall(callback, function(message)
		return debug.traceback(tostring(message), 2)
	end, Context)
	Monitor.record(data.Name,os.clock()-begin,ok,math.max(0,Stats.Pickups-picked),Player.CoreStats.Honey.Value-balance)
	State.Status = nil
	Study.Active = nil

	if fallback then
		State.Task2 = nil
		Context.Priority = nil
	end

	if ok then
		return result
	end

	if State.Night then State.Night.taskErrors=(State.Night.taskErrors or 0)+1 end
	require("@s/core/diagnostics").Record(data.Name, result)
	const now = os.clock()
	const last = last_task_error[data.Name]

	if not last or now - last >= TASK_ERROR_INTERVAL then
		last_task_error[data.Name] = now

		local shown = State.Notify and pcall(State.Notify, `Task Error: {data.Name}`, tostring(result), { Type = "error", Persistent = true })
		if not shown then warn("Task Error", data.Name, result) end
	end

	return nil
end

-- While anchored, only run jobs that respect the balloon radius.
const underJobs={token=true,prioritytoken=true,tokenlink=true,flower=true,sprinklers=true,preciseavoid=true}
const function run_fallback(): boolean
	local desired = if Stats.BluePop and StateConfig.ai_enabled and StateConfig.blue_strategy and StateConfig.ai_mode == "Blue Hive" then "bubbles|" .. (StateConfig.farm_order or "") else StateConfig.farm_order
	if appliedOrder ~= desired then
		appliedOrder = desired
		Order.Apply(Manager, appliedOrder)
	end
	for _, data in Fallback do
		if not running() or Context.Cancelled then
			return false
		end

		if
			EnabledTasks[data.Name]
			and (not Context.BalloonFarm or underJobs[data.Name] or data.Name=="bubbles" and Stats.BlueBubbles)
			and not (data.SkipConditions and should_skip(data.SkipConditions))
			and not run_task(data, true)
		then
			return false
		end
	end
	return true
end

const function Farm(task_context: Types.Context?): boolean
	table.clear(Context)

	if task_context then
		for k, v in task_context do
			Context[k] = v
		end
	end

	return run_fallback()
end

const function Start(selector)
	chooseFarm = selector
	Tasks.Add("farm", function()
		while RunService.Heartbeat:Wait() do
			if StateConfig.perf_slow and not StateConfig.autofarm then
				task.wait(0.2)
				continue
			end
			if State.Humanoid.Health == 0 then
				task.wait(0.2)
				continue
			end

			if running() then
				table.clear(Context)

				if State.Night then State.NightRevision=(State.NightRevision or 0)+1 end
				for _, data in Queue do
					if not running() then
						break
					end

					if not EnabledTasks[data.Name] then continue end
					if State.Night and not require("@s/features/night_policy").allowed(State.Night,data.Name,os.time(),StateConfig) then
						Monitor.skip(data.Name,"Outside night mode",os.clock(),State.Night)
					elseif data.Name ~= "menus" and IsPlayerFrozen() then
						Monitor.skip(data.Name,"Player frozen",os.clock(),State.Night)
					elseif data.SkipConditions and should_skip(data.SkipConditions) then
						Monitor.skip(data.Name,"Task condition",os.clock(),State.Night)
					else
						-- stylua: ignore start
						const result = run_task(data, false)
						if result == "farm" and running() and not Context.Cancelled then run_fallback() end
						State.Task1 = nil
						-- stylua: ignore end

						if not result or result == "farm" or Context.Cancelled then
							break
						end
					end
				end
			else
				task.wait(0.05)
			end
		end
	end)
end

return {
	Farm = Farm,
	Start = Start,
}

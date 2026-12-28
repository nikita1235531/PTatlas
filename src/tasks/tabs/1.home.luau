const Director = require("@s/features/ai/director")
const Controller = require("@s/features/ai/controller")
const Player = require("@s/services").LocalPlayer
const Tasks = require("@s/core/tasks")

const Config = require("@s/core/config")
const GetUpdateEvent = Config.GetUpdateEvent
const OnChange = Config.OnChange

const State = require("@s/state")
const Session = require("@s/features/ai/session")
const FindField = require("@s/movement/field").Find
const Metrics = require("@s/library/features/metrics")
const Overview = require("@s/library/features/overview")
const format = require("@s/utils/format")
const FormatNum = format.FormatNum
const FormatTime = format.FormatTime

const uptime = GetUpdateEvent("uptime")
const server_uptime = GetUpdateEvent("server_uptime")
const session_honey = GetUpdateEvent("session_honey")
const honey_per_hour = GetUpdateEvent("honey_per_hour")
const honey_last_hour = GetUpdateEvent("honey_last_hour")

if not uptime or not server_uptime or not session_honey or not honey_per_hour or not honey_last_hour then
	return false
end

const honey = Player.CoreStats.Honey
const server_time = workspace.ServerTime

const HOUR_SECONDS = 3600
const history_time: { number } = {}
const history_gain: { number } = {}

local head = 1
local tail = 0

local last_hour_honey = 0
local last_honey = honey.Value

local honey_start = last_honey
local start = os.clock()
local previous = start
local previousField: string? = nil

Tasks.Add("strategy", function()
	while true do
		local ok, err = pcall(Director, os.clock())
		if not ok then warn("PTatlas strategy", err) end
		task.wait(if not ok then 10 elseif Config.State.perf_slow then 2 else 1)
	end
end)

Tasks.Add("home", function()
	while true do
		const now = os.clock()
		const elapsed = now - start

		const current_honey = honey.Value
		const gained = current_honey - honey_start

		const delta = current_honey - last_honey
		last_honey = current_honey

		const cfg = Config.State
		local field = if cfg.autofarm and State.Humanoid.Health > 0 then State.FieldName else nil
		if field and FindField(State.Root.Position) ~= field then field = nil end
		Controller.Tick(now, field, now - previous, math.max(0, delta), previousField == field and now - previous <= 3)
		if field then
			if previousField == field and now - previous <= 3 then
				Session.Sample(field, State.Root.Position, math.max(0, delta), now-previous, now, cfg.ai_window)
			end
			previousField = field
		else
			previousField = nil
		end
		previous = now

		if delta > 0 then
			tail += 1
			history_time[tail] = now
			history_gain[tail] = delta
			last_hour_honey += delta
		end

		const cutoff = now - HOUR_SECONDS
		while head <= tail and history_time[head] <= cutoff do
			last_hour_honey -= history_gain[head]
			history_time[head] = nil
			history_gain[head] = nil
			head += 1
		end

		if head > tail then
			head = 1
			tail = 0
			last_hour_honey = 0
		end

		uptime(FormatTime(elapsed))
		server_uptime(FormatTime(server_time.Value))
		session_honey(FormatNum(gained))
		const rate = FormatNum(gained / math.max(elapsed, 1) * 3600)
		honey_per_hour(rate)
		const stats = Player.CoreStats
		const bag = if stats.Capacity.Value > 0 then math.clamp(stats.Pollen.Value / stats.Capacity.Value, 0, 1) else -1
		Metrics.Update(elapsed, delta, rate, FormatNum(gained), bag)
		honey_last_hour(FormatNum(math.max(0, last_hour_honey)))
		Overview.Refresh()
		task.wait(if cfg.perf_slow and (not State.SelectedTab or State.SelectedTab.Name ~= "Home") then 2 else 1)
	end
end)

OnChange("reset_stats", function()
	start = os.clock()
	Metrics.Reset()
	Session.Reset()
	previousField = nil
	const current_honey = honey.Value
	honey_start = current_honey
	last_honey = current_honey
	last_hour_honey = 0

	table.clear(history_time)
	table.clear(history_gain)

	head = 1
	tail = 0
end)

return true

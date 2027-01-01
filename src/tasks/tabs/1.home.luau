const Supplies = require("@s/features/ai/supplies")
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

local gained = 0
local start = os.clock()
local previous = start
local previousField: string? = nil

Tasks.Add("strategy", function()
	while true do
		local started = os.clock()
		local ok, err = pcall(Director, started)
		require("@s/features/ai/monitor").sample("AI / Strategy", os.clock()-started, ok)
		if not ok then
			require("@s/core/diagnostics").Record("Strategy", err)
		end
		task.wait(if not ok then 10 elseif Config.State.perf_slow then 2 else 1)
	end
end)

local function updateHome()
	const now = os.clock()
	const elapsed = now - start

	if State.SelectedTab and State.SelectedTab.Name == "AI" then
		local send = GetUpdateEvent("economy_buffs")
		local report = if Config.State.study_buffs then Supplies.Report(State.FieldName) else ""
		if send then
			send(if report == "" then "—" else report)
		end
	end
	const current_honey = honey.Value

	const delta = current_honey - last_honey
	last_honey = current_honey

	const cfg = Config.State
	-- Exclude rewards, travel, combat and respawns from learned yields.
	local live = cfg.autofarm and State.Root and State.Root.Parent and State.Humanoid and State.Humanoid.Health > 0
	local field = if live then State.FieldName else nil
	if field and FindField(State.Root.Position) ~= field then
		field = nil
	end
	local farming = field and State.Task1 and State.Task1.Name == "setfield" and State.Status == "farm"
		and not State.Context.Loot and not State.Context.Cancelled and not State.Context.Cancelled2
	local continuous = farming and previousField == field and now > previous and now - previous <= 3
	Controller.Tick(now, field, now - previous, math.max(0, delta), continuous)
	if farming then
		if continuous then
			if cfg.study_buffs then
				Supplies.Add(field, now - previous, math.max(0, delta), require("@s/remotes").GetBuffInfo)
			end
			Session.Sample(field, State.Root.Position, math.max(0, delta), now - previous, now, cfg.ai_window)
		end
		previousField = field
	else
		previousField = nil
	end
	previous = now

	if delta > 0 then
		gained += delta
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
end

Tasks.Add("home", function()
	while State.Active do
		local started = os.clock()
		local ok, err = pcall(updateHome)
		require("@s/features/ai/monitor").sample("Home / Analytics", os.clock()-started, ok)
		if not ok then
			previousField = nil
			require("@s/core/diagnostics").Record("Home", err)
		end
		local tab = State.SelectedTab
		task.wait(
			if not ok
				then 3
				elseif Config.State.perf_slow and (not tab or tab.Name ~= "Home" and tab.Name ~= "Planters") then 2
				else 1
		)
	end
end)

OnChange("reset_stats", function()
	start = os.clock()
	Metrics.Reset()
	Session.Reset()
	Supplies.Reset()
	previous = start
	previousField = nil
	if State.SelectedTab and State.SelectedTab.Name == "AI" then
		local send = GetUpdateEvent("economy_buffs")
		local report = if Config.State.study_buffs then Supplies.Report(State.FieldName) else ""
		if send then
			send(if report == "" then "—" else report)
		end
	end
	const current_honey = honey.Value
	gained = 0
	last_honey = current_honey
	last_hour_honey = 0

	table.clear(history_time)
	table.clear(history_gain)

	head = 1
	tail = 0
end)

return true

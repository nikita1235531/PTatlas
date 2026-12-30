local fs = require("@lune/fs")
local actions, enabled = {}, {}
local cfg = { balloons = false, stay_under_balloons = false, ai_balloon = 8, smart_balloon = true }
local state = { Context = {}, Task1 = { Name = "setfield" } }
local config = {
	State = cfg,
	OnChange = function(id, handler)
		actions[id] = handler
	end,
	Set = function(id, value, silent)
		assert(silent)
		cfg[id] = value
	end,
}
local function noop() end
local deps = {
	["@s/core/manager"] = { EnabledTasks = enabled },
	["@s/state"] = state,
	["@s/core/config"] = config,
}
local run = assert(loadstring(fs.readFile("src/ui_config_actions/2.farming.luau")))
setfenv(run, setmetatable({ require = function(id) return deps[id] or noop end }, { __index = getfenv() }))
run()
for _, key in { "balloons", "stay_under_balloons" } do
	local other = if key == "balloons" then "stay_under_balloons" else "balloons"
	cfg[key] = true
	actions[key](true)
	assert(cfg[other] and enabled.overlap)
	table.clear(state.Context)
	state.Context.BalloonFarm = true
	cfg[other] = false
	actions[other](false)
	assert(not cfg[key] and not cfg[other] and not enabled.overlap)
	assert(state.Context.Cancelled and state.Context.Cancelled2)
	assert(cfg.smart_balloon and cfg.ai_balloon == 8)
end
table.clear(state.Context)
state.Task1.Name = "bosses"
cfg.marks = true
actions.balloons(false)
assert(enabled.overlap and not state.Context.Cancelled)
print("Both balloon switches cancel shadow farming without changing conversion, marks or combat")

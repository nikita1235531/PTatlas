local fs = require("@lune/fs")
local funcs, actions, errors = {}, {}, {}
local function noop() end
local seen = 0
local state = { Active = true }
local stats = { Honey = { Value = 20 }, Capacity = { Value = 50 }, Pollen = { Value = 2 } }
local mods = {
	["@s/features/ai/supplies"] = { Reset = noop },
	["@s/features/ai/director"] = noop,
	["@s/features/ai/controller"] = { Tick = noop },
	["@s/features/ai/monitor"] = require("../../src/features/ai/monitor"),
	["@s/features/ai/session"] = { Reset = noop },
	["@s/services"] = { LocalPlayer = { CoreStats = stats } },
	["@s/core/tasks"] = {
		Add = function(name, fn)
			funcs[name] = coroutine.create(fn)
		end,
	},
	["@s/core/config"] = {
		State = {},
		GetUpdateEvent = function()
			return noop
		end,
		OnChange = function(id, fn)
			actions[id] = fn
		end,
	},
	["@s/state"] = state,
	["@s/movement/field"] = {},
	["@s/library/features/metrics"] = { Reset = noop, Update = noop },
	["@s/library/features/overview"] = {
		Refresh = function()
			seen += 1
			if seen == 1 then
				error("temporary GUI failure")
			end
		end,
	},
	["@s/utils/format"] = { FormatTime = tostring, FormatNum = tostring },
	["@s/core/diagnostics"] = {
		Record = function(key)
			table.insert(errors, key)
		end,
	},
}
local fn = assert(loadstring(fs.readFile("src/tasks/tabs/1.home.luau")))
setfenv(
	fn,
	setmetatable({
		workspace = { ServerTime = { Value = 100 } },
		task = { wait = coroutine.yield },
		require = function(id)
			return assert(mods[id], id)
		end,
	}, { __index = getfenv() })
)
fn()
assert(coroutine.resume(funcs.home))
assert(errors[1] == "Home")
assert(coroutine.resume(funcs.home))
assert(seen == 2 and #errors == 1)
local row=mods["@s/features/ai/monitor"].snapshot(false)[1]
assert(row.name=="Home / Analytics" and row.runs==2 and row.errors==1)
actions.reset_stats()
state.Active = false
assert(coroutine.resume(funcs.home))
assert(coroutine.status(funcs.home) == "dead")
print("Home resumes after a transient GUI failure and exits on unload")

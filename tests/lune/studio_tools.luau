local D = require("../../src/library/features/studio_data")
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local code = "UNI1-112233-ABCDEF-123456-FFAACC"
assert(D.palette(code)[2] == "#ABCDEF" and not D.palette(code .. "!") and not D.palette({}))
assert(not D.forecast(100, 59, 0, 500, 8))
local rate, total, eta = D.forecast(1200, 120, 100, 700, 8)
assert(rate == 36000 and total == 288000 and eta == 60)
assert(table.concat(D.order({ 4, 4, 0, 2, 7 }), ",") == "4,2,1,3,5")
local rows = {}
for i = 1, 25 do
	D.record(rows, i, 70, 100, 0)
end
D.record(rows, 25, 100, 200, 1)
assert(#rows == 10 and rows[1].gain == 200 and rows[2].stamp == 24)
local noop = function() end
local callbacks, labels = {}, {}
local cfg = {
	studio_hours = 8,
	studio_goal = "700",
	studio_canvas = "#112233",
	studio_surface = "#ABCDEF",
	studio_accent = "#123456",
	studio_text = "#FFAACC",
	theme = "Blue",
	perf_mode = "Standard",
	perf_light = false,
	perf_auto = false,
	reduce_motion = false,
	hud_compact = false,
}
local sample, audit, close
local C = {
	State = cfg,
	Values = cfg,
	Defaults = table.clone(cfg),
	RunAction = noop,
	SetAudit = function(fn)
		audit = fn
	end,
	Set = function(k, v)
		if audit then
			audit(k, cfg[k], v)
		end
		cfg[k] = v
	end,
	OnChange = function(id, f)
		callbacks[id] = f
	end,
	GetUpdateEvent = function(k)
		return function(s)
			labels[k] = s
		end
	end,
}
local policy = {
	now = os.time,
	Expires = 0,
	ID = "abcdef123456",
	countdown = function()
		return "Forever"
	end,
}
local mods = {
	["@s/core/config"] = C,
	["@s/library/preferences"] = {
		Extra = {},
		Save = noop,
		Text = tostring,
		English = function()
			return true
		end,
	},
	["@s/library/features/studio_data"] = D,
	["@s/library/features/shortcuts"] = { Init = noop, Names = { theme = "Theme" } },
	["@s/features/ai/session"] = { Performance = { FPS = 60 } },
	["@s/features/ai/analytics"] = { SessionTokens = { picked = 125, missed = 5 } },
	["@s/library/features/metrics"] = {
		Bind = function(_, f)
			sample = f
		end,
	},
	["@s/utils/format"] = { FormatTime = tostring, FormatNum = tostring },
	["@s/checks/key_policy"] = policy,
	["@s/state"] = {},
	["@s/services"] = { LocalPlayer = { UserId = 1, Name = "Test", CoreStats = { Honey = { Value = 100 } } } },
	["@s/library/features/panel_kit"] = {
		T = function(_, s)
			return s
		end,
	},
}
local function load(name)
	local fn = assert(loadstring(fs.readFile("src/" .. name .. ".luau")))
	setfenv(
		fn,
		setmetatable({
			require = function(k)
				return assert(mods[k], k)
			end,
		}, { __index = getfenv() })
	)
	return fn()
end
mods["@s/integrations/studio_cloud"] = load("integrations/studio_cloud")
load("library/features/studio")({ Screen = { Destroying = {
	Once = function(_, f)
		close = f
	end,
} } })
sample({}, "10", "1200", 0, 120, 1200)
assert(
	labels.studio_forecast:find("288000")
		and labels.studio_profile:find("125")
		and labels.studio_badges:find("Collector")
)
callbacks.studio_apply()
assert(cfg.theme == "Custom" and cfg.color == "#123456")
callbacks.studio_undo()
assert(cfg.theme == "Blue")
callbacks.studio_light()
assert(cfg.perf_mode == "BlueStacks" and cfg.perf_light)
callbacks.studio_restore()
assert(cfg.perf_mode == "Standard" and not cfg.perf_light)
callbacks.studio_upload()
assert(labels.studio_cloud == "Cloud not connected")
close()
assert(not audit)
print("Studio forecast, achievements, undo, light preset, disconnected cloud and teardown passed")

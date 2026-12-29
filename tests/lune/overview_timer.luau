local fs = require("@lune/fs")
local values = {}
local label = {
	Visible = true,
	IsA = function()
		return true
	end,
}
local gui = {
	FindFirstChild = function()
		return label
	end,
}
local spawn = {
	FindFirstChild = function()
		return gui
	end,
}
local folder = {
	FindFirstChild = function()
		return spawn
	end,
}
local mods = {
	["@s/library/preferences"] = { Text = tostring },
	["@s/state"] = { SelectedTab = { Name = "Combat" } },
	["@s/core/config"] = {
		GetUpdateEvent = function(id)
			return function(value)
				values[id] = value
			end
		end,
	},
	["@s/services"] = {},
	["@s/movement/field"] = {},
	["@s/features/boss_timer"] = require("../../src/features/boss_timer"),
}
local fn = assert(loadstring(fs.readFile("src/library/features/overview.luau")))
setfenv(
	fn,
	setmetatable({
		workspace = {
			FindFirstChild = function()
				return folder
			end,
		},
		require = function(id)
			return assert(mods[id], id)
		end,
	}, { __index = getfenv() })
)
local view = fn()
for raw, expected in
	{
		["01:05:42"] = "01:05:42",
		["1:16:09:21"] = "1:16:09:21",
		["Tunnel Bear: 1:15:00"] = "1:15:00",
		[" 12:45 "] = "12:45",
		[""] = "—",
	}
do
	label.Text = raw
	view.Refresh()
	assert(values.home_boss_1 == expected, raw)
	assert(values.boss_timer_1 == "Tunnel Bear: " .. expected)
end
label.Visible = false
view.Refresh()
assert(values.home_boss_1 == "Ready")
print("Boss countdown prefixes, bare days/hours, empty and ready passed")

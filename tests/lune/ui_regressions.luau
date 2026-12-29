local fs = require("@lune/fs")
local r = require("@lune/roblox")
local data = {
	extra = {
		mainPos = { 0, "broken", 0, 10 },
		hudPos = { 0, 10, 0, 20 },
		["window:map"] = { 20, 30, 340, "x" },
		theme = "Blue",
	},
	pins = { "theme", "theme", "ui_scale" },
	width = 400,
	height = 300,
}
local mods = {
	["@s/core/storage"] = { Folder = "test" },
	["@s/services"] = { HttpService = {
		JSONDecode = function()
			return data
		end,
	} },
	["@s/library/ru"] = tostring,
}
local function load(name)
	local f = assert(loadstring(fs.readFile("src/library/" .. name .. ".luau")))
	setfenv(
		f,
		setmetatable({
			require = function(key)
				return assert(mods[key], key)
			end,
			Instance = {
				new = function()
					return {}
				end,
			},
			Vector2 = r.Vector2,
			UDim2 = r.UDim2,
			isfile = function()
				return true
			end,
			readfile = function()
				return "{}"
			end,
			task = { delay = function() end },
		}, { __index = getfenv() })
	)
	return f()
end
local prefs = load("preferences")
assert(not prefs.Extra.mainPos and not prefs.Extra["window:map"])
assert(prefs.Extra.hudPos[2] == 10 and prefs.Extra.theme == "Blue" and #prefs.Pins == 2)
mods["@s/library/preferences"] = prefs
mods["@s/library/elements/bounds"] = require("../../src/library/elements/bounds")
local listeners = {}
local node = {
	GetPropertyChangedSignal = function(_, id)
		return {
			Connect = function(_, cb)
				listeners[id] = cb
			end,
		}
	end,
}
prefs.Extra["window:map"] = { 40, 50, 300, 200 }
local win = {
	GetPhysicalSize = function()
		return r.Vector2.new(300, 200)
	end,
	GetExpandedSize = function()
		return r.Vector2.new(300, 200)
	end,
	SetSize = function()
		node.Position = r.UDim2.fromOffset(10, 10)
		if listeners.Position then
			listeners.Position()
		end
	end,
}
local restore = load("features/remember")(node, win, { AbsoluteSize = r.Vector2.new(1000, 800) }, "map")
assert(restore() and node.Position == r.UDim2.fromOffset(40, 50))
assert(restore() and node.Position == r.UDim2.fromOffset(40, 50))
local settings = require("../../src/features/amulet_settings")
local actions, values = {}, {}
local rows
settings({
	State = values,
	OnChange = function(id, f)
		actions[id] = f
	end,
	Set = function(id, v)
		values[id] = v
	end,
}, function(_, _, get)
	rows = get()
end, tostring, {})
for _, key in { "kb", "snail", "ant", "cog" } do
	local id = "amulet_" .. key
	actions[id .. "_open"]()
	rows[1].Click()
	assert(values[id] and not values[id .. "_old"])
	rows[2].Click()
	assert(values[id .. "_old"] and not values.amulet_replace)
	actions[id .. "_open"]()
	rows[1].Click()
	assert(not values[id])
end
print("Corrupt preferences, modal position and independent amulet settings passed")

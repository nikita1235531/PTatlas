-- Run from project root with lune run tests/lune/field_tween.luau
local fs = require("@lune/fs")
local Vector3 = require("@lune/roblox").Vector3
local state = {
	Character = {},
	Root = { Position = Vector3.new(12, 4, -7) },
	Humanoid = { Move = function() end },
}
local config = { route_tween = true, cannon = true, jump_shortcuts = true, glider = true }
local landing = Vector3.new(-120, 26, 90)
local detour = { { Position = Vector3.new(80, 14, 35), Label = "" }, { Position = landing, Label = "" } }
local calls = {}
local reached = true
local modules = {
	["@s/types"] = {},
	["@s/state"] = state,
	["@s/services"] = {},
	["@s/core/config"] = { State = config },
	["@s/movement/field"] = { FieldNames = { ["Pine Tree Forest"] = true, ["Coconut Field"] = true } },
	["@s/movement/walk"] = {
		WaitUntilLanded = function()
			table.insert(calls, "land")
		end,
		Stopped = function()
			return false
		end,
		WalkRoute = function()
			table.insert(calls, "walk")
			return true
		end,
	},
	["@s/movement/pathfinding/route_rules"] = function() end,
	["@s/movement/pathfinding/paths"] = function()
		error("unexpected special action")
	end,
	["@s/movement/pathfinding/find_nodes"] = {
		Find = function()
			return 1, 2
		end,
	},
	["@s/movement/pathfinding/search"] = function()
		table.insert(calls, "search")
		return detour
	end,
	["@s/movement/pathfinding/glide"] = {
		GetRoute = function(_, path)
			table.insert(calls, "glide")
			return path
		end,
	},
	["@s/movement/pathfinding/route_tween"] = {
		Run = function(character, humanoid, root, path, first, last)
			assert(character == state.Character and humanoid == state.Humanoid and root == state.Root)
			assert(first == 1 and last == #path and path[last].Position == landing and path[last].Label == "")
			table.insert(calls, if path == detour then "route" else "direct")
			if path ~= detour then
				assert(#path == 1)
			end
			return reached
		end,
	},
}
local run = assert(loadstring(fs.readFile("src/movement/pathfinding/init.luau")))
setfenv(
	run,
	setmetatable({
		Vector3 = Vector3,
		require = function(name)
			if name:find("/mesh_data/", 1, true) then
				return {}
			end
			return assert(modules[name], name)
		end,
	}, { __index = getfenv() })
)
local paths = run()
local pathfind = paths.Pathfind
local function check(name, path, expected)
	table.clear(calls)
	assert(pathfind(landing, name, path) == reached)
	assert(table.concat(calls, " ") == expected, table.concat(calls, " "))
end
check("Pine Tree Forest", nil, "direct")
reached = false
check("Coconut Field", nil, "direct") -- Cancellation must not trigger a fallback route.
reached = true
check("Hive", nil, "direct")
check("Coconut Field", detour, "direct")
check(nil, detour, "direct")
check("Glue Dispenser", nil, "direct")
table.clear(calls)
assert(paths.GetPath(state.Root.Position, landing, nil, nil, {}, {}) == detour)
assert(table.concat(calls, " ") == "search") -- Farm paths still avoid hazards.
config.route_tween = false
check("Pine Tree Forest", nil, "land search glide walk walk")
print("Field Tween passed direct travel, cancellation, hive, explicit path and walking checks")

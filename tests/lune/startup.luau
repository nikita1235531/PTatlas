local fs = require("@lune/fs")
local globals = {}
local count = 0
local supported = false
local fail = false
local function noop() end
local screen = {
	Destroy = function()
		globals.atlas = nil
	end,
}
local mods = {
	["@s/checks/key_session"] = function() return true end,
	["@s/checks/key_gate"] = function()
		return true
	end,
	["@s/services"] = { LocalPlayer = {}, WaitWhile = noop },
	["@s/checks/executor_support"] = function()
		return supported
	end,
	["@s/ui_config_actions"] = noop,
	["@s/movement/field"] = {
		Load = function()
			if fail then
				error("load failed")
			end
		end,
	},
	["@s/ui_schema"] = {},
	["@s/ui_modals"] = { Schemas = {} },
	["@s/core/config"] = { GenerateDefaults = noop },
	["@s/utils/config"] = {},
	["@s/utils/autoload"] = {
		LoadPlayerConfig = function()
			assert(not globals.atlas)
		end,
	},
	["@s/core/storage"] = { Slot = "" },
	["@s/build_title"] = "Universe",
	["@s/library"] = function()
		globals.atlas = screen
		return { Screen = screen, Load = noop }
	end,
	["@s/library/features/dashboard"] = noop,
	["@s/library/features/wrapped"] = noop,
	["@s/library/features/cosmetics"] = noop,
	["@s/library/features/doctor"] = noop,
	["@s/library/features/palette_editor"] = noop,
	["@s/library/features/studio"] = noop,
	["@s/checks/hive"] = noop,
	["@s/state"] = { Active = true },
	["@s/listeners/hooks"] = {},
	["@s/tasks/setup"] = {},
	["@s/features/night"] = noop,
	["@s/integrations/storm_sync"] = noop,
	["@s/integrations/live"] = noop,
	["@s/features/atlas"] = {},
	["@s/tasks"] = {
		Start = function()
			count += 1
		end,
	},
}
local function run()
	local f = assert(loadstring(fs.readFile("src/main.luau")))
	setfenv(
		f,
		setmetatable({
			_G = globals,
			game = {
				IsLoaded = function()
					return true
				end,
			},
			require = function(key)
				return assert(mods[key], key)
			end,
		}, { __index = getfenv() })
	)
	f()
end
run()
assert(not globals.loading and count == 0)
mods["@s/checks/key_gate"] = function()
	return false
end
supported = true
run()
assert(count == 0 and not globals.loading)
mods["@s/checks/key_gate"] = function()
	return true
end
supported = true
fail = true
assert(not pcall(run) and not globals.loading)
fail = false
local active = mods["@s/checks/key_session"]
mods["@s/checks/key_session"] = function(s) s:Destroy() return false end
run()
assert(count == 0 and not globals.atlas and not globals.loading)
mods["@s/checks/key_session"] = active
run()
run()
assert(count == 2 and not globals.loading)
mods["@s/checks/hive"] = function()
	globals.atlas = nil
end
run()
assert(count == 2)
print("Startup lock recovery, reload and cancellation during hive claim passed")

local gui = mods["@s/services"].LocalPlayer
local gateCalls = 0
mods["@s/checks/key_gate"] = function() gateCalls+=1 return false end
globals.loading = true
run()
assert(globals.loading and gateCalls==0)
gui.PlayerGui = {FindFirstChild=function(_,name)
	assert(name=="UniverseAccess")
	return {IsA=function(_,kind) return kind=="ScreenGui" end,
		FindFirstChild=function(_,n) return n=="Backdrop" end,
		Destroy=function() globals.loading=nil end}
end}
run()
assert(not globals.loading and gateCalls==1)
print("A pending login can be replaced without skipping verification")

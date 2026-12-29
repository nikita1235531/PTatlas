local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local cfg = {
	autofarm = true,
	work_mode = "Royal Jelly",
	work_row = 1,
	work_col = 1,
	work_target = "Lion",
	work_limit = 10,
	recipe_1 = "Oil",
	quantity_1 = 2,
	recipe_2 = "Glue",
	quantity_2 = 1,
	supply_reserve = 0,
}
local tick, now = nil, 0
local calls, buttons = {}, {}
local state = { Active=true, Humanoid={Health=100}, Root = { Parent = true, Position = V.zero }, Context = {} }
local data =
	{ Eggs = { RoyalJelly = 30 }, Honeycomb = { x1 = { y1 = { Type = "Basic", Traits = {} } } }, PlaytimeAtLoad = 0, LoadTime = 0 }
local rs = { BlenderRecipes = "recipes", BeeTypes = "bees", AutoJellyTools = "auto" }
local r = {
	Cache = function()
		return data
	end,
	InRoboRound = function()
		return false
	end,
	StatTools = {
		CheckIfRoboBearChallengeIsActive = function()
			return false
		end,
	},
	Event = {},
}
function r.Event.ConstructHiveCellFromEgg(x, y, id, count)
	assert(x == 1 and y == 1 and id == "RoyalJelly" and count == 1)
	table.insert(calls, id)
	return 29, true, { x1 = { y1 = { Type = "Lion", Traits = {} } } }
end
function r.Event.BlenderCommand(action, order)
	table.insert(calls, order and order.Recipe or action)
	if order then
		return { StartTime = now, Count = order.Count, Recipe = order.Recipe }
	end
	return true
end
local world = {
	GetServerTimeNow = function()
		return now
	end,
	Toys = {
		FindFirstChild = function()
			return {
				FindFirstChild = function()
					return { Position = V.zero }
				end,
			}
		end,
	},
}
local modules = {
	["@s/core/config"] = {
		State = cfg,
		OnChange = function(id, f)
			buttons[id] = f
		end,
		GetUpdateEvent = function() end,
	},
	["@s/core/manager"] = {
		EnabledTasks = {},
		Add = function(_, f)
			tick = f
		end,
	},
	["@s/core/diagnostics"] = {
		Record = function(_, err)
			error(err)
		end,
	},
	["@s/services"] = { LocalPlayer = { SpawnPos = { Value = { Position = V.zero } } }, ReplicatedStorage = rs },
	["@s/state"] = state,
	["@s/types"] = {},
	["@s/remotes"] = r,
	["@s/movement"] = {
		Move = function()
			buttons.work_stop()
			return true
		end,
	},
	["@s/movement/shops"] = {},
	["@s/features/runes"] = {},
	["@s/features/toys"] = {},
	["@s/features/beequips"] = {},
	["@s/features/game_panel"] = { Find = function() end },
	["@s/library/preferences"] = { Text = tostring },
	recipes = {
		Get = function()
			return { Time = 10, Ingredients = { { Type = "RoyalJelly", Category = "Eggs", Amount = 1 } } }
		end,
	},
	bees = {
		GetStat = function()
			return "Common"
		end,
	},
	auto = {
		GetTargetableBeeTypes = function()
			return { { Name = "Lion" } }
		end,
		IsOn = function()
			return false
		end,
		GetSettings = function()
			return {}
		end,
	},
}
local env = setmetatable({
	os = {
		clock = function()
			return now
		end,
	},
	workspace = world,
	game = {
		ReplicatedStorage = rs,
		GetService = function()
			return rs
		end,
	},
	require = function(id)
		return assert(modules[id], id)
	end,
}, { __index = getfenv() })
for _, path in
	{ "features/hive", "features/blender", "features/workshop", "features/progression", "tasks/main/26.workshop" }
do
	local fn = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(fn, env)
	modules["@s/" .. path] = fn()
end
local function step(s)
	now += s
	tick()
end
buttons.work_run(nil, nil, true)
step(1)
assert(#calls == 0)
state.Root.Position = V.new(100, 0, 0)
buttons.work_run()
step(1)
state.Root.Position = V.zero
step(2)
assert(#calls == 0)
buttons.work_run()
step(1)
step(1)
assert(#calls == 1 and calls[1] == "RoyalJelly")
buttons.blend_run()
step(1)
step(10)
assert(#calls == 2 and calls[2] == "Oil")
step(10)
step(10)
step(10)
assert(table.concat(calls, ",") == "RoyalJelly,Oil,StopOrder,Glue,StopOrder")
buttons.blend_run()
step(10)
buttons.blend_stop()
step(30)
assert(data.BlenderState.Recipe == "Oil" and #calls == 6)
print("Workshop integration passed: load, cancel during travel, target stop, timed queue and no early collection")
local offer = "Hat"
r.IsGateOpen = function()
	return true
end
modules["@s/movement/shops"].DapperBeequipShop = V.zero
modules["@s/features/beequips"].FindOffer = function(_, _, used)
	if used.A then
		return nil
	end
	return "A", offer
end
cfg.dapper = true
cfg.shop_targets = { Hat = true }
cfg.dapper_slots = 5
cfg.shop_limit = 1
function r.Event.ItemPackageEvent(action, p)
	assert(action == "Purchase" and p.Type == "A")
	table.insert(calls, p.Type)
	return true
end
buttons.shop_once()
step(1)
step(31)
assert(#calls == 7 and calls[7] == "A")
cfg.stacker = true
cfg.stack_limit = 1
cfg.stacker_stickers = { Bear = true }
rs.StickerStack = "stack"
modules.stack = {
	IsOffCooldown = function()
		return true
	end,
	GetDonatableStickerFiles = function()
		return {
			{
				GetTypeDef = function()
					return { CosmeticType = "Sticker", Name = "Bear" }
				end,
				IsPlaced = function()
					return false
				end,
			},
		}
	end,
}
r.Event.StickerStackActivate = function(file)
	table.insert(calls, file:GetTypeDef().Name)
end
buttons.stack_once()
step(1)
step(31)
assert(#calls == 8 and calls[8] == "Bear")
print("Session caps passed for Dapper Bear and Sticker Stack")
buttons.stack_once()
buttons.profile_changing()
step(35)
assert(#calls==8,"Spending continued after profile switch")
buttons.stack_once()
state.Humanoid.Health=0
step(2)
assert(#calls==8,"Workshop ran after death")
state.Humanoid.Health=100
state.Context.Cancelled2=true
step(2)
assert(#calls==8,"Cancelled movement spent resources")
state.Context.Cancelled2=nil
buttons.stack_stop()
print("Profile changes, death and second cancellation block workshop spending")

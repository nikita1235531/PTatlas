-- Exercise the imported modules together with live, mutating planter references.
local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local field = "Pine Tree Forest"
local pos = V.new(8, 0, 0)
local cfg = { autofarm=true,planters_enabled = true, planters_method = "Manual", quest_allowed_planters = {} }
local pots, saved, now = {}, nil, 10
local ctx = {}
local state = { Humanoid={Health=100,WalkSpeed=20},Root = { Position = pos }, Context = ctx, Console = { Status = function() end, Warn = error } }
local remotes = {
	GetPlanters = function()
		return pots
	end,
	Cache = function()
		return { Eggs = { PlasticPlanter = 2 } }
	end,
	PlanterTypes = {
		Plastic = {
			DisplayName = "Plastic Planter",
			Reusable = true,
			MaxGrowth = 3600,
			GrowthMultipliers = { Zones = {}, Colors = {} },
			NectarMultipliers = {},
		},
	},
	GetBuffTile = function() end,
	Event = {},
	InRoboRound = function()
		return false
	end,
}
local sends, harvests = 0, 0
function remotes.Event.PlayerActivesCommand(data)
	assert(data.Name == "Plastic Planter" and #pots == 0)
	sends += 1
	pots[1] = { IsMine = true, Active = true, Type = "Plastic", ActorID = sends, Pos = pos, GrowthPercent = 0 }
end
function remotes.Event.PlanterModelCollect(id)
	assert(id == pots[1].ActorID)
	harvests += 1
	pots[1].Active = false
	table.clear(pots)
end
local mods = {
	["@s/movement/token_walk"]={},
	["@s/features/planter_mobile"]=require("../../src/features/planter_mobile"),
	["@s/types"] = {},
	["@s/state"] = state,
	["@s/core/config"] = { State = cfg, Values = cfg },
	["@s/core/storage"] = { Folder = "atlas_test" },
	["@s/services"] = {
		LocalPlayer = { UserId = 7 },
		HttpService = {
			JSONEncode = function()
				return "{}"
			end,
		},
		WaitWhile = function(f)
			assert(not f())
		end,
		RunService = { Heartbeat = {
			Wait = function()
				now += 1
			end,
		} },
	},
	["@s/remotes"] = remotes,
	["@s/tasks"] = {
		Farm = function(options)
			assert(options.Loot)
		end,
	},
	["@s/listeners/state"] = { Items = { TokensIdMap={}, Field = {} } },
	["@s/movement"] = {
		Move = function(target)
			assert(target == pos)
			return true
		end,
	},
	["@s/movement/field"] = {
		FieldNames = { [field] = true },
		FieldColors = { [field] = "Blue" },
		AllFields = { field },
		Find = function(target)
			assert(target == pos)
			return field
		end,
		Set = function(name)
			assert(name == field)
		end,
	},
}
local function load(path)
	local code = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(
		code,
		setmetatable({
			require = function(k)
				return assert(mods[k], k)
			end,
			task={wait=function(dt) now+=dt end},
			os = {
				time = function()
					return 1000
				end,
				clock = function()
					return now
				end,
			},
			workspace = { FlowerZones = {
				FindFirstChild = function(_, name)
					assert(name == field)
					return { Position = pos }
				end,
			} },
			isfile = function()
				return false
			end,
			writefile = function(name)
				saved = name
			end,
		}, { __index = getfenv() })
	)
	local result = code()
	mods["@s/" .. path:gsub("/init$", "")] = result
	return result
end
for _, k in { "nectars", "nectar_fields", "planter_items" } do
	load("utils/constants/planters/" .. k)
end
load("features/planter_loot")
for _, k in { "init", "plant", "harvest", "manual", "cycles", "nectar", "quests" } do
	load("features/atlas/planters/" .. k)
end
local run = load("features/atlas/planters/run")
local function cycle()
	return run(ctx, {}, error)
end
local m = "planters_manual_planter1_"
cfg[m .. "plant"], cfg[m .. "harvest"] = true, true
cfg[m .. "harvest_at_percentage"], cfg[m .. "harvest_at"] = true, 100
cfg[m .. "planter"], cfg[m .. "field1"] = "Plastic Planter", field
assert(cycle() and sends == 1)
assert(cycle() and sends == 1 and harvests == 0)
pots[1].GrowthPercent = 1
assert(not cycle() and harvests == 1 and saved == "atlas_test/_planters_7.json")
local c = "planters_cycles_cycle1_"
cfg.planters_method = "Cycles"
cfg[c .. "planter1"], cfg[c .. "field1"] = "Plastic Planter", field
cfg[c .. "harvest_at_percentage"], cfg[c .. "harvest_at"] = true, 100
assert(cycle() and sends == 2)
cfg.planters_method = "Nectar"
cfg.planters_nectar_allowed_planters = { ["Plastic Planter"] = true }
cfg.planters_nectar_fields_bl = {}
cfg.planters_nectar_ignore_field_degradation = true
cfg.planters_nectar_harvest_atpercentage = true
cfg.planters_nectar_harvest_at = 100
cfg.planters_nectar_comforting = true
cfg.planters_nectar_comforting_min = 12
cfg.planters_nectar_comforting_p = 1
pots[1].GrowthPercent = 1
cfg.perf_mode="BlueStacks"
local taps=0
remotes.PromptCollect=function(id)
	assert(not pots[1].Collected and pots[1].ActorID==id)
	taps+=1
	remotes.Event.PlanterModelCollect(id)
end
assert(not cycle() and harvests == 2 and taps==1)
cfg.perf_mode="Standard"
remotes.PromptCollect=nil
assert(cycle() and sends == 3)
ctx.Cancelled = true
pots[1].GrowthPercent = 1
assert(not cycle() and harvests == 2)
ctx.Cancelled = false
cfg.planters_enabled = false
cfg.quest_enabled, cfg.quest_planters = true, true
cfg.quest_allowed_planters = { ["Plastic Planter"] = true }
assert(not run(ctx, { { Type = "Planter Tokens", Field = field } }, error) and harvests == 3)
print("Atlas Manual, Cycles, Nectar, quest harvest, slot isolation and cancellation passed")

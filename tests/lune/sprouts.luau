local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local now = 0
local cfg = {
	autofarm = true,
	field = "A",
	sprouts_enabled = true,
	sprouts_fields_bl = {},
	sprouts_rarity_bl = { Basic = true },
	sprouts_collect = true,
}
local state = {
	Root = { Position = V.zero },
	Humanoid = { WalkSpeed = 24, Health = 100 },
	FieldName = "A",
	FieldPosition = V.zero,
	Active = true,
	Context = {},
	Console = { Status = function() end, Log = function() end },
}
local field = {
	PriorityTokenLoot = { [2] = V.xAxis * 10 },
	PriorityToken = {},
	TokenLink = { [1] = V.xAxis * 4 },
	BuffToken = {},
	TreatToken = {},
	Token = { [3] = V.xAxis },
}
local records = { {}, { Rare = true }, {}, {} }
local items = { Field = { A = field, B = { Token = { [5] = V.zero } } }, TokensIdMap = records, Sprout = {} }
local collected = {}
local delayed = false
local cancel = false
local function wait(dt)
	now += dt
	if now >= 1 and not delayed then
		delayed = true
		field.TreatToken[4] = V.xAxis * 2
	end
	if cancel then
		state.Context.Cancelled = true
	end
end
local function noop() end
local actions = {}
local run
local calls = 0
local data = { Eggs = { MagicBean = 3 }, PlayerActiveTimes = {} }
local mods = {
	["@s/types"] = {},
	["@s/state"] = state,
	["@s/listeners/state"] = { Items = items },
	["@s/core/config"] = {
		State = cfg,
		OnChange = function(id, f)
			actions[id] = f
		end,
		GetUpdateEvent = noop,
	},
	["@s/utils/hit"] = noop,
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
	["@s/tasks/farm/avoid/32.overlap"] = noop,
	["@s/features/atlas/inside"] = require("../../src/features/atlas/inside"),
	["@s/remotes"] = {
		Cache = function()
			return data
		end,
		Event = {
			PlayerActivesCommand = function()
				calls += 1
			end,
		},
	},
	["@s/movement/token_walk"] = {
		Reachable = function(t)
			return t ~= nil
		end,
		Collect = function(ctx, pos, bucket, id)
			assert(ctx.Loot and not ctx.BalloonFarm)
			bucket[id] = nil
			table.insert(collected, id)
			ctx.IgnoreFlower = true
			return true
		end,
	},
	["@s/core/manager"] = {
		EnabledTasks = {},
		Add = function(_, fn)
			run = fn
		end,
	},
	["@s/movement"] = {},
	["@s/movement/pathfinding"] = {},
	["@s/movement/field"] = {
		Find = function()
			return "A"
		end,
		Set = function(name)
			assert(name == "A")
		end,
	},
	["@s/services"] = {
		Lighting = { ClockTime = 10 },
		RunService = { Heartbeat = {
			Wait = function()
				wait(0.1)
			end,
		} },
		WaitWhile = function(cb, t)
			if cb() then
				wait(t)
			end
		end,
	},
	["@s/features/economy"] = {
		Protected = function()
			return false
		end,
	},
	["@s/tasks"] = {
		Farm = function(options)
			assert(options.SproutTarget and options.CenterFarm and options.Range == 24)
			for id in items.Sprout do
				id.Parent = nil
			end
			table.clear(items.Sprout)
		end,
	},
}
local function load(path)
	local f = assert(loadstring(fs.readFile("src/" .. path .. ".luau"), path))
	setfenv(
		f,
		setmetatable({
			os = {
				clock = function()
					return now
				end,
			},
			task = { wait = wait },
			Vector3 = V,
			require = function(name)
				return assert(mods[name], name)
			end,
		}, { __index = getfenv() })
	)
	mods["@s/" .. path] = f()
end
for _, path in
	{
		"features/atlas/tokenlink",
		"features/atlas/prioritytoken",
		"features/atlas/token",
		"features/sprout_loot",
		"tasks/main/13.sprouts",
	}
do
	load(path)
end
local id = { Parent = true }
items.Sprout[id] = { Rarity = 1, RarityName = "Basic", Field = "A", Pos = V.zero }
assert(run() and now == 0)
items.Sprout[id].RarityName = "Rare"
assert(run() and table.concat(collected, ",") == "1,2,3,4")
assert(not items.SproutLooting and not state.Context.Loot and now >= 4 and now < 5)
cancel = true
assert(mods["@s/features/sprout_loot"](state.Context, "A", 20) == 0 and state.Context.Cancelled)
cancel = false
state.Context.Cancelled = nil
cfg.sprouts_plant = true
actions.sprouts_amount(2)
assert(run() and calls == 1)
now += 15
assert(run() and calls == 1)
print("Sprout filters, Atlas link/rare/normal/late loot, cancellation and bean timeout passed")

local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
for _, mode in { "rbc", "ant" } do
	local fn, uses
	local cfg =
		{ autofarm = true, rbc_enabled = mode == "rbc", ant = mode == "ant", robo_limit = 1, ant_session_limit = 1 }
	local pad = { Position = V.zero }
	local toy = {
		FindFirstChild = function(_, key)
			if key == "Platform" then
				return pad
			end
		end,
	}
	local state = { Humanoid = { Health = 100 }, Root = { Position = V.new(100, 0, 0) } }
	local remotes = {
		Cache = function()
			return { Eggs = { AntPass = 1, RoboPass = 1 } }
		end,
		NPCData = { ["Robo Bear"] = { Model = toy } },
		InRoboRound = function()
			return false
		end,
		Button = function()
			uses = true
		end,
	}
	local moved = false
	local mods = {
		["@s/core/manager"] = {
			EnabledTasks = {},
			Add = function(_, task)
				fn = task
			end,
		},
		["@s/core/config"] = { State = cfg, OnChange = function() end },
		["@s/state"] = state,
		["@s/movement/field"] = {},
		["@s/remotes"] = remotes,
		["@s/movement"] = {
			Move = function()
				moved = true
				cfg.robo_limit = 0
				cfg.ant_session_limit = 0
				return true
			end,
		},
		["@s/services"] = {},
		["@s/listeners/state"] = {},
		["@s/features/challenge_policy"] = {},
		["@s/features/game_panel"] = {
			Find = function()
				return nil
			end,
		},
		["@s/library/preferences"] = {},
		["@s/listeners/events/flowers"] = {},
	}
	local f = assert(loadstring(fs.readFile("src/tasks/main/3.challenges.luau")))
	setfenv(
		f,
		setmetatable({
			os = {
				clock = function()
					return 100
				end,
			},
			workspace = {
				Toys = {
					FindFirstChild = function()
						return toy
					end,
				},
				FlowerZones = {
					FindFirstChild = function()
						return { Position = V.zero, Size = V.new(20, 1, 20) }
					end,
				},
			},
			require = function(key)
				return assert(mods[key], key)
			end,
		}, { __index = getfenv() })
	)
	f()
	fn({})
	assert(moved and not uses, mode)
end
print("Robo and Ant pass limits rechecked after travel")

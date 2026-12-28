-- Run from project root with lune run tests/lune/token_priority.luau
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local config = { priority_tokens = {} }
local field = { Token = {}, BuffToken = {}, PriorityToken = {}, PriorityTokenLoot = {} }
local records = {}
local chosen, selectToken
local modules = {
	["@s/types"] = {},
	["@s/core/config"] = { State = config },
	["@s/core/manager"] = {
		EnabledTasks = {},
		Add = function(name, callback)
			assert(name == "prioritytoken")
			selectToken = callback
		end,
	},
	["@s/state"] = { FieldName = "Test", Root = { Position = r.Vector3.zero }, Humanoid = { WalkSpeed = 20 } },
	["@s/listeners/state"] = { Items = { Field = { Test = field }, TokensIdMap = records } },
	["@s/movement/token_walk"] = {
		Reachable = function(record, distance, speed, now)
			return record and record.End > now + distance / speed
		end,
		Collect = function(_, _, source, id)
			assert(source[id])
			chosen = id
		end,
	},
	["@s/tasks/farm/check_range"] = function()
		return true
	end,
	["@s/utils/hit"] = function()
		return false
	end,
	["@s/remotes"] = {
		GetBuffTile = function()
			return { TimerDur = 40, TimerStart = 0 }
		end,
	},
	["@s/utils/constants/duped_tokens"] = require("../../src/utils/constants/duped_tokens"),
	["@s/utils/constants/lobs"] = require("../../src/utils/constants/lobs"),
}
local function loadModule(path)
	local run = assert(loadstring(fs.readFile(path)))
	setfenv(
		run,
		setmetatable({
			require = function(id)
				return assert(modules[id], id)
			end,
			workspace = {
				GetServerTimeNow = function()
					return 0
				end,
			},
		}, { __index = getfenv() })
	)
	return run()
end
local catalog = loadModule("src/utils/constants/priority_tokens.luau")
local seen = {}
for _, entry in catalog.Choices do
	assert(not seen[entry.Name] and catalog.Identify(entry.Icon) == entry.Name)
	seen[entry.Name] = true
end
assert(catalog.Identify("http://www.roblox.com/asset/?id=253828517") == "Melody")
assert(not catalog.Identify("rbxassetid://1472135114") and not catalog.Identify("unknown"))

loadModule("src/tasks/farm/tokens/26.prioritytoken.luau")
field.Token[1] = r.Vector3.new(4, 0, 0)
field.BuffToken[2] = { Pos = r.Vector3.new(2, 0, 0), Name = "Focus" }
records[1] = { PriorityName = "Inspire", End = math.huge }
records[2] = { PriorityName = "Focus", End = math.huge }
local function expect(id, loot)
	chosen = nil
	selectToken({}, loot)
	assert(chosen == id, `expected {id}, got {chosen}`)
end
expect(nil)
config.priority_tokens = { Inspire = true }
expect(1)
config.priority_tokens.Focus = true
expect(2)
expect(2, true)
records[2].End = 0
expect(1)
field.Token[1] = r.Vector3.new(4, 12, 0)
expect(nil)
config.priority_tokens = {}
records[3] = { End = math.huge }
field.PriorityTokenLoot[3] = r.Vector3.new(6, 0, 0)
expect(3)
print("Token priority checks passed")

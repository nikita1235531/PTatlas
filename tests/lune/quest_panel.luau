local fs = require("@lune/fs")
local r = require("@lune/roblox")
local model = require("../../src/features/quest_panel")
local data = { Quests = { Active = { { Name = "A" }, { Name = "B" }, { Name = "Missing" } } } }
local api = {
	Cache = function()
		return data
	end,
	SecureCall = function(f)
		return f()
	end,
	QuestData = {
		A = {
			NPC = "Black Bear",
			DisplayName = function()
				return "First"
			end,
			Tasks = { { Description = "Gather pollen" }, {
				Description = function()
					return "Collect tokens"
				end,
			} },
		},
		B = {
			NPC = "Polar Bear",
			Tasks = function()
				return { { Type = "Drink" } }
			end,
		},
	},
}
function api.QuestProgress(_, _, _, name)
	if name == "A" then
		return { { 1, 10, 10 }, { 0.5, 50, 100 } }
	end
	return { { nil, 4, 4 } }
end
local rows = model.Read(data, api, function(fn)
	return fn()
end)
assert(#rows == 3 and rows[1].id == "Missing" and rows[1].fraction == nil)
assert(rows[2].title == "First" and rows[2].fraction == 0.75 and rows[2].done == 1)
assert(rows[2].goals[2].title == "Collect tokens" and rows[3].fraction == 1)
assert(model.Percent(0.9999) == "99%" and model.Percent(nil) == "—")
assert(not model.Read(nil, api) and #model.Read({ Quests = { Active = {} } }, api) == 0)
local cfg = {}
local function noop() end
local function signal()
	return {
		Connect = function(self, f)
			self.call = f
		end,
	}
end
local nodes = {}
local function new(kind)
	local obj = {
		kind = kind,
		AbsoluteSize = r.Vector2.new(260, 30),
		Activated = signal(),
		GetPropertyChangedSignal = signal,
		Clone = function()
			return new("Frame")
		end,
	}
	table.insert(nodes, obj)
	return obj
end
local function folder()
	return {
		Box = {},
		Instance = { Visible = true },
		SetChildHeight = function(_, h)
			assert(h >= 23)
		end,
	}
end
local left, right = folder(), folder()
local worker
local state = { Active = true, SelectedTab = { Name = "Quests" } }
local mods = {
	["@s/features/quest_panel"] = model,
	["@s/remotes"] = api,
	["@s/state"] = state,
	["@s/core/config"] = { State = cfg },
	["@s/core/tasks"] = {
		Add = function(_, fn)
			worker = coroutine.create(fn)
		end,
	},
	["@s/core/diagnostics"] = {
		Record = function(_, err)
			error(err)
		end,
	},
	["@s/services"] = {
		ReplicatedStorage = { Gui = { QuestMenu = {} } },
		TextService = {
			GetTextSize = function()
				return r.Vector2.new(40, 14)
			end,
		},
	},
	["@s/library/features/scale"] = { Of = function() return 1 end },
	["@s/library/utils"] = { AddCorner = noop, BindMainColor = noop },
	["@s/library/preferences"] = { Text = tostring, Watch = noop },
	["@s/library/motion"] = {
		Play = function(t, _, goal)
			t.Size = goal.Size
		end,
	},
	["@s/utils/format"] = { FormatNum = tostring },
}
local now = 0
local chunk = assert(loadstring(fs.readFile("src/library/features/quest_panel.luau")))
setfenv(
	chunk,
	setmetatable({
		Instance = { new = new },
		Enum = r.Enum,
		UDim2 = r.UDim2,
		Vector2 = r.Vector2,
		Color3 = r.Color3,
		os = {
			clock = function()
				return now
			end,
		},
		task = { wait = coroutine.yield },
		require = function(id)
			return assert(mods[id], id)
		end,
	}, { __index = getfenv() })
)
chunk()({ left, right })
local function refresh()
	now += 2
	local ok, msg = coroutine.resume(worker)
	assert(ok, msg)
end
local function visible(label)
	for _, n in nodes do
		if n.Text == label and n.Parent.Visible then
			return true
		end
	end
end
refresh()
assert(visible("75%") and visible("100%"))
for _, n in nodes do
	if n.kind == "TextButton" and n.Name == "QuestRow2" then
		n.Activated.call()
		break
	end
end
assert(visible("Collect tokens") and visible("50 / 100"))
local size = #nodes
refresh()
assert(#nodes == size)
left.Instance.Visible = false
data.Quests.Active = { { Name = "B" } }
refresh()
assert(visible("Collect tokens"))
left.Instance.Visible = true
refresh()
assert(visible("Drink") and not visible("Collect tokens"))
data.Quests.Active = {}
refresh()
assert(not visible("Drink"))
print("QuestPanel progress, selection, hidden page, row reuse and turn-in passed")
local malformed={Quests={Active={false,{Name="Broken"},{Name="OK"}}}}
local report=model.Read(malformed,{QuestData={Broken={Tasks={false},NPC={}},OK={Tasks={{Description="Test"}}}},QuestProgress=function(_,_,_,name)
 if name=="Broken" then error("missing data") end
 return {{1}}
end},function(fn)return fn()end)
assert(#report==2 and report[1].fraction==nil and report[2].fraction==1)

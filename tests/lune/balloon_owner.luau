local fs = require("@lune/fs")
local function signal()
	local s = {}
	function s:Connect(cb)
		self.fire = cb
		return {
			Disconnect = function()
				self.fire = nil
			end,
		}
	end
	return s
end
local function obj(parent)
	local self = { Parent = parent }
	function self:FindFirstChild(name)
		return self[name]
	end
	return self
end
local world = obj()
world.ChildAdded, world.ChildRemoved = signal(), signal()
local folder = obj(world)
folder.Name = "FieldBalloons"
folder.DescendantAdded, folder.DescendantRemoving = signal(), signal()
folder.GetChildren = function()
	return {}
end
local cfg = { stay_under_balloons = true }
local owned = {}
local heartbeat = signal()
local V = require("@lune/roblox").Vector3
local ctx = {}
local mods = {
	["@s/state"] = { Context = ctx },
	["@s/features/ai/under"] = function()
		return false
	end,
	["@s/features/ai/balloon_status"] = require("../../src/features/ai/balloon_status"),
	["@s/core/listeners"] = require("../../src/core/listeners"),
	["@s/core/config"] = { State = cfg },
	["@s/services"] = { RunService = { Heartbeat = heartbeat }, LocalPlayer = { Name = "Me" } },
	["@s/listeners/state"] = { Items = { Balloon = owned } },
}
local chunk = assert(loadstring(fs.readFile("src/listeners/events/balloons.luau")))
setfenv(
	chunk,
	setmetatable({
		workspace = { Balloons = world },
		require = function(n)
			return assert(mods[n], n)
		end,
	}, { __index = getfenv() })
)
local toggle = chunk()
toggle()
world.FieldBalloons = folder
world.ChildAdded.fire(folder)
local model = obj(folder)
folder.DescendantAdded.fire(model)
local owner, body = obj(model), obj(model)
owner.Name = "PlayerName"
body.Name = "BalloonBody"
owner.Value = "Other"
owner.IsA = function(_, k)
	return k == "StringValue"
end
body.IsA = function(_, k)
	return k == "BasePart"
end
local change = signal()
owner.GetPropertyChangedSignal = function()
	return change
end
model.GetAttribute = function(self, key)
	return self[key]
end
body.Position = V.zero
model.PlayerName = owner
folder.DescendantAdded.fire(owner)
model.BalloonBody = body
folder.DescendantAdded.fire(body)
assert(not next(owned))
owner.Value = "Me"
change.fire()
assert(owned[model].Body == body)
owner.Value = "Other"
change.fire()
assert(not next(owned))
owner.Value = "Me"
change.fire()
cfg.predict_fill = true
local state = mods["@s/state"]
state.Root = {Position=V.xAxis*32}
state.Humanoid = {WalkSpeed=16}
model.TimeLeft = 1
heartbeat.fire(.2)
assert(not owned[model])
model.TimeLeft = 8
heartbeat.fire(.2)
assert(owned[model])
state.Root.Position = V.zero
model.TimeLeft = 0.5
heartbeat.fire(.2)
assert(owned[model])
model.TimeLeft = nil
ctx.BalloonFarm, ctx.Origin = true, V.zero
model.Pollen, model.Capacity = 99, 100
heartbeat.fire(0.2)
assert(owned[model])
model.Pollen = 100
heartbeat.fire(0.2)
assert(not owned[model] and ctx.Cancelled2)
local ok = mods["@s/features/ai/balloon_status"]
local data = { Body = body }
model.Pollen = 20
local growing = {Body=body}
assert(ok(model,growing,0))
model.Pollen = 40
assert(ok(model,growing,1) and growing.FillAt==4)
assert(ok(model,growing,2) and growing.FillAt==nil)
model.Pollen = 1
assert(ok(model, data, 0))
body.Position = V.new(2, 0, 0)
assert(ok(model, data, 0.2))
body.Position = V.new(4, 0, 0)
assert(not ok(model, data, 0.4))
model.Returning = true
assert(not ok(model, { Body = body }, 1))
model.Returning, model.Capacity = false, nil
body.Gui = obj(body)
body.Gui.Bar = obj(body.Gui)
local label = {
	Text = "9,999 / 10,000",
	IsA = function()
		return true
	end,
}
body.Gui.Bar.TextLabel = label
local idle = { Body = body }
assert(ok(model, idle, 0))
body.Position = V.new(4, 0.2, 0)
assert(ok(model, idle, 0.2))
body.Position = V.new(4, 0, 0)
assert(ok(model, idle, 0.4))
label.Text = "10,000 / 10,000"
assert(not ok(model, idle, 0.6))
folder.DescendantRemoving.fire(model)
assert(not next(owned) and not change.fire)
cfg.stay_under_balloons = false
cfg.ai_enabled, cfg.ai_balloon = true, 8
toggle()
assert(not folder.DescendantAdded.fire and not heartbeat.fire)
print("Late balloon folder and body, foreign owner, ownership changes and cleanup passed")

label.Text = "1.25M / 1.25M"
assert(not ok(model,{Body=body},1))
label.Text = "999K / 1M"
assert(ok(model,{Body=body},1))
label.Text = "1.1M / 1,000K"
assert(not ok(model,{Body=body},1))
print("Compact balloon capacity labels passed")

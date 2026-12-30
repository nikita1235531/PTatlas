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
local mods = {
	["@s/core/listeners"] = require("../../src/core/listeners"),
	["@s/core/config"] = { State = cfg },
	["@s/services"] = { LocalPlayer = { Name = "Me" } },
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
folder.DescendantRemoving.fire(model)
assert(not next(owned) and not change.fire)
cfg.stay_under_balloons = false
cfg.ai_enabled, cfg.ai_balloon = true, 8
toggle()
assert(not folder.DescendantAdded.fire)
print("Late balloon folder and body, foreign owner, ownership changes and cleanup passed")

-- Exercise the Home constructor, including the first frame before UI layout.
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local function noop() end
local function signal()
	return {
		Connect = function(self, callback) self.fire = callback end,
		Once = noop,
	}
end
local nodes = {}
local function create(class)
	local node = {
		ClassName = class, DragStart=signal(), DragContinue=signal(), DragEnd=signal(),
		Size = r.UDim2.new(),
		AbsoluteSize = r.Vector2.zero,
		MouseMoved = signal(), MouseEnter = signal(), MouseLeave = signal(), Activated = signal(), Destroying = signal(),
		GetPropertyChangedSignal = function(self, key)
			self[key .. "Changed"] = signal()
			return self[key .. "Changed"]
		end,
	}
	table.insert(nodes, node)
	return node
end
local updates = {}
local modules = {
	["@s/library/features/liquid"] = { Bind = noop },
	["@s/library/features/scale"] = { Of = function() return 1 end },
	["@s/library/features/home_layout"] = require("../../src/library/features/home_layout"),
	["@s/library/preferences"] = { English = function() return true end, Text = tostring, Bind = noop, Watch = noop, Pins = {},Extra={},Save=noop },
	["@s/library/features/metrics"] = { Bind = function(graph,fn) graph.Sample = fn end },
	["@s/utils/format"] = { FormatNum = tostring },
	["@s/library/elements/digital_grid"] = create,
	["@s/library/elements/smiley"] = function() return noop end,
	["@s/library/motion"] = { Enabled = function() return false end, Button = noop, Play = function(o, _, g) o.Size = g.Size end },
	["@s/library/elements/bee"] = create,
	["@s/types"] = {},
	["@s/core/config"] = { State = {}, OnChange=noop, Subscribe = noop, BindUpdate = function(_,id,cb) updates[id]=cb end },
	["@s/library/utils"] = { AddBorder = create, AddCorner = noop, AddPadding = noop },
	["@s/library/icons"] = require("../../src/library/icons"),
	["@s/library/features/search/highlight"] = noop,
	["@s/library/features/overview"] = { Bosses = {} },
}
local chunk = assert(loadstring(fs.readFile("src/library/features/home.luau")))
setfenv(chunk, setmetatable({
	require = function(name) return assert(modules[name], name) end,
	Instance = { new = create }, task = { defer = noop }, TweenInfo = { new = noop },
	Enum = r.Enum, UDim2 = r.UDim2, Vector2 = r.Vector2, Color3 = r.Color3,
	ColorSequence = r.ColorSequence, NumberSequence = r.NumberSequence, NumberSequenceKeypoint = r.NumberSequenceKeypoint,
}, { __index = getfenv() }))
modules["@s/library/features/studio_data"]=require("../../src/library/features/studio_data")
for _,name in {"boss_ring","card_order"} do
 local fn=assert(loadstring(fs.readFile("src/library/features/"..name..".luau")))
 setfenv(fn,getfenv(chunk))
 modules["@s/library/features/"..name]=fn()
end
local page = create("ScrollingFrame")
page.Frame = create("Frame")
page.Visible = true
chunk()({ Left = page }, {}, noop)
local cards = {}
for _, node in nodes do
	if node.Name then cards[node.Name] = node end
end
updates.home_field("Pine Tree Forest")
local icon = cards.CurrentFieldIcon
assert(icon.Image == "rbxassetid://2908769190" and cards.FieldFallback.Visible)
icon.IsLoaded = true
icon.IsLoadedChanged.fire()
assert(not cards.FieldFallback.Visible)
updates.home_field("Coconut Field")
assert(icon.Image == "rbxassetid://2908769010")
local hit = cards.InspectHistory
hit.AbsolutePosition = r.Vector2.new(5, 0)
hit.AbsoluteSize = r.Vector2.new(300, 81)
local values = table.create(30,0)
values[1],values[30] = 15,47
cards.HoneyHistory.Sample(values, "", "", 0, 3500)
local function hasText(value)
	for _, node in nodes do
		if node.Parent == cards.HoneyHistory and node.Text == value then return true end
	end
	return false
end
hit.MouseMoved.fire(5)
assert(hasText("15"))
hit.MouseMoved.fire(305)
assert(hasText("47"))
hit.MouseLeave.fire()
assert(hasText("↑ 47"))
assert(cards.Overview.Size.X.Scale == 1, "Home must claim its width even before the first measurement")
page.Frame.AbsoluteSize = r.Vector2.new(612, 0)
page.Frame.AbsoluteSizeChanged.fire()
assert(cards.Overview.Size.Y.Offset == 432 and cards.Session.Size.Y.Offset == 100)
assert(cards.HoneyHistory.Position.X.Offset > 0 and cards.Favorites.Position.Y.Offset == 262)
assert(cards.Planters.Position.Y.Offset + cards.Planters.Size.Y.Offset == cards.Overview.Size.Y.Offset)
assert(cards.Bosses.Position.Y.Offset + cards.Bosses.Size.Y.Offset + 10 == cards.Planters.Position.Y.Offset)
assert(cards.HoneyHistory.Position.Y.Offset + cards.HoneyHistory.Size.Y.Offset + 10 == cards.Favorites.Position.Y.Offset)
local update = cards.HoneyHistory.Sample
local data = table.create(30, 0)
data[29],data[30] = 420,17
update(data, "", "", 0, 175)
hit.Activated.fire()
assert(cards.HoneyHistory.Size.Y.Offset==282 and cards.HoneyHistory.Position.X.Offset==0)
assert(cards.Favorites.Position.Y.Offset==402 and cards.Overview.Size.Y.Offset==724)
assert(cards.HoneyAmount.Text=="+17  Honey")
cards.Bucket29.MouseEnter.fire()
assert(cards.HoneyAmount.Text=="+420  Honey")
data[28],data[29],data[30]=420,22,6
update(data, "", "", 0, 242)
assert(cards.HoneyAmount.Text=="+420  Honey" and cards.HoneyInterval.Text:find("00:00:00",1,true))
cards.Bucket30.Activated.fire()
assert(cards.HoneyAmount.Text=="+6  Honey" and cards.HoneyInterval.Text:find("00:04:02",1,true))
cards.CloseHoney.Activated.fire()
assert(cards.Overview.Size.Y.Offset==432 and cards.ExpandHoney.Visible)
page.Visible = false
page.VisibleChanged.fire()
page.Frame.AbsoluteSize = r.Vector2.new(220, 0)
page.Visible = true
page.VisibleChanged.fire()
assert(cards.Overview.Size.Y.Offset == 818 and cards.HoneyHistory.Position.X.Offset == 0)
assert(cards.Bosses.Size.X.Offset == 220)
assert(cards.Planters.Position.Y.Offset + cards.Planters.Size.Y.Offset + 10 == cards.HoneyHistory.Position.Y.Offset)
print("Home passed zero-size startup and compact re-entry with reduced motion")

cards.ExpandHoney.Activated.fire()
assert(cards.HoneyHistory.Position.Y.Offset+282+10==cards.Favorites.Position.Y.Offset)
assert(cards.Overview.Size.Y.Offset==958)
update(table.create(30,0),"","",0,0)
assert(cards.HoneyAmount.Text=="+0  Honey")
cards.CloseHoney.Activated.fire()
assert(cards.Overview.Size.Y.Offset==818)

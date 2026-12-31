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
		ClassName = class,
		Size = r.UDim2.new(),
		AbsoluteSize = r.Vector2.zero,
		MouseEnter = signal(), MouseLeave = signal(), Activated = signal(), Destroying = signal(),
		GetPropertyChangedSignal = function(self, key)
			self[key .. "Changed"] = signal()
			return self[key .. "Changed"]
		end,
	}
	table.insert(nodes, node)
	return node
end
local update
local modules = {
	["@s/library/features/scale"] = { Of = function() return 1 end },
	["@s/library/features/home_layout"] = require("../../src/library/features/home_layout"),
	["@s/library/preferences"] = { Text = tostring, Bind = noop, Watch = noop, Pins = {} },
	["@s/library/features/metrics"] = { Bind = function(owner, fn) if owner.Name=="HoneyHistory" then update=fn end end },
	["@s/utils/format"] = { FormatNum = tostring },
	["@s/library/elements/digital_grid"] = create,
	["@s/library/elements/smiley"] = function() return noop end,
	["@s/library/motion"] = { Enabled = function() return false end, Button = noop, Play = function(node, _, goals) node.Size=goals.Size end },
	["@s/library/elements/bee"] = create,
	["@s/types"] = {},
	["@s/core/config"] = { State = {}, Subscribe = noop, BindUpdate = noop },
	["@s/library/utils"] = { AddBorder = create, AddCorner = noop, AddPadding = noop },
	["@s/library/icons"] = {},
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
local page = create("ScrollingFrame")
page.Frame = create("Frame")
page.Visible = true
chunk()({ Left = page }, {}, noop)
local cards = {}
for _, node in nodes do
	if node.Name then cards[node.Name] = node end
end
assert(cards.Overview.Size.X.Scale == 1, "Home must claim its width even before the first measurement")
page.Frame.AbsoluteSize = r.Vector2.new(612, 0)
page.Frame.AbsoluteSizeChanged.fire()
assert(cards.Overview.Size.Y.Offset == 390 and cards.Session.Size.Y.Offset == 100)
assert(cards.HoneyHistory.Position.X.Offset > 0 and cards.Favorites.Position.Y.Offset == 246)
assert(cards.Planters.Position.Y.Offset + cards.Planters.Size.Y.Offset == 390)
local data = table.create(30, 0)
data[29],data[30] = 420,17
update(data, "", "", 0, 175)
cards.ExpandHoney.Activated.fire()
assert(cards.HoneyHistory.Size.Y.Offset==282 and cards.HoneyHistory.Position.X.Offset==0)
assert(cards.Favorites.Position.Y.Offset==402 and cards.Overview.Size.Y.Offset==682)
assert(cards.HoneyAmount.Text=="+17  Honey")
cards.Bucket29.MouseEnter.fire()
assert(cards.HoneyAmount.Text=="+420  Honey")
data[28],data[29],data[30]=420,22,6
update(data, "", "", 0, 242)
assert(cards.HoneyAmount.Text=="+420  Honey" and cards.HoneyInterval.Text:find("00:00:00",1,true))
cards.Bucket30.Activated.fire()
assert(cards.HoneyAmount.Text=="+6  Honey" and cards.HoneyInterval.Text:find("00:04:02",1,true))
cards.CloseHoney.Activated.fire()
assert(cards.Overview.Size.Y.Offset==390 and cards.ExpandHoney.Visible)
page.Visible = false
page.VisibleChanged.fire()
page.Frame.AbsoluteSize = r.Vector2.new(220, 0)
page.Visible = true
page.VisibleChanged.fire()
assert(cards.Overview.Size.Y.Offset == 734 and cards.HoneyHistory.Position.X.Offset == 0)
assert(cards.Bosses.Size.X.Offset == 220)
print("Home passed zero-size startup and compact re-entry with reduced motion")

cards.ExpandHoney.Activated.fire()
assert(cards.HoneyHistory.Position.Y.Offset+282+10==cards.Favorites.Position.Y.Offset)
assert(cards.Overview.Size.Y.Offset==890)
update(table.create(30,0),"","",0,0)
assert(cards.HoneyAmount.Text=="+0  Honey")
cards.CloseHoney.Activated.fire()
assert(cards.Overview.Size.Y.Offset==734)

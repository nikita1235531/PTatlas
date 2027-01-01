local r = require("@lune/roblox")
local fs = require("@lune/fs")
local nodes, events, extra = {}, {}, {}
local applied, saved, en = 0, 0, false
local cfg = {theme = "Blue", theme_field = true, color = "#E45381"}
local function noop() end
local function create(class)
	local node = {ClassName = class, Destroying = {Once = noop}, Activated = {
		Connect = function(self, cb) self.fire = cb end,
	}}
	table.insert(nodes,node)
	return node
end
local function find(name)
	for _,item in nodes do
		if item.Name == name then return item end
	end
	error("Missing "..name)
end
local modules = {
	["@s/library/preferences"] = {
		Extra = extra, English = function() return en end, Text = tostring,
		Watch = function(_,cb) cb() end, Save = function() saved += 1 end,
	},
	["@s/library/utils"] = {AddCorner=noop,AddPadding=noop,AddBorder=noop},
	["@s/library/motion"] = {Button=noop, Play=function(node,_,props) node.Position=props.Position end},
	["@s/core/config"] = {
		State = cfg,
        OnChange = function(id,cb) events[id]=cb end,
		Subscribe = function(id,cb) events[id]=cb return noop end,
		Set = function(id,v) cfg[id]=v events[id]() end,
	},
}
local fn = assert(loadstring(fs.readFile("src/library/features/appearance.luau")))
setfenv(fn,setmetatable({
	require = function(key) return assert(modules[key],key) end,
	Instance = {new=create}, UDim2=r.UDim2, Vector2=r.Vector2, Color3=r.Color3, ColorSequence=r.ColorSequence, Enum=r.Enum,
},{__index=getfenv()}))
local view = fn()(create("Frame"),function() applied += 1 end)
assert(not view.Close())
view.Resize(r.Vector2.new(320,240))
view.Toggle()
local card = find("StylePanel")
assert(find("Appearance").Visible and card.Size.Y.Offset + card.Position.Y.Offset <= 240)
assert(card.Size.X.Offset == 292 and find("StyleOptions").CanvasSize.Y.Offset > card.Size.Y.Offset)
local quick,editor = false,false
view.Connect(function() quick=true end,function() editor=true end)
find("Quick").Activated.fire()
assert(quick and not find("Appearance").Visible)
view.Toggle()
find("Editor").Activated.fire()
assert(editor and not find("Appearance").Visible)
view.Toggle()
find("sky").Activated.fire()
assert(extra.sky==false)
find("Iris").Activated.fire()
assert(cfg.theme == "Iris" and not cfg.theme_field)
find("Glass").Activated.fire()
find("rail").Activated.fire()
assert(extra.finish == 3 and extra.rail and applied == 3 and saved == 3)
find("farm_hud").Activated.fire()
find("reduce_motion").Activated.fire()
find("Reset").Activated.fire()
assert(cfg.theme == "Standard" and extra.finish == 2 and not extra.rail)
assert(cfg.farm_hud and cfg.reduce_motion and view.Close() and not view.Close())
view.Resize(r.Vector2.new(880,510))
en = true
view.Toggle()
assert(card.Size.Y.Offset == 442 and find("Glass").Text == "Glass")
view.Toggle()
assert(not find("Appearance").Visible)
print("Quick appearance, narrow screens, preset reset and toggles passed")
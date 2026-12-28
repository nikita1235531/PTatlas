-- Run from project root with lune run tests/lune/digital_bee.luau
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local atlas = require("../../src/library/elements/bee_atlas")
local function event()
	local function connect(self, callback) self.fire = callback end
	return { Connect = connect, Once = connect }
end
local nodes, queue = {}, {}
local function make(class)
	local x = {ZIndex = 1, ImageRectOffset = r.Vector2.zero, ClassName = class}
	for _, k in {"MouseEnter","MouseLeave","InputBegan","InputEnded","AncestryChanged","Destroying"} do x[k] = event() end
	table.insert(nodes, x)
	return x
end
local enabled = true
local motion = {
	Enabled = function() return enabled end,
	Play = function(obj, _, values) obj.Rotation = values.Rotation end,
}
local modules = {
	["@s/library/elements/bee_atlas"] = atlas,
	["@s/library/motion"] = motion,
	["@s/library/elements/bee_texture"] = function(art) art.bound = true return true end,
}
local chunk = assert(loadstring(fs.readFile("src/library/elements/bee.luau")))
setfenv(chunk, setmetatable({
	require = function(name) return assert(modules[name]) end,
	Instance = {new = function(class) return make(class) end}, Enum = r.Enum, TweenInfo = {new = function() return {} end},
	Vector2 = r.Vector2, UDim2 = r.UDim2, Color3 = r.Color3,
	task = {delay = function(dt, fn) table.insert(queue, {dt,fn}) end},
}, {__index = getfenv()}))
local create = chunk()
local root, sprite = create({}, 96)
assert(sprite.bound and #nodes == 5 and sprite.ImageRectSize == r.Vector2.new(352,220))
local function step(dt)
	local p = table.remove(queue,1)
	assert(p[1] == dt)
	p[2]()
end
local function check(y, deg, visible)
	assert(sprite.ImageRectOffset.Y == y and sprite.Rotation == deg)
	for i = 3, 5 do
		local strip = nodes[i]
		assert(strip.Visible == visible and strip.bound)
		assert(strip.ImageRectOffset.Y + strip.ImageRectSize.Y <= 440)
	end
end
root.MouseEnter.fire()
check(0,-5,true)
step(.045)
check(220,-5,true)
step(.055)
check(220,-5,false)
root.MouseLeave.fire()
check(0,0,false)
root.MouseEnter.fire()
root.MouseLeave.fire()
step(.045)
check(0,0,false)
root.MouseEnter.fire()
step(.045)
root.MouseLeave.fire()
root.MouseEnter.fire()
step(.055)
check(0,-5,true)
root.MouseLeave.fire()
step(.045)
check(0,0,false)
enabled = false
local touch = {UserInputType = r.Enum.UserInputType.Touch}
root.InputBegan.fire(touch)
check(220,0,false)
root.InputEnded.fire(touch)
check(0,0,false)
assert(#queue == 0)
enabled = true
root.MouseEnter.fire()
root.Destroying.fire()
step(.045)
assert(#queue == 0)
local _, intro = create({}, 68, true)
assert(intro.bound and #nodes == 7)
print("Digital Bee hover, cancellation, touch, reduced motion and intro passed")
local theme
local signal = event()
local saved = make
make = function(class)
	local x = saved(class)
	x.GetAttributeChangedSignal = function() return signal end
	x.GetAttribute = function() return theme end
	return x
end
local hero, art = create({},96)
for name, offset in {Standard={0,622},Gummy={0,470},Dark={176,468},["Ultra Black"]={176,626}} do
	theme = name
	signal.fire()
	local origin = r.Vector2.new(offset[1],offset[2])
	assert(art.ImageRectOffset == origin and origin.Y+art.ImageRectSize.Y <= atlas.SheetHeight)
	hero.MouseEnter.fire()
	step(.045)
	step(.055)
	assert(art.ImageRectOffset == origin)
	hero.MouseLeave.fire()
end
print("Four theme tiles and glitch offsets passed")

-- Run from project root with lune run tests/lune/digital_bee.luau
local fs = require("@lune/fs")
local r = require("@lune/roblox")
local atlas = require("../../src/library/elements/bee_atlas")
local function event()
	local function connect(self, callback)
		self.fire = callback
	end
	return { Connect = connect, Once = connect }
end
local nodes, queue = {}, {}
local function make(class)
	local x = { ZIndex = 1, ImageRectOffset = r.Vector2.zero, ClassName = class }
	for _, k in { "MouseEnter", "MouseLeave", "InputBegan", "InputEnded", "AncestryChanged", "Destroying" } do
		x[k] = event()
	end
	x.theme = event()
	function x:GetAttributeChangedSignal()
		return self.theme
	end
	function x:GetAttribute()
		return self.value
	end
	function x:Destroy()
		self.Parent = nil
	end
	table.insert(nodes, x)
	return x
end
local enabled, delayed = true, nil
local cfg = { theme = "Standard" }
local function apply(o, _, goals)
	for k, v in goals do
		o[k] = v
	end
end
local motion = {
	Enabled = function()
		return enabled
	end,
	Play = apply,
}
function motion.Create(o, info, goals)
	local t = { Completed = event() }
	if goals.ImageTransparency ~= nil then
		function t:Play()
			apply(o, info, goals)
			if self.Completed.fire then
				self.Completed.fire()
			end
		end
		function t:Cancel()
			self.cancel = true
		end
		return t
	end
	function t:Play()
		apply(o, info, goals)
		table.insert(queue, self)
	end
	function t:Cancel()
		self.cancel = true
		self.Completed.fire()
	end
	return t
end
local function drain()
	local n = 0
	while #queue > 0 do
		local t = table.remove(queue, 1)
		if not t.cancel then
			t.Completed.fire()
			n += 1
		end
		assert(n < 10)
	end
	return n
end
local modules = {
	["@s/core/config"] = { State = cfg },
	["@s/library/elements/bee_atlas"] = atlas,
	["@s/library/motion"] = motion,
	["@s/library/elements/bee_texture"] = function(x)
		x.bound = true
		return true
	end,
}
local function loadElement(name)
	local chunk = assert(loadstring(fs.readFile("src/library/elements/" .. name .. ".luau")))
	setfenv(
		chunk,
		setmetatable({
			require = function(k)
				return assert(modules[k], k)
			end,
			Instance = { new = make },
			Enum = r.Enum,
			TweenInfo = {
				new = function()
					return {}
				end,
			},
			Vector2 = r.Vector2,
			UDim = r.UDim,
			UDim2 = r.UDim2,
			Color3 = r.Color3,
			task = {
				delay = function(_, cb)
					delayed = cb
				end,
			},
		}, { __index = getfenv() })
	)
	return chunk()
end
modules["@s/library/elements/bee_motion"] = loadElement("bee_motion")
local create = loadElement("bee")
local root, art = create({}, 96)
local turn = nodes[3]
assert(turn.Parent == art and turn.bound and turn.ImageTransparency == 1)
assert(art.bound and art.Rotation == 0 and #queue == 0)
for name, v in
	{
		Standard = { 0, 0, 220, -3, 4, 3, 220, 352 },
		Blue = { 352, 182, 144, 3, 4, 3, 534 },
		Gummy = { 352, 32, 112, 0, 5, 4, 390 },
		Red = { 528, 30, 116, -4, 4, 5, 385 },
		["Ultra Black"] = { 528, 186, 144, -12, 4, 3, 534 },
	}
do
	root.value = name
	local before = #nodes
	root.theme.fire()
	assert(art.ImageRectOffset == r.Vector2.new(v[1], v[2]) and art.ImageRectSize == r.Vector2.new(v[8] or 176, v[3]))
	assert(art.Rotation == 0 and v[7] + v[3] <= atlas.SheetHeight and v[1] + (v[8] or 176) <= atlas.SheetWidth)
	local idle = art.ImageRectOffset
	root.MouseEnter.fire()
	assert(turn.ImageRectOffset == r.Vector2.new(v[1], v[7]) and art.Rotation == v[4])
	assert(art.ImageRectOffset == idle and turn.ImageTransparency == 0 and art.ImageTransparency == 1)
	local pending = #queue
	root.MouseEnter.fire()
	assert(#queue == pending)
	assert(drain() == v[5] and art.ImageRectOffset == idle)
	assert(art.ImageTransparency == 0 and turn.ImageTransparency == 1)
	assert(art.Position == r.UDim2.fromScale(0.5, 0.5) and art.Rotation == 0)
	local count = 0
	for i = before + 1, #nodes do
		assert(nodes[i].Name ~= "Scanline")
		if nodes[i].Name == "PreviousBee" then
			assert(not nodes[i].Parent)
		end
		if nodes[i].Name == "BeeAccent" then
			count += 1
			assert(not nodes[i].Parent)
		end
	end
	assert(count == v[6])
	root.MouseEnter.fire()
	assert(art.Rotation == v[4])
end
root.value = "Blue"
root.theme.fire()
assert(drain() == 0 and turn.ImageTransparency == 1)
cfg.perf_light = true
local before = #nodes
root.InputBegan.fire({ UserInputType = r.Enum.UserInputType.Touch })
assert(turn.ImageTransparency == 0 and turn.ImageRectOffset.Y >= 352)
assert(drain() > 0 and before == #nodes and art.ImageRectOffset.Y < 352)
enabled = false
root.MouseEnter.fire()
assert(drain() == 0 and art.Rotation == 0 and art.ImageRectOffset.Y < 352)
enabled = true
cfg.perf_light = false
root.MouseEnter.fire()
root.Destroying.fire()
assert(drain() == 0)
for _,theme in {"Custom","Dark","Unknown"} do
	cfg.theme=theme
	local button,sprite=create({},96)
	assert(button.Active)
	button.MouseEnter.fire()
	assert(sprite.Rotation==(if theme=="Dark" then -4 else -3))
	assert(drain()==4)
	for _,kind in {r.Enum.UserInputType.MouseMovement,r.Enum.UserInputType.MouseButton1} do
		button.InputBegan.fire({UserInputType=kind})
		assert(drain()==4)
	end
	button.Destroying.fire()
end
local _, intro = create({}, 68, true)
assert(intro.bound and intro.ImageRectSize == r.Vector2.new(352, 220))
delayed()
assert(intro.ImageRectOffset.Y == 220)
for i = #nodes - 2, #nodes do
	assert(nodes[i].Name == "Scanline" and not nodes[i].Parent)
end
print("Five unique bee animations, cancellation, touch, reduced motion and Digital intro passed")

local fs = require("@lune/fs")
local r = require("@lune/roblox")
local nodes = {}
local available = true
local source
local function create(class)
	local n = {ClassName = class, Destroy = function(self) self.destroyed = true end}
	function n:GetPropertyChangedSignal()
		return {Connect=function(_,fn) self.changed=fn end}
	end
	table.insert(nodes,n)
	return n
end
local world = {FindFirstChild=function() end}
local folder = {FindFirstChild=function(_,name) return if name=="Tunnel Bear" then source else nil end}
local storage = {FindFirstChild=function(_,name) return if name=="MonsterIcons" then folder else nil end}
local atlas = require("../../src/library/elements/boss_badges")
local f = assert(loadstring(fs.readFile("src/library/elements/boss_icon.luau")))
setfenv(f, setmetatable({
	Instance = {new = create}, UDim2 = r.UDim2, Color3 = r.Color3, Vector2=r.Vector2, Enum=r.Enum,
	workspace=world, game={GetService=function() return storage end},
	require=function(name)
		if name=="@s/library/elements/bss_icons" then return function() return false end end
		if name=="@s/library/elements/boss_badges" then return atlas end
		assert(name=="@s/library/elements/embedded_texture")
		return function(data)
			assert(data.SheetWidth==320 and data.SheetHeight==64)
			return function() return available end
		end
	end,
}, {__index = getfenv()}))
local draw = f()
local seen = {}
for i=1,5 do
	table.clear(nodes)
	local slot=draw({},i,9,2)
	assert(slot.Size.X.Offset==20 and slot.Size.Y.Offset==20)
	assert(nodes[2].ImageRectOffset.X==(i-1)*64 and nodes[2].ImageRectSize.X==64)
	assert(#nodes==2)
end
source={Image="portrait",ImageRectSize=r.Vector2.new(32,32),ImageRectOffset=r.Vector2.new(64,0),
	IsA=function(_,kind) return kind=="ImageLabel" end}
table.clear(nodes)
draw({},1,9,2)
assert(nodes[2].Visible and nodes[3].Image=="portrait" and nodes[3].ImageRectOffset.X==64)
nodes[3].IsLoaded=true
nodes[3].changed()
assert(not nodes[2].Visible)
available, source = false,nil
for i = 1, 5 do
	table.clear(nodes)
	local icon = draw({}, i, 11, 2)
	local signature = ""
	for _, node in nodes do
		if node == icon or node.destroyed or node.Parent==icon then continue end
		assert(node.Position.X.Offset + node.Size.X.Offset <= 14 and node.Position.Y.Offset < 12)
		signature ..= node.BackgroundColor3:ToHex()
	end
	assert(#signature > 0 and not seen[signature])
	seen[signature] = true
end
print("Five portrait crops, game icon loading and distinct fallback sprites passed")

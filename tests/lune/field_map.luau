local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V, V2 = r.Vector3, r.Vector2
local plot = require("../../src/features/ai/field_plot")
local center, size = V.new(50,0,50), V.new(100, 1, 100)
local project, scale = plot.Layout(center,size,324,224)
local x, y = project(center)
assert(x==162 and y==112 and scale==2)
local function part(pos)
	return {Position=pos, Size=V.new(4,1,4), Color=r.Color3.new(0,1,0),
		IsA=function(_,key) return key=="BasePart" end,
		FindFirstChildWhichIsA=function(_,key) if key=="Decal" then return { Texture="flower" } end end}
end
local world = {part(V.new(-1,0,0)), part(V.new(5,50,5))}
for i = 1, 25 do
	for j = 1, 25 do table.insert(world,part(V.new(i*4-2,0,j*4-2))) end
end
local root = {GetDescendants=function() return world end}
assert(#plot.Flowers(root,center,size)==625)
plot.Capture(root)
assert(#plot.Flowers(nil,center,size)==625)
local token = {End=1000,Position=center,Field="A",PriorityName="Focus",Icon="rbxassetid://1629649299"}
local items = {TokensIdMap={token,{Field="B",End=1000},{Field="A",End=0}},
	DupedIdMap={{Position=V.new(10,0,20),End=1000,Icon="rbxassetid://42"}}}
local function event()
	return { Connect=function(self, fn) self.fire=fn end }
end
local instances = {}
local function new(kind)
	local obj = {kind=kind, MouseEnter=event(),MouseLeave=event(),Activated=event(),AbsolutePosition=V2.zero}
	table.insert(instances,obj)
	return obj
end
local modules = {
	["@s/library/features/scale"] = { Of = function() return 1 end },
	["@s/features/ai/field_plot"]=plot,
	["@s/listeners/state"]={Items=items},
	["@s/utils/constants/priority_tokens"]={Identify=function() return nil end,
		Variant=function(icon) if icon=="rbxassetid://1472580249" then return "Panda Bear Morph" end end},
	["@s/library/preferences"]={Text=function(v) return v end},
	["@s/library/utils"]={AddCorner=function() end, AddBorder=function(obj) obj.stroke={} return obj.stroke end},
}
local load = assert(loadstring(fs.readFile("src/library/features/field_view.luau")))
setfenv(load,setmetatable({
	require=function(id) return assert(modules[id]) end,
	Instance={new=new}, Color3=r.Color3, Vector2=V2, UDim2=r.UDim2,
	os={clock=function() return 5 end}, workspace={FindFirstChild=function() return nil end},
},{__index=getfenv()}))
local info
local canvas={AbsoluteSize=V2.new(324,224)}
local draw = load()(canvas,function(_,v) info=v end)
local cfg = {smart_icons=true, priority_tokens={Focus=true}}
for i = 1, 6 do draw("A",center,size,i,cfg) end
assert(#instances==628 and info=="A   ·   625 flowers")
local focus
for _, obj in instances do
	if obj.Name=="Focus" then focus=obj end
	if obj.kind=="ImageLabel" then assert(obj.Visible and obj.Image=="flower") end
end
assert(focus.Position.X.Offset==162 and focus.Position.Y.Offset==112 and focus.stroke.Thickness==2)
local coords, magnified = draw("A",center,size,6,cfg,{zoom=3,x=20,y=-5})
local px, py = coords(center)
assert(px==182 and py==107 and magnified==6 and #instances==628)
assert(focus.Position.X.Offset==px and focus.Position.Y.Offset==py and instances[1].Size.X.Scale==3)
focus.MouseEnter.fire()
assert(info:find("Focus") and info:find("995"))
focus.Activated.fire()
focus.Activated.fire()
assert(info:find("#42"))
items.TokensIdMap[1] = nil
draw("A",center,size,7,cfg)
assert(not focus.Visible)
cfg.priority_tokens["Bear Morph"] = true
items.TokensIdMap[1] = {End=1000,Position=center,Field="A",PriorityName="Bear Morph",Icon="rbxassetid://1472580249"}
draw("A",center,size,8,cfg)
assert(focus.Name=="Panda Bear Morph" and focus.stroke.Thickness==2 and focus.Image=="rbxassetid://1472580249")
cfg.priority_tokens["Bear Morph"] = nil
draw("A",center,size,9,cfg)
assert(focus.stroke.Thickness==1)
cfg.smart_heat,cfg.flower_heat,cfg.ai_samples=true,true,2
plot.Sample("A",nil,center,size,V.new(2,0,2),2,100,10)
draw("A",center,size,10,cfg)
assert(instances[2].BackgroundTransparency==0.08 and instances[3].BackgroundTransparency==0.42)
draw("A",center,size,11,cfg,nil,true)
assert(not focus.Visible and instances[2].BackgroundTransparency==0.42)
draw("B",V.new(400,0,500),size,1001,cfg)
for _, obj in instances do if obj.kind~="Frame" then assert(not obj.Visible) end end
print("625 flowers, hidden geometry, live icons, priority rings, crowded taps and field switches passed")
for _,factor in {0.6,1.25,1.6} do
	modules["@s/library/features/scale"].Of=function() return factor end
	canvas.AbsoluteSize=V2.new(324,224)*factor
	local projection=draw("A",center,size,20,cfg)
	local x,y=projection(center)
	assert(math.abs(x-162)<0.01 and math.abs(y-112)<0.01)
end

local r=require("@lune/roblox")
local fs=require("@lune/fs")
local function event()
	local e={}
	function e:Connect(f)
		self.fire=f
		return {Disconnect=function() self.fire=nil end}
	end
	function e:Once(f) return self:Connect(f) end
	return e
end
local keys,scroll={},{ScrollingEnabled=true}
local function button()
	local obj={Activated=event()}
	table.insert(keys,obj)
	return obj
end
local viewport={MouseEnter=event(),MouseLeave=event(),InputBegan=event(),InputChanged=event(),AbsoluteSize=r.Vector2.new(300,200),AbsolutePosition=r.Vector2.zero}
local panel={Destroying=event(), FindFirstAncestorWhichIsA=function() return scroll end}
local input={InputChanged=event(),InputEnded=event(),WindowFocusReleased=event(),GetMouseLocation=function() return r.Vector2.new(200,100) end}
local chunk=assert(loadstring(fs.readFile("src/library/features/map_zoom.luau")))
setfenv(chunk,setmetatable({require=function() return {UserInputService=input,AddCorner=function() end} end,
	Instance={new=button},UDim2=r.UDim2,Enum=r.Enum,Vector2=r.Vector2},{__index=getfenv()}))
local update=chunk()(panel,viewport,function() end)
local view=update("A")
viewport.MouseEnter.fire()
assert(not scroll.ScrollingEnabled)
viewport.InputChanged.fire({UserInputType=r.Enum.UserInputType.MouseWheel,Position=r.Vector3.zAxis})
assert(view.zoom==1.25 and view.x==-12.5)
for _=1,16 do keys[3].Activated.fire() end
assert(view.zoom==6 and keys[2].Text=="600%")
local touch={UserInputType=r.Enum.UserInputType.Touch,Position=r.Vector3.zero}
viewport.InputBegan.fire(touch)
touch.Position=r.Vector3.new(12,40,0)
input.InputChanged.fire(touch)
assert(view.y==40)
input.InputEnded.fire(touch)
assert(scroll.ScrollingEnabled)
keys[2].Activated.fire()
assert(view.x==0 and view.y==0 and view.zoom==1)
keys[3].Activated.fire()
update("B")
assert(view.zoom==1)
panel.Destroying.fire()
assert(not input.InputChanged.fire)
print("Map wheel anchor, zoom limits, touch drag, reset, change of field and cleanup passed")

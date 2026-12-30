local fs = require("@lune/fs")
local r = require("@lune/roblox")
local E, V = r.Enum, r.Vector2
local function signal()
	local s = {}
	function s:Connect(fn)
		self.fn = fn
		return {Disconnect=function() self.fn=nil end}
	end
	s.Once=s.Connect
	function s:fire(...) if self.fn then self.fn(...) end end
	return s
end
local input = {InputChanged=signal(),InputEnded=signal(),WindowFocusReleased=signal()}
local step = signal()
local page = {Visible=true,AbsolutePosition=V.zero,AbsoluteWindowSize=V.new(300,160),
	AbsoluteCanvasSize=V.new(300,650),CanvasPosition=V.zero}
local objects = {}
local function new()
	local obj = {InputBegan=signal(),Activated=signal(),Destroying=signal(),ZIndex=1,
		AbsoluteSize=V.new(200,24),AbsolutePosition=V.new(0,20),
		FindFirstAncestorWhichIsA=function() return page end,
		ClearAllChildren=function() end}
	table.insert(objects,obj)
	return obj
end
local order = require("../../src/features/order")
local cfg = {combo=true,showers=true,priority_tokens={A=true,B=true,C=true}}
local writes = 0
local mods = {
	["@s/core/config"]={State=cfg,Defaults={},Set=function(k,v) cfg[k]=v writes+=1 end},
	["@s/features/order"]=order,
	["@s/utils/constants/priority_tokens"]={Choices={}},
	["@s/library/utils"]={AddCorner=function() end,AddBorder=function() return {} end},
	["@s/library/preferences"]={Text=function(t) return t end,Watch=function(_,refresh) refresh() end},
	["@s/services"]={UserInputService=input,RunService={RenderStepped=step}},
}
local fn=assert(loadstring(fs.readFile("src/library/features/order.luau")))
setfenv(fn,setmetatable({Enum=E,UDim2=r.UDim2,Vector2=V,Instance={new=new},
	require=function(k) return assert(mods[k],k) end},{__index=getfenv()}))
local build=fn()
local function event(y,kind)
	return {Position=V.new(120,y),UserInputType=kind or E.UserInputType.MouseButton1}
end
for _,tokens in {false,true} do
	table.clear(objects)
	build(nil,{Box={},SetCount=function() end,SetChildHeight=function() end},tokens)
	local hits={}
	for _,o in objects do if o.Name=="DragRow" then table.insert(hits,o) end end
	local first=hits[1]
	assert(first.Size.X.Offset==(if tokens then -72 else -48))
	local before=writes
	first.InputBegan:fire(event(40))
	input.InputEnded:fire(event(42))
	assert(writes==before and not step.fn)
	first.InputBegan:fire(event(40))
	input.InputChanged:fire(event(96,E.UserInputType.MouseMovement))
	step:fire(0.016)
	local base=if tokens then 35 else 0
	assert(first.Parent.Position.Y.Offset==base+70 and hits[2].Parent.Position.Y.Offset==base)
	assert(writes==before)
	input.WindowFocusReleased:fire()
	assert(first.Parent.Position.Y.Offset==base and writes==before and not step.fn)
	first.InputBegan:fire(event(40))
	input.InputEnded:fire(event(96))
	assert(writes==before+1 and not input.InputChanged.fn)
	if tokens then assert(cfg.token_order=="B|C|A")
	else assert(order.Farm(cfg.farm_order)[1]=="showers" and cfg.farm_order:find("prioritytoken|combo")) end
	first.InputBegan:fire(event(40))
	input.InputChanged:fire(event(230,E.UserInputType.MouseMovement))
	step:fire(0.016)
	assert(page.CanvasPosition.Y>0)
	objects[1].Destroying:fire()
	assert(not step.fn and writes==before+1)
end
print("Farm and token drag, scaled preview, cancel, edge scroll and cleanup passed")

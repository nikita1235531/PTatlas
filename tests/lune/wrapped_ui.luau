local fs=require("@lune/fs")
local r=require("@lune/roblox")
local function signal()
	local s={}
	function s:Connect(cb) self.fire=cb return {Disconnect=function() self.fire=nil end} end
	s.Once=s.Connect
	return s
end
local actions,buttons={},{}
local cfg={wrapped_auto=true}
local function node()
	local obj={Destroying=signal(),resize=signal(),AbsoluteSize=r.Vector2.new(720,440)}
	function obj:GetPropertyChangedSignal() return self.resize end
	function obj:Destroy() if self.Destroying.fire then self.Destroying.fire() end end
	return obj
end
local K={T=function(ru,en) return en end,Box=node,Label=node}
function K.Button(_,_,_,_,name,fn) buttons[name]=fn return node() end
local honey=node()
honey.Value=100
local State={}
local C={State=cfg,OnChange=function(id,fn) actions[id]=fn end,GetUpdateEvent=function() end}
function C.Subscribe(id,fn) actions[id]=fn return function() actions[id]=nil end end
local P={Extra={},Save=function() end}
local mods={
 ["@s/core/config"]=C,["@s/library/preferences"]=P,["@s/state"]=State,
 ["@s/utils/format"]=require("../../src/utils/format"),
 ["@s/library/features/panel_kit"]=K,["@s/library/features/wrapped_data"]=require("../../src/library/features/wrapped_data"),
 ["@s/core/storage"]={Folder="atlas"},["@s/services"]={LocalPlayer={UserId=7,CoreStats={Honey=honey}}},
}
local file
local fn=assert(loadstring(fs.readFile("src/library/features/wrapped.luau")))
setfenv(fn,setmetatable({
 require=function(k) return assert(mods[k]) end,Instance={new=node},
 isfolder=function() return true end,writefile=function(_,v) file=v end,readfile=function() return file end,
 Enum=r.Enum,UDim2=r.UDim2,Vector2=r.Vector2,Color3=r.Color3,ColorSequence=r.ColorSequence,
},{__index=getfenv()}))
local ui={Screen=node()}
local book=fn()(ui)
actions.autofarm(true)
honey.Value=1100 honey.resize.fire()
State.WrappedPickup({PriorityName="Ticket"})
honey.Value=500
actions.autofarm(false)
assert(book.last.honey==1000 and book.last.tickets==1)
buttons["Export SVG card"]()
assert(file:find("Wrapped") and file:find("Ticket"))
buttons.Close()
actions.wrapped_open()
assert(ui.Screen.resize.fire)
ui.Screen.Destroying.fire()
assert(not actions.autofarm and not State.WrappedPickup)
print("Wrapped stop, report, SVG, reopen and cleanup passed")

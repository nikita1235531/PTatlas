local fs = require("@lune/fs")
local Enum = require("@lune/roblox").Enum
local function event()
	return { Connect = function(self, fn)
		self.fire = fn
		return {Disconnect = function() self.fire = nil end}
	end }
end
local now, clicks, camera, focused = 0, 0, false, false
local input = {
	MouseBehavior=Enum.MouseBehavior.Default, InputBegan=event(), InputEnded=event(), WindowFocusReleased=event(),
	GetFocusedTextBox=function() return focused end, IsKeyDown=function() return false end,
}
local function native()
	input.MouseBehavior = if input.MouseBehavior == Enum.MouseBehavior.Default then Enum.MouseBehavior.LockCenter else Enum.MouseBehavior.Default
end
local function node(name)
	return {Name=name, IsA=function(_, klass) return klass=="GuiButton" end, FindFirstChild=function(self,k) return self[k] end}
end
local gui, group, button = node("PlayerGui"), node("ShiftLockButton"), node("MouseLockLabel")
gui.DescendantAdded = event()
gui.ShiftLockButton, group.MouseLockLabel, button.Parent = group, button, group
button.Visible, button.Activated = true, event()
local listeners = require("../../src/core/listeners")
local cfg, state = {autofarm=false}, {Active=true}
local modules = {
	["@s/services"]={UserInputService=input, LocalPlayer={PlayerGui=gui}, RunService={PreRender={Wait=function() now+=0.016 end}}},
	["@s/core/listeners"]=listeners, ["@s/core/config"]={State=cfg}, ["@s/state"]=state,
	["@s/movement/walk"]={Stopped=function() return false end},
}
local function load(path)
	local run = assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(run,setmetatable({
		require=function(key) return assert(modules[key],key) end, Enum=Enum,
		os={clock=function() return now end}, firesignal=function() clicks+=1 native() end,
	},{__index=getfenv()}))
	local result=run()
	modules["@s/"..path]=result
	return result
end
local lock = load("movement/face")
load("library/features/shift_lock")(function() camera=true end)
local function key(code) return {UserInputType=Enum.UserInputType.Keyboard, KeyCode=code} end
local left,right = key(Enum.KeyCode.LeftShift), key(Enum.KeyCode.RightShift)
local function tap(k, processed, action)
	input.InputBegan.fire(k,processed)
	if action then action() end
	input.InputEnded.fire(k)
end
tap(left,false,native)
assert(camera and lock.IsEnabled() and clicks==0)
lock.Release()
assert(lock.IsEnabled())
tap(right,true,native)
assert(not lock.IsEnabled() and clicks==0)
tap(left,false)
assert(lock.IsEnabled() and clicks==1)
tap(right,false)
assert(not lock.IsEnabled() and clicks==2)
focused, camera = true,false
tap(left,false)
assert(not camera and clicks==2)
focused=false
tap(left,false,function() now+=1 end)
tap(left,false,function() input.InputBegan.fire(key(Enum.KeyCode.K),false) end)
tap(left,false,input.WindowFocusReleased.fire)
assert(clicks==2)
cfg.autofarm=true
assert(lock.Acquire() and lock.IsEnabled())
lock.Release()
assert(not lock.IsEnabled())
assert(lock.Acquire())
tap(left,false,native)
assert(not lock.IsEnabled() and not lock.Acquire())
lock.Reset()
assert(lock.Acquire())
button.Activated.fire()
lock.Release()
assert(lock.IsEnabled())
gui.ShiftLockButton=nil
tap(right,false)
assert(lock.IsEnabled())
listeners.DisconnectAll()
assert(not input.InputBegan.fire and not input.InputEnded.fire and not button.Activated.fire)
print("Shift Lock: native, emulator, typing, shortcuts, focus, manual override and cleanup passed")

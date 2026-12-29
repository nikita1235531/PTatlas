local fs=require("@lune/fs")
local r=require("@lune/roblox")
local config={State={autofarm=true,ui_scale=125}}
local listeners={}
function config.Subscribe(id,fn)
	listeners[fn]=id
	return function() listeners[fn]=nil end
end
function config.Set(id,value)
	config.State[id]=value
	for fn,key in listeners do if key==id then fn(value) end end
end
local prefs={Text=tostring,Watch=function(_,fn) fn() end}
local function signal()
	local callbacks={}
	local function add(_,fn) table.insert(callbacks,fn) end
	return {Once=add,Connect=add,fire=function() for _,fn in callbacks do fn() end end}
end
local function load(path)
	local fn=assert(loadstring(fs.readFile("src/library/"..path..".luau")))
	setfenv(fn,setmetatable({
		require=function(id) return if id=="@s/core/config" then config else prefs end,
		Instance={new=function() return {Activated=signal(),Destroying=signal()} end},
		UDim=r.UDim,UDim2=r.UDim2,Vector2=r.Vector2,Color3=r.Color3,Enum=r.Enum,
	},{__index=getfenv()}))
	return fn()
end
local create=load("elements/farm_toggle")
local hud,mini=create({}),create({})
assert(hud.Text=="Stop" and mini.Text=="Stop")
hud.Activated.fire()
assert(not config.State.autofarm and hud.Text=="Start" and mini.Text=="Start")
mini.Activated.fire()
assert(config.State.autofarm and hud.Text=="Stop")
hud.Destroying.fire()
config.Set("autofarm",false)
assert(hud.Text=="Stop" and mini.Text=="Start")
local scale=load("features/scale")
local minimum=r.Vector2.new(320,240)
assert(scale.Fit(r.Vector2.new(1920,1080),minimum)==1.25)
assert(scale.Fit(r.Vector2.new(336,256),minimum)==1)
config.Set("ui_scale",999)
assert(scale.Factor()==1.6)
config.Set("ui_scale",10)
assert(scale.Factor()==0.6)
local root={IsA=function() return false end,FindFirstChild=function() return {Scale=1.5} end}
local map={IsA=root.IsA,FindFirstChild=function() end,Parent=root}
assert((r.Vector2.new(150,90)/scale.Of(map))==r.Vector2.new(100,60))
print("HUD toggle synchronization, disposal, scale limits and nested coordinates passed")

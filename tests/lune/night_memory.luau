local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local name="Night Memory Match"
local now,run,moves,clicks=100,nil,0,0
local lighting={ClockTime=12}
local cfg={toys_enabled=true,memorymatch_night=true,wealth_clock=true,route_tween=true,autofarm=true}
local state={Bees=30,Humanoid={WalkSpeed=95},Night={},Root={Position=V.zero},Context={},Console={Status=function() end}}
local stats={ToyTimes={}}
local layer={Visible=true,GetChildren=function() return {} end}
local toy={FindFirstChild=function(_,key)
	if key=="Cooldown" then return {Value=3600,IsA=function() return true end} end
	if key=="Platform" then return {Position=V.zero,IsA=function() return true end} end
end}
local modules={
	["@s/types"]={},["@s/state"]=state,["@s/listeners/state"]={Items={Sprout={}}},
	["@s/core/manager"]={Add=function(_,cb) run=cb end,Cancel=function() end},
	["@s/core/config"]={Values=cfg,State=cfg,OnChange=function() end},
	["@s/movement"]={Move=function(_,n) assert(n==name) moves+=1 return true end},
	["@s/movement/field"]={},["@s/movement/pathfinding"]={GetPath=function() return nil end},["@s/features/gingerbread_house"]={},
	["@s/movement/shops"]={GummyBearShop=V.new(900,0,0)},
	["@s/remotes"]={Cache=function() return stats end,Button=function(_,query)
		if query then return "Play","Green" end
		clicks+=1
		if clicks==1 then return end
		stats.ToyTimes[name]=now
		layer.GetChildren=function() return {{Visible=true,IsA=function() return true end,FindFirstChild=function() return {} end}} end
	end},
	["@s/tasks"]={},["@s/services"]={Lighting=lighting,RunService={},LocalPlayer={PlayerGui={ScreenGui={MinigameLayer=layer}}},
		WaitWhile=function(f,seconds) for i=1,seconds do if not f() then return true end now+=1 end return false end},
}
local function load(path)
	local fn=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(fn,setmetatable({require=function(k) return assert(modules[k],k) end,
		os={clock=function() return now end},workspace={GetServerTimeNow=function() return now end,
			Toys={FindFirstChild=function(_,n) assert(n==name) return toy end}}},{__index=getfenv()}))
	return fn()
end
local toys=load("features/toys")
modules["@s/features/toys"]=toys
load("tasks/main/23.toys")
assert(run(state.Context) and moves==0)
lighting.ClockTime=20
state.Bees=29
assert(toys.GetCooldown(name,toy,stats)>0)
state.Bees=30
assert(not run(state.Context) and moves==1 and clicks==1)
now+=6
assert(not run(state.Context) and moves==2 and clicks==2)
now+=12
assert(run(state.Context) and clicks==2 and moves==2)
stats.ToyTimes[name]=nil
now+=3601
state.Root.Position=V.new(40,0,0)
cfg.route_tween=false
assert(run(state.Context) and moves==2)
now+=6
cfg.route_tween=true
assert(not run(state.Context) and moves==3 and clicks==3)
print("Day, night transition, bee gate, high speed, retry, menu handoff and cooldown passed")

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local convert,steps,trips,presses
local phase={Value="Idle"}
local pollen={Value=100}
local player={
	CoreStats={Pollen=pollen,Capacity={Value=100}},
	Honeycomb={Value={Phase=phase,Platform={Value={}}}},
	SpawnPos={Value={Position=V.zero}},
}
local state={Root={Position=V.zero},Context={},Console={Status=function() end}}
local cfg={autofarm=true,convert_honey=true,convert_honey_at=95,route_tween=true}
local cache={PlayerActiveTimes={}}
local displaced=false
local modules={
	["@s/features/ai/session"]={Stats={}},["@s/features/ai/strategy"]={},["@s/types"]={},
	["@s/core/manager"]={EnabledTasks={},Add=function(_,fn) convert=fn end},
	["@s/core/config"]={State=cfg},["@s/state"]=state,
	["@s/remotes"]={Cache=function() return cache end,GetBuffInfo=function() end,
		Button=function(kind)
			assert(kind=="Hives")
			presses+=1
			phase.Value="Converting"
		end},
	["@s/movement/shops"]={},["@s/features/materials"]={},["@s/movement/field"]={},["@s/features/equipment"]={},
	["@s/movement"]={Move=function(pos,name)
		assert(name=="Hive" and pos==V.zero)
		trips+=1
		state.Root.Position=V.new(0,3,0)
		return true
	end},
	["@s/services"]={LocalPlayer=player,RunService={Heartbeat={Wait=function()
		steps+=1
		assert(steps<=6)
		if steps==3 and displaced then state.Root.Position=V.new(30,0,0) end
		if steps==5 then pollen.Value=0 cache.HiveBalloon=nil end
		return true
	end}},WaitWhile=function() return true end},
}
local fn=assert(loadstring(fs.readFile("src/tasks/farm/1.convert.luau")))
setfenv(fn,setmetatable({require=function(k) return assert(modules[k],k) end,
	workspace={GetServerTimeNow=function() return 100 end}},{__index=getfenv()}))
fn()
local function check(distance,expected,balloon)
	steps,trips,presses=0,0,0
	phase.Value="Idle"
	state.Root.Position=V.new(distance,3,0)
	cfg.convert_balloon=balloon
	pollen.Value=if balloon then 0 else 100
	cache.HiveBalloon=if balloon then {Pollen=1000} else nil
	assert(convert(state.Context))
	assert(trips==expected and presses==1,"unexpected Hive moves: "..trips)
end
check(60,1,false)
check(1,0,false)
check(1,0,true)
displaced=true
check(1,1,false)
print("Hive conversion: one arrival, no repeat flights for honey or balloon, recovery after displacement")
cfg.toys_enabled,cfg.honey_wreath=true,true
local ready=true
modules["@s/features/toys"]={FieldWreath=function(pct)
	assert(pct==pollen.Value)
	return ready
end}
phase.Value="Idle"
pollen.Value=95
presses,trips=0,0
assert(convert(state.Context) and presses==0 and trips==0)
pollen.Value=100
assert(not convert(state.Context) and presses==0 and trips==0)
ready=false
displaced=false
check(60,1,false)

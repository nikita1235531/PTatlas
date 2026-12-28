local fs=require("@lune/fs")
local cap,run,watch,chosen=99,nil,nil,nil
local state={Task1={Name="guiding"},Context={}}
local cfg={quest_enabled=true,quest_puffs=true,puffs_enabled=true,puffs_maintain=false}
local obj={Name="Puff",Parent=true,FindFirstChild=function() end,IsA=function() return true end,
	GetPivot=function() return {Position="A"} end,GetDescendants=function() return {} end}
local items={Guiding={[obj]={Field="B"}}}
local mods={
	["@s/core/manager"]={EnabledTasks={},Add=function(_,fn) run=fn end},
	["@s/core/config"]={State=cfg,Subscribe=function() end},
	["@s/state"]=state,["@s/listeners/state"]={Items=items},
	["@s/movement/field"]={Find=function(p) return p end,FieldNames={A=true,B=true},Set=function(k) chosen=k end},
	["@s/remotes"]={InRoboRound=function() return false end,GetBuffTile=function() return cap and {Combo=cap} end},
	["@s/features/opportunities"]={Score=function() return 1 end},
	["@s/features/quests"]={Refresh=function() end,State={Puffshrooms={{Field="A"}}}},
	["@s/core/listeners"]={Add=function() end},
	["@s/services"]={RunService={Heartbeat={Connect=function(_,fn) watch=fn end}}},
}
local fn=assert(loadstring(fs.readFile("src/tasks/main/14.guiding.luau")))
setfenv(fn,setmetatable({require=function(k) return assert(mods[k],k) end,
	workspace={FindFirstChild=function(_,key) if key=="Puffshrooms" then return {GetChildren=function() return {obj} end} end end},
	os={clock=function() return 10 end}},{__index=getfenv()}))
fn()
assert(run()=="farm" and chosen=="A")
cap=100
watch()
assert(state.Context.Cancelled and state.Context.Cancelled2)
table.clear(state.Context)
assert(run()==true)
cfg.puffs_enabled=false
cap=nil
assert(run()=="farm" and chosen=="A")
cap=101
cfg.guiding,cfg.guidingfieldsbl=true,{}
assert(run()=="farm" and chosen=="B")
watch()
assert(not state.Context.Cancelled)
print("100x stops current and quest Puffshrooms, permits Guiding Star and resumes when buff ends")

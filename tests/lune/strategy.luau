local S = require("../../src/features/ai/strategy")
local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local ranked = {{name="X",rate=20,data={seconds=121}},{name="Y",rate=35,data={seconds=123}}}
assert(S.Field(ranked,{"X","Y"},"X",{})=="Y")
assert(S.Field(ranked,{"X","Y","Z"},"X",{Z=true})=="Z")
assert(S.Field(ranked,{"X"},"Y",{})=="X")
assert(S.Threshold(100,91,3,false,false)==90)
assert(S.Threshold(100,91,3,true,false)==100)
assert(S.Threshold(85,71,30,false,true)==65)
assert(S.Threshold(80,91,3,false,false)==80)
local watch={}
assert(not S.Stalled(watch,1,"X",V.zero,true,8))
assert(S.Stalled(watch,10,"X",V.zero,true,8))
assert(not S.Stalled(watch,19,"X",V.zero,true,8))
assert(not S.Stalled(watch,40,"X",V.new(4,0,0),true,8))
local cfg = {ai_enabled=true,autofarm=true,field="X",smart_fields={},smart_field=true,plan_items={Oil=true,Enzymes=true,Glue=true},plan_delay=20,plan_use=true,plan_reserve=5}
local stats, actions, sent = {}, {}, {}
local state={Root={Position=V.zero,Parent=true},Humanoid={Health=100},Task1={Name="setfield"},Status="farm",Context={}}
local modules = {
	["@s/features/field_policy"]=require("../../src/features/field_policy"),
	["@s/features/quest_fields"]={IsAvailable=function(field) return field=="X" or field=="Y" end},
	["@s/features/ai/strategy"]=S,["@s/features/ai/analytics"]={Summary=function() return {},{},ranked end},
	["@s/core/config"]={State=cfg,OnChange=function(k,f) actions[k]=f end,Subscribe=function(k,f) actions[k]=f end,GetUpdateEvent=function() end},
	["@s/state"]=state,["@s/features/ai/session"]={Stats=stats},["@s/listeners/state"]={Items={}},
	["@s/movement/field"]={FieldNames={X=true,Y=true},Find=function() return "Y" end},
	["@s/library/preferences"]={Text=function(v) return v end},
	["@s/remotes"]={GetBuffInfo=function(k) return k=="Glue" end,
		Cache=function() return {Eggs={Oil=6,Enzymes=5,Glue=20},PlayerActiveTimes={}} end,
		Event={PlayerActivesCommand=function(v) table.insert(sent,v.Name) end}},
}
local load=assert(loadstring(fs.readFile("src/features/ai/director.luau")))
setfenv(load,setmetatable({require=function(k) return assert(modules[k],k) end,Vector3=V,
	workspace={GetServerTimeNow=function() return 100 end},os={clock=function() return 0 end,time=function() return 500 end}
},{__index=getfenv()}))
local tick=load()
tick(1)
assert(stats.AutoField=="Y" and cfg.field=="X")
actions.plan_start()
tick(10)
assert(stats.Preparing and #sent==0)
tick(21)
tick(22)
assert(not stats.Preparing and #sent==1 and sent[1]=="Oil")
actions.plan_stop()
assert(not stats.PlanField)
cfg.smart_recovery, cfg.route_tween, cfg.recovery_time = true, true, 8
state.Task2 = {Name="token"}
state.Humanoid.Move = function() end
state.Humanoid.WalkSpeed, state.Humanoid.MoveDirection = 16, V.xAxis
modules["@s/features/ai/session"].Route = function() end
tick(25)
tick(34)
assert(state.Humanoid.Jump and state.Context.Cancelled2 and stats.Recoveries == 1)
print("Auto Field, conversion lead, recovery backoff, boost timing and inventory reserves passed")

-- No stale timeout may carry across a pause, a new target or a respawn.
local interrupted = {}
assert(not S.Stalled(interrupted,1,"X",V.zero,false,8))
assert(not S.Stalled(interrupted,50,"X",V.zero,true,8))
state.Context={}
state.Humanoid.Jump=false
state.Task2={Name="flower"}
tick(60)
state.Task2={Name="token"}
tick(70)
assert(not state.Context.Cancelled and not state.Humanoid.Jump)
state.Root={Position=V.zero,Parent=true}
tick(80)
assert(not state.Context.Cancelled)
cfg.smart_recovery=false
cfg.smart_boost=true
modules["@s/remotes"].GetBuffTile=function(name)
	if name=="X Boost" then return {TimerStart=99, TimerDur=60} end
	if name=="Y Boost" then return {TimerStart=92, TimerDur=60} end
end
tick(81)
assert(stats.ActiveBoost=="X" and not state.Context.Cancelled)
cfg.smart_fields={Y=true}
actions.smart_fields()
tick(82)
assert(stats.ActiveBoost=="Y" and stats.AutoField=="Y")
actions.plan_start()
cfg.smart_fields={}
actions.smart_fields()
tick(83)
assert(stats.PlanField=="Y" and not stats.ActiveBoost)
actions.plan_stop()
tick(84)
assert(stats.ActiveBoost=="X")
cfg.smart_fields={Locked=true}
actions.smart_fields()
tick(85)
assert(not stats.ActiveBoost and not stats.AutoField and stats.NoSafeField)
actions.plan_start()
assert(not stats.PlanField)
local fieldJob
modules["@s/core/manager"]={EnabledTasks={},Add=function(_,fn) fieldJob=fn end}
local set=assert(loadstring(fs.readFile("src/tasks/main/39.setfield.luau")))
setfenv(set,getfenv(tick))
set()
assert(fieldJob()==true, "must not walk to the manual field while every selected field is blocked")
cfg.smart_fields={Y=true}
actions.smart_fields()
tick(86)
state.Console={Status=function() end}
modules["@s/movement/field"].Set=function(name) state.FieldName=name end
assert(fieldJob()=="farm" and state.FieldName=="Y")
assert(not S.Available("Oil",{},1,0,function() end))
print("Recovery isolation, boost precedence and safe field selection passed")
assert(S.Rank(1,{},10,1)<0)
assert(S.TimeLeft({TimerStart=1,TimerDur=0},10)==0)
local seconds,ratio=S.TimeLeft({TimerStart=5,TimerDur=10},10)
assert(seconds==5 and ratio==.5)

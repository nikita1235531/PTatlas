local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local cfg={autofarm=true,fireflies=false,fireflies_hold=false,fireflies_fields_bl={},field="Other",convert_honey=true}
local state={Root={Position=V.zero},Humanoid={Health=100,WalkSpeed=24,Move=function() end},Active=true,Context={}}
local now,dark,robo,open=100,false,false,true
local stats={Capacity={Value=100},Pollen={Value=0}}
local fly={Name="Firefly",Parent=true,Position=V.new(50,2,0),IsA=function(_,k) return k=="BasePart" end}
local folder={GetChildren=function() return {fly} end}
local world={FlowerZones={FindFirstChild=function() return {Position=V.zero} end},
 FindFirstChild=function(_,name) if name=="NPCBees" then return folder end end}
local records,got,callbacks={},{},{}
local run,spawnAt
local simulate=true
local trips=0
local manager={EnabledTasks={},Add=function(name,f) assert(name=="fireflies") run=f end}
local function wait(dt)
 now+=dt
 if spawnAt and now>=spawnAt then
  spawnAt=nil
  for i,x in {51,56,61,90,52} do
   records[i]={Born=if i==5 then now-10 else now,Position=V.new(x,1,0),Bucket1=records,
    Rare=i==2,Icon=if i==3 then "rbxassetid://2306224708" else ""}
  end
 end
end
local mods={
 ["@s/core/manager"]=manager,["@s/state"]=state,
 ["@s/core/config"]={State=cfg,Subscribe=function(k,f) callbacks[k]=f end},
 ["@s/movement/field"]={Find=function(p) return if p.X>30 then "Rose Field" else "Other" end,
 Set=function(field) state.FieldName=field end},
 ["@s/features/quest_fields"]={IsAvailable=function() return open end},
 ["@s/movement/pathfinding/route_tween"]={ToField=function(p,valid)
  assert(valid())
  trips+=1
  state.Root.Position=p
  return true
 end},
 ["@s/movement/token_walk"]={Reachable=function() return true end,
 Collect=function(ctx,p,b,id) assert(ctx.IgnoreField) table.insert(got,id) b[id]=nil end},
 ["@s/listeners/state"]={Items={TokensIdMap=records}},
 ["@s/services"]={LocalPlayer={CoreStats=stats},RunService={Heartbeat={Wait=function()
  wait(0.1)
  if simulate then
   for id,t in records do
    if t.Icon=="rbxassetid://2306224708" or t.PriorityName=="Moon Charm" then
     t.Collected=true
     table.insert(got,id)
     records[id]=nil
     break
    end
   end
  end
 end}}},
 ["@s/remotes"]={InRoboRound=function() return robo end},
 ["@s/features/toys"]={NightOpen=function() return dark end}
}
local fn=assert(loadstring(fs.readFile("src/tasks/main/28.fireflies.luau")))
setfenv(fn,setmetatable({Vector3=V,workspace=world,os={clock=function() return now end},
 task={wait=wait},require=function(k) return assert(mods[k],k) end},{__index=getfenv()}))
fn()
assert(not manager.EnabledTasks.fireflies)
cfg.fireflies=true
callbacks.fireflies()
assert(manager.EnabledTasks.fireflies and run({}))
dark=true
robo=true
assert(run({}))
robo=false
local function skip()
 now+=1
 assert(run({}) and not state.FieldName)
end
open=false
skip()
open=true
cfg.fireflies_fields_bl["Rose Field"]=true
skip()
cfg.fireflies_fields_bl={}
stats.Pollen.Value=100
skip()
stats.Pollen.Value=0
fly.Position=V.new(50,30,0)
skip()
fly.Position=V.new(50,2,0)
now+=1
spawnAt=now+0.4
assert(run({})==false and state.FieldName=="Rose Field" and cfg.field=="Other")
assert(table.concat(got,",")=="3,2,1")
fly.Parent=nil
assert(run({})==false)
-- A flight gap must not release the scheduler to the ordinary farm.
now+=5
assert(run({})==false)
fly.Parent=true
fly.Position=V.new(64,2,0)
function state.Humanoid:Move(dir)
 state.Root.Position+=dir*self.WalkSpeed*0.1
end
now+=0.3
assert(run({})==false and math.abs(state.Root.Position.X-64)<1.36)
-- Same instance lands again before the old four-second cooldown.
fly.Position=V.new(76,2,0)
assert(run({})==false and math.abs(state.Root.Position.X-76)<1.36)
-- No ping-pong to a static landing and no indefinite wait.
now+=13
assert(run({}))
fly.Position=V.new(87,2,0)
now+=1
assert(run({})==false)
dark=false
assert(run({}))
-- A cluster beats a lone, slightly closer target.
dark=true
now+=2
table.clear(records)
state.Root.Position=V.new(50,0,0)
local function at(x,y)
 local f=table.clone(fly)
 f.Position=V.new(x,y or 2,0)
 return f
end
local group={at(55),at(61),at(73),at(74)}
folder.GetChildren=function() return group end
assert(not run({}) and math.abs(state.Root.Position.X-61)<1.36)
-- A delayed Moon Charm takes priority even when a new landing is available.
now+=1
records[30]={Born=now,Position=V.new(60,1,0),PriorityName="Moon Charm",Bucket1=records}
assert(not run({}) and got[#got]==30)
-- Track two rising fireflies. No prediction from one sample or after a reversal.
group={at(63,16),at(65,17)}
local function sample(x)
 now+=0.25
 for i,f in group do f.Position=V.new(x+2*i,16,0) end
 local before=state.Root.Position.X
 assert(not run({}))
 return state.Root.Position.X-before
end
assert(sample(61)==0 and sample(63)==0)
assert(sample(65)>0)
assert(sample(62)==0)
cfg.fireflies_predict=false
assert(sample(60)==0)
cfg.fireflies_predict=true
assert(sample(58)<0)
group={}
local stopped=state.Root.Position
now+=0.4
assert(not run({}) and state.Root.Position==stopped)
cfg.fireflies_wait=4
group={at(68)}
now+=1
assert(not run({}))
group={}
now+=4.2
assert(run({}))
-- Default mode holds through long gaps. A charm can outlive the landing.
cfg.fireflies_hold=true
callbacks.fireflies_hold()
world.FindFirstChild=function(_,name) if name=="FlyingEntities" then return folder end end
mods["@s/movement/field"].Find=function(p)
 if p.X>160 then return "Next" end
 if p.X>30 then return "Rose Field" end
 return "Other"
end
state.Root.Position=V.zero
group={at(80)}
local previousTrips=trips
assert(not run({}) and trips==previousTrips+1)
group={at(210)}
now+=0.25
assert(not run({}) and trips==previousTrips+1,"departed before delayed drops")
group={}
now+=45
assert(not run({}) and trips==previousTrips+1,"released field before dawn")
local function charm(id,x)
 records[id]={Born=now,Position=V.new(x,1,0),PriorityName="Moon Charm",Bucket1=records}
end
now+=0.3
charm(31,115)
assert(not run({}) and got[#got]==31,"missed remote Moon Charm")
now+=1
group={at(210)}
local toField=mods["@s/movement/pathfinding/route_tween"].ToField
mods["@s/movement/pathfinding/route_tween"].ToField=function(p,valid)
 group={}
 return toField(p,valid)
end
assert(not run({}) and trips==previousTrips+2 and state.FieldName=="Next")
now+=9
charm(32,240)
assert(not run({}) and got[#got]==32,"missed charm after despawn")
simulate=false
now+=1
charm(33,230)
for i=1,2 do
 local start=now
 assert(not run({}) and now-start>=2,"pickup did not wait for confirmation")
 now+=0.3
end
local paused=now
assert(not run({}) and now==paused,"missing retry cooldown")
simulate=true
now+=4.1
assert(not run({}) and got[#got]==33)
stats.Pollen.Value=100
assert(run({}),"blocked conversion")
stats.Pollen.Value=0
now+=1
open=false
assert(run({}),"held an unsafe field")
open=true
now+=1
group={at(215)}
assert(not run({}))
dark=false
assert(run({}))
dark=true
group={}
assert(run({}),"last night's field persisted")
state.Task1={Name="fireflies"}
cfg.fireflies=false
callbacks.fireflies()
assert(state.Context.Cancelled and not manager.EnabledTasks.fireflies)
print("Fireflies routing, delayed rewards, filters and stop passed")

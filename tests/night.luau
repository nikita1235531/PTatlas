local Night=require("../src/features/night_policy")
local cfg={night_hours=8,night_fps=30,night_limit=2,night_planters=true,night_recover=true}
local function fresh() return Night.new(100,"demo","Rose Field",cfg) end
local s=fresh()
assert(Night.valid(s) and not Night.valid({version=1}))
assert(Night.allowed(s,"setfield",100) and Night.allowed(s,"planters",100))
assert(not Night.allowed(s,"offerings",100) and not Night.allowed(s,"workshop",100))
assert(Night.spend(s,{Name="Sprinkler Builder"}) and Night.spend(s,{Name="Candy Planter"}))
assert(not Night.spend(s,{Name="Festive Planter"}) and s.spent==0)
assert(Night.spend(s,{Name="Oil",Amount=2}) and not Night.spend(s,{Name="Oil"}) and s.spent==2)
local actions={[10]="route",[30]="retry",[120]="field",[300]="hive",[600]="connection"}
for t=1,600 do
	local a=Night.step(s,100+t,{gain=0,moving=true})
	assert(a==actions[t],tostring(t))
	if t==121 then assert(not Night.allowed(s,"planters",221)) end
end
assert(s.interventions==5)
s=fresh()
for t=1,28800 do
	local a=Night.step(s,100+t,{gain=if t%60==0 then 100 else 0,pollen=t%4==0,waiting=t<60})
	assert(a==if t==28800 then "stop" else nil)
end
assert(s.idle==0 and s.stage==0)
s=fresh()
for t=1,299 do assert(not Night.step(s,100+t,{gain=0,waiting=true})) end
assert(s.interventions==0)
print("Overnight clock, protected tasks, limits and recovery stages passed")
assert(not Night.allowed(s,"toys",30000,{toys_enabled=true}))
assert(not Night.allowed(s,"toys",30000,{memorymatch_night=true}))
assert(Night.allowed(s,"toys",30000,{toys_enabled=true,memorymatch_night=true}))
s=fresh()
for i=1,10 do
 local action=Night.step(s,100+i,{moving=true,moved=false,pollen=true,gain=2})
 assert(action==(if i==10 then "route" else nil))
end
assert(s.honey==20 and s.interventions==1)
Night.step(s,111,{moving=true,moved=true,pollen=true,gain=0})
assert(s.stage==0 and s.still==0)
assert(Night.allowed(s,"fireflies",30000,{fireflies=true}))
assert(not Night.allowed(s,"fireflies",30000,{fireflies=false}))

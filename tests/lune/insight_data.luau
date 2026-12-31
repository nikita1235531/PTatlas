local r=require("@lune/roblox")
local V=r.Vector3
local data=require("../../src/library/features/insight_data")
local session=require("../../src/features/ai/session")
local sample={Eggs={Ticket=0,RoyalJelly=125,Bitterberry=9,Nope="2",Treat=125},Honeycomb={
	x1={y1={Type="Basic",Lvl=9,Gifted=false},y2={Type="Lion",Lvl=10,Traits={"Gifted"},Mutas={Attack=3}}},
	x2={y2={Type="Lion",Level=11,Mutas={{Type="Speed",Value=4}}},y1={Type="Shy",Gifted=true}},
}}
local items=data.Inventory(sample,true)
assert(#items==3 and items[1].name=="Royal Jelly" and items[3].amount==9)
assert(data.Inventory(sample,false)[1].name=="Bitterberry")
local list,total=data.Hive(sample,false)
assert(#list==4 and list[1].x==1 and list[1].y==2 and list[1].gifted and list[2].gifted==nil)
assert(total.mutated==2 and total.counts.Lion==2 and total.gifted==2 and total.unknown==1)
assert(total.sum/total.levels==10 and list[2].mutation=="Speed 4" and list[1].mutation=="Attack 3")
assert(data.Hive(sample,true)[1].name=="Basic")
assert(#data.Hive({Honeycomb={bad=4}})==0 and #data.Inventory(nil)==0)
local boosts={a={TimerStart=80,TimerDur=40},b={TimerStart=90,TimerDur=15,Combo=3},c={TimerStart=30,TimerDur=5}}
local function get(name) return boosts[name] end
local name,left,n=data.TimedBoost({"a","b","c"},get,100)
assert(name=="b" and left==5 and n==3)
assert(not data.TimedBoost({"a","b","c"},get,120))
local x,y=data.Project(V.new(0,0,-12),500,300,50)
assert(x==250 and y==150)
assert(not data.Project(V.new(0,0,1),500,300,50))
assert(not data.Project(V.new(50,0,-10),500,300,50))
local token={PriorityName="Ticket",Field="Rose",Icon="img"}
session.Reset()
session.Collect(token,10)
session.Collect(token,11)
local rows,amount=session.History()
assert(amount==2 and #rows==1 and rows[1].count==2 and session.Stats.Loot.Ticket==2)
token.Field="Stump"
session.Collect(token,12)
assert(#session.History()==2)
for i=1,600 do session.Collect(token,20+i*5) end
rows,amount=session.History()
assert(#rows==500 and amount==603 and rows[1].time==3020 and rows[500].time==525)
for i=1,20 do session.Route("Ticket",{V.new(i,0,0)},{Cost=i,Bonus=5},token) end
local decisions=session.Stats.Decisions
assert(#decisions==12 and decisions[1].cost==20 and decisions[1].icon=="img")
session.Stats.ForecastTarget=V.zero
session.Route("Field",{V.zero})
assert(decisions[1].reason=="forecast")
session.Reset()
assert(#session.History()==0 and #session.Stats.Decisions==0 and not next(session.Stats.Loot))
print("Hive, inventory, projection, boost timers, pickup rollovers and decision evidence passed")
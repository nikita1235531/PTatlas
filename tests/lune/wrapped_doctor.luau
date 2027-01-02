local D=require("../../src/library/features/wrapped_data")
local Doctor=require("../../src/features/doctor")
local function T(ru,en) return ru end
local book={}
local r=D.start(100,500)
D.sample(r,1000)
D.sample(r,200)
D.sample(r,700)
D.pick(r,{Icon="rbxassetid://1674871631"})
D.pick(r,{PriorityName="Mythic Egg"})
D.pick(r,{PriorityName="Moon Charm"})
local a=D.finish(r,200,book)
assert(a.honey==1000 and a.tickets==1 and a.rare=="Mythic Egg")
assert(#a.records==0 and a.honeyDiff==nil)
local nextRun=D.start(201,700)
for i=1,7 do D.pick(nextRun,{PriorityName="Ticket"}) end
D.pick(nextRun,{PriorityName="Turpentine"})
D.sample(nextRun,1840470700)
local b=D.finish(nextRun,7401,book)
assert(b.honeyDiff==1840469000 and b.ticketsDiff==6 and #b.records==2)
local lines=D.lines(b,T,tostring)
assert(lines[5][2]=="+1840469000")
local svg=D.svg(lines,"02:00:00")
assert(svg:find("Turpentine") and svg:find("Мёд") and svg:find("02:00:00"))
assert(D.svg({{"A&B","<script>"}},""):find("&lt;script&gt;"))
local c=D.finish(D.start(0,0),1,book)
assert(#c.records==0 and c.ticketsDiff==-7 and book.tickets==7)
local C={Defaults={puffs_min_lvl=1,puffs_max_lvl=15,fx_volume=25,field="X",theme="Standard",items={},flag=false,color="#ABCDEF"},
 Sliders={fx_volume={Min=0,Max=100}},Choices={theme={Standard=true}}}
local v={puffs_min_lvl=20,puffs_max_lvl=10,fx_volume=123,field="X",theme="missing",items={Good=true,Bad=3},flag=0,color="red"}
local issues,fixes=Doctor.scan(C,v,T)
assert(#issues==6 and fixes.flag==false and fixes.puffs_min_lvl==10 and fixes.puffs_max_lvl==20)
for id,val in fixes do v[id]=val end
assert(v.items.Good and not v.items.Bad and v.fx_volume==100 and v.theme=="Standard")
assert(#Doctor.scan(C,v,T)==0)
assert(Doctor.explain("config JSON",T):find("профиля"))
print("Wrapped income, records, tickets, SVG escaping and Doctor repair passed")

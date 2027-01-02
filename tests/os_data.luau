local D=require("../src/library/features/os_data")
local code="U2-2-100-100-15-1"
assert(D.code(D.parse(code))==code)
assert(not D.parse("U2-8-100-100-15-1"))
assert(not D.parse("U2-2-100-161-15-1"))
assert(not D.parse(code.."X"))
assert(D.plan("Honey=10, Royal Jelly=5, RoyalJelly=6").RoyalJelly==11)
assert(not D.plan("Glue=-5"))
local events={}
D.changes(events,{A=2},{B=3},42)
assert(#events==2 and events[1].delta+events[2].delta==1)
local days={}
for i=1,10 do D.record(days,i*86400,i,20) end
assert(not days["3"] and days["4"])
local total,seconds=D.week(days,10*86400)
assert(total==49 and seconds==140)
print("OS profiles, plans, weekly totals and inventory changes passed")

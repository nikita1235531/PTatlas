local catalog=require("../src/library/features/combo_data")
local match=require("../src/library/features/combo_match")
assert(#catalog==204 and catalog[103].Name=="Explosively Cool")
local empty=match(catalog,{},{},{})
assert(#empty==#catalog)
for _,r in empty do
	local bees={}
	for i,s in r.def.Slots do
		table.insert(bees,{x=s[1],y=s[2],key=s[3],level=r.def.Level,gifted=s.Gifted,mutation=r.def.Mutation})
	end
	local found=match({r.def},bees,{},{})[1]
	assert(found.missing==0 and not found.active,r.def.Name)
end
local group={catalog[103]}
local bees={{x=2,y=1,key="Cool"},{x=3,y=1,key="Bomber"},{x=4,y=1,key="Cool"}}
local r=match(group,bees,{},{true})[1]
assert(r.known and not r.active and r.count==3 and r.marks["3:1"])
bees[2].key="Basic"
r=match(group,bees,{{X=2,Y=1}},{})[1]
assert(r.active and r.missing==1 and r.marks["3:1"]==false)
local def={Level=5,Mutation="Convert Rate",Slots={{1,1,"Basic",Gifted=true}}}
local b={x=1,y=1,key="Basic",gifted=true,level=5,mutation="Conv Rate Mul 1.1"}
local function ready() return match({def},{b},{},{})[1].missing==0 end
assert(ready())
b.level=4
assert(not ready())
b.level=5
b.gifted=false
assert(not ready())
b.gifted=true
b.mutation="Attack Add 1"
assert(not ready())
print("Hive Combo layouts, parity, active anchors and requirements passed")

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local wave
local clock,late,sequence=100,false,{}
local records={}
local function add(id,x,kind,field)
	local p=V.new(x,0,0)
	records[id]={Field=field or "Rose",Born=clock,End=clock+30,Position=p,PriorityName=kind,Bucket1={[id]=p}}
end
local state={Root={Position=V.zero},Humanoid={WalkSpeed=24,Health=100}}
local ctx={}
local modules={
	["@s/state"]=state,["@s/core/config"]={State={planters_enabled=true,autofarm=true}},
	["@s/movement/field"]={Set=function(f) assert(f=="Rose") end},["@s/movement"]={},
	["@s/listeners/state"]={Items={TokensIdMap=records}},["@s/remotes"]={},
	["@s/movement/token_walk"]={
		Reachable=function() return true end,
		Collect=function(c,p,b,id)
			assert(c.Loot and b[id]==p)
			table.insert(sequence,id)
			if id==1 and #sequence==2 then return false end
			if id==6 and not c.Cancelled then c.Cancelled=true return false end
			records[id]=nil
			return true
		end,
	},
}
local chunk=assert(loadstring(fs.readFile("src/features/planter_loot.luau")))
setfenv(chunk,setmetatable({require=function(k) return assert(modules[k],k) end,
	os={clock=function() return clock end},task={wait=function(dt)
		clock+=dt
		if wave and clock>=wave then wave=nil add(10,36) end
		assert(clock<165)
		if not late and clock>=105 then late=true add(5,35,nil,"None") end
	end}},{__index=getfenv()}))
local loot=chunk()
add(1,1)
add(2,10,"Token Link")
add(3,2) records[3].Born=80
add(4,70)
assert(loot.Start(ctx,V.zero,"Rose",100))
assert(table.concat(sequence,",")=="2,1,1,5" and records[3] and records[4] and not ctx.Loot)
add(6,2)
assert(not loot.Start(ctx,V.zero,"Rose",clock) and loot.Pending() and not ctx.Loot)
ctx.Cancelled=false
modules["@s/movement/token_walk"].Collect=function(_,_,_,id) records[id]=nil return true end
assert(loot.Resume(ctx) and not records[6] and not loot.Pending())
print("Planter waves, edges, priority, retries and resume passed")
for _,kind in {"puff","wreath"} do
	table.clear(records)
	local cfg=modules["@s/core/config"].State
	cfg.planters_enabled=false
	cfg.puffs_enabled,cfg.toys_enabled,cfg.honey_wreath=true,true,true
	local tries=0
	wave=clock+5
	add(7,42,nil,"Adjacent")
	add(8,3) records[8].Born=clock-10
	add(9,65)
	modules["@s/movement/token_walk"].Collect=function(c,_,_,id)
		if id==10 then records[id]=nil return true end
		assert(id==7 and c.Loot and c.IgnoreField)
		tries+=1
		if tries==1 then return false end
		records[id]=nil
		return true
	end
	assert(loot.Drops(ctx,kind,V.zero,clock))
	assert(not wave and not records[10] and tries==2 and not records[7] and records[8] and records[9] and not ctx.IgnoreField)
end

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local state={Root={Position=V.zero},Humanoid={WalkSpeed=16},FieldName="Rose",FieldPosition=V.zero,FieldSize=V.new(40,0,40)}
local field={TreatToken={},Token={},BuffToken={},PriorityToken={},PriorityTokenLoot={},TokenLink={}}
local items={Field={Rose=field},TokensIdMap={},Bubble={},Flame={}}
local calls={}
local mods={
	["@s/types"]={},["@s/state"]=state,["@s/core/manager"]={EnabledTasks={},Priorities={}},
	["@s/core/config"]={State={flames=true,bubbles=true}},["@s/listeners/state"]={Items=items},
	["@s/services"]={WaitWhile=function() end},["@s/tasks/farm/get_field"]=function() return "Rose" end,
	["@s/tasks/farm/check_range"]=require("../../src/tasks/farm/check_range"),["@s/tasks/farm/avoid/32.overlap"]=function() return true end,
	["@s/movement/pathfinding"]={},["@s/movement/pathfinding/mesh_cache"]={},
	["@s/remotes"]={GetBuffInfo=function() return 1 end},["@s/utils/hit"]=function() return false end,
	["@s/movement"]={FarmParticle=function(pos,radius,bucket,id) table.insert(calls,{pos=pos,id=id}) return true end},
}
mods["@s/movement/token_walk"]={
	Reachable=function(token,_,_,now) return token and token.End>now end,
	Collect=function(_,pos,bucket,id)
		assert(bucket[id] and items.TokensIdMap[id])
		table.insert(calls,{pos=pos,id=id})
		return true
	end,
}
local function load(name)
	local code=fs.readFile("src/features/atlas/"..name..".luau"):gsub("%f[%a]const%f[%A]","local")
	local fn=assert(loadstring(code))
	setfenv(fn,setmetatable({Vector3=V,workspace={GetServerTimeNow=function() return 12 end},
		require=function(key) return assert(mods[key],key) end},{__index=getfenv()}))
	mods["@s/features/atlas/"..name]=fn()
	return mods["@s/features/atlas/"..name]
end
mods["@s/features/ai/session"]={Route=function() end}
mods["@s/core/manager"].Add=function() end
mods["@s/tasks/farm/avoid/35.flower"]=load("../../tasks/farm/avoid/35.flower")
load("inside")
local jobs={"tokenlink","prioritytoken","token","bubbles","flames","flower"}
for _,k in jobs do load(k) load("original/"..k) end
local cfg=mods["@s/core/config"].State
cfg.atlas_extended=true
local selectJob=load("init")
local function custom() return "PT" end
for _,k in jobs do
	assert(selectJob(k,true,custom)==custom)
	assert(selectJob(k,false,custom)==mods["@s/features/atlas/"..k])
end
assert(selectJob("convert",false,custom)==custom)
local function run(k) return selectJob(k,false,custom)({}) end
local p=V.new(6,0,2)
for id=1,3 do items.TokensIdMap[id]={End=math.huge} end
field.Token[9]=V.zero -- stale bucket entry with no live record
field.TokenLink[1]=p
field.PriorityToken[2]=p
field.Token[3]=p
field.Token[4]=V.new(1,0,0)
items.TokensIdMap[4]={End=0}
items.Bubble[5]={Position=p,End=math.huge}
items.Flame[p]={}
for _,k in jobs do assert(run(k)) end
assert(#calls==6)
assert(calls[1].id==1 and calls[2].id==2 and calls[3].id==3 and calls[4].id==5)
state.FarmArea={field="Rose",center=V.zero,size=V.new(8,0,8)}
run("token")
assert(#calls==6)
state.FarmArea=nil
run("token")
assert(#calls==7)
local center={CenterFarm=true,Origin=V.zero,Range=6}
for _,k in {"token","prioritytoken","tokenlink"} do
	assert(selectJob(k,false,custom)(center))
	assert(#calls==7)
end
center.Range=10
for _,k in {"token","prioritytoken","tokenlink"} do
	assert(selectJob(k,false,custom)(center))
end
assert(#calls==10)
print("Six original Atlas handlers, AI selection, expiry and map bounds passed")
state.FarmArea=nil
field.PriorityTokenLoot[10]=V.new(11,0,0)
field.PriorityTokenLoot[11]=V.new(1,0,0)
items.TokensIdMap[10]={End=math.huge,Rare=true}
items.TokensIdMap[11]={End=math.huge}
assert(run("prioritytoken") and calls[#calls].id==10)

cfg.atlas_extended=false
field.Token[9],field.Token[4]=nil,nil
field.PriorityTokenLoot={}
for _,k in jobs do
	assert(selectJob(k,false,custom)==mods["@s/features/atlas/original/"..k])
	assert(run(k),k)
end
cfg.priority_tokens={Ticket=true}
assert(selectJob("prioritytoken",false,custom)==custom)
state.FarmArea={field="Rose"}
assert(selectJob("flower",false,custom)==mods["@s/features/atlas/flower"])
print("Atlas 3830876 farm callbacks, selected tokens and area override passed")

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local state={Context={},FieldName="Rose",Task2={Name="flower",Priority=20}}
local function bucket()
	return {Token={},TreatToken={},TokenLink={},BuffToken={},PriorityToken={},PriorityTokenLoot={}}
end
local items={Field={Rose=bucket(),Pine=bucket()},TokensIdMap={}}
local modules={
	["@s/state"]=state,["@s/types"]={},["@s/core/config"]={State={}},
	["@s/listeners/state"]={Items=items,List={}},
	["@s/features/ai/session"]={},["@s/features/ai/analytics"]={},
	["@s/remotes"]={Events={CollectibleEvent={}}},
	["@s/movement/field"]={Find=function(pos) return if pos.X>50 then "Pine" else "Rose" end},
	["@s/utils/constants/priority_tokens"]={Discover=function() return "Test" end},
}
local spawn
local function load(path)
	local code=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(code,setmetatable({
		require=function(key) return assert(modules[key],key) end,
		getconnections=function() return {{Function=function() end}} end,
		newcclosure=function(fn) return fn end,
		hookfunction=function(original,fn) spawn=fn return original end,
	},{__index=getfenv()}))
	return code()
end
local manager=load("core/manager")
modules["@s/core/manager"]=manager
manager.Priorities.token=10
load("listeners/functions/tokens")
local function emit(id,x,icon)
	spawn("Spawn",{ID=id,Dur=10,Pos=V.new(x,0,0),Icon=icon or "test"})
	assert(items.TokensIdMap[id])
end
emit(1,80)
emit(2,5,"rbxassetid://1472135114")
assert(not state.Context.Cancelled2)
emit(3,5)
assert(state.Context.Cancelled2)
state.Context.Cancelled2=nil
for _,job in {"token","bosses","convert"} do
	state.Task2.Name=job
	emit(job,5)
	assert(not state.Context.Cancelled2)
end
state.Task2.Name="flower"
state.Context.Avoid={}
emit(4,5)
assert(not state.Context.Cancelled2)
print("Local token interrupts idle walking only")

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local state={Root={Position=V.zero},Context={},FieldName="Rose",Task2={Name="flower",Priority=20}}
local function bucket()
	return {Token={},TreatToken={},TokenLink={},BuffToken={},PriorityToken={},PriorityTokenLoot={}}
end
local items={Field={Rose=bucket(),Pine=bucket()},TokensIdMap={}}
local modules={
	["@s/state"]=state,["@s/types"]={},["@s/core/config"]={State={}},
	["@s/listeners/state"]={Items=items,List={}},
	["@s/features/atlas/inside"]=require("../../src/features/atlas/inside"),
	["@s/tasks/farm/check_range"]=require("../../src/tasks/farm/check_range"),
	["@s/features/ai/session"]=require("../../src/features/ai/session"),["@s/features/ai/analytics"]={},
	["@s/remotes"]={Events={CollectibleEvent={}}},
	["@s/movement/field"]={Find=function(pos) return if pos.X>50 then "Pine" else "Rose" end},
	["@s/utils/constants/priority_tokens"]={Always={Rare=true},Discover=function(icon) return if icon=="rare" then "Rare" else "Test" end},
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
modules["@s/features/token_watch"]=load("features/token_watch")
modules["@s/services"]={LocalPlayer={Name="tester",DisplayName="tester"}}
modules["@s/features/recorder"]=load("features/recorder")
local manager=load("core/manager")
modules["@s/core/manager"]=manager
manager.Priorities.token=10
load("listeners/functions/tokens")
local function emit(id,x,icon,rainbow)
	spawn("Spawn",{ID=id,Rainbow=rainbow,Dur=10,Pos=V.new(x,0,0),Icon=icon or "test"})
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

table.clear(state.Context)
state.FarmArea={field="Rose",center=V.zero,size=V.new(10,1,10)}
emit(5,25)
assert(not state.Context.Cancelled2,"outside farm area")
state.Context.CenterFarm=true
state.Context.Origin,state.Context.Range=V.zero,3
emit(6,5)
assert(not state.Context.Cancelled2,"outside radius")
state.Root.Position=V.new(0,7,0)
emit(7,3)
assert(not state.Context.Cancelled2,"outside height")
state.Context.IgnoreHeight=true
emit(8,3)
assert(state.Context.Cancelled2,"valid boundary pickup")
emit(9,3,nil,true)
emit(9,80)
local rose,pine=items.Field.Rose,items.Field.Pine
assert(not rose.PriorityToken[9] and not rose.PriorityTokenLoot[9])
emit(9,90)
assert(pine.Token[9].X==90)
emit(9,3,nil,true)
assert(not pine.Token[9] and rose.PriorityTokenLoot[9])
local collected=items.TokensIdMap[9]
spawn("Collect",{ID=9})
assert(collected.Collected==true)
assert(not items.TokensIdMap[9] and not rose.PriorityToken[9] and not rose.PriorityTokenLoot[9])
print("Farm bounds, token replacement and collection passed")
emit(10,3,"rare")
assert(rose.PriorityTokenLoot[10] and rose.PriorityToken[10] and items.TokensIdMap[10].Rare)
spawn("Collect",{ID=10})
assert(not rose.PriorityTokenLoot[10] and not rose.PriorityToken[10])
local watch=modules["@s/features/token_watch"]
local rec=modules["@s/features/recorder"].Data
rec.On=true
local session=watch.Begin(V.zero,10)
emit(11,3)
emit(12,2)
emit(13,80)
spawn("Collect",{ID=11})
local lost=items.TokensIdMap[12]
spawn("Destroy",12)
assert(not lost.Collected)
assert(session.Collected==1 and session.Missed==1 and not next(session.Tokens))
assert(rec.Tokens.test.Got==1 and rec.Tokens.test.Missed==1 and rec.Tokens.test.Seen==2)
assert(not items.TokensIdMap[12])
watch.Finish()
local rows,n=modules["@s/features/ai/session"].History()
assert(n==3 and rows[1].name=="Test" and rows[2].name=="Rare" and rows[1].field=="Rose")

table.clear(state.Context)
state.FarmArea=nil
state.Root.Position=V.zero
emit(21,3,"https://www.roblox.com/asset/?id=1629547638")
emit(22,3,"rbxassetid://253828517")
emit(23,3,"1472135114")
assert(rose.TokenLink[21] and rose.BuffToken[22].Name=="Melody" and rose.TreatToken[23])
local tracked=watch.Begin(V.zero,10)
emit(24,3)
emit(24,80)
assert(not tracked.Tokens[24] and not rose.Token[24] and pine.Token[24])
watch.Finish()
table.clear(state.Context)
state.Context.BalloonFarm=true
modules["@s/features/ai/under"]=function(pos) return pos.X<4 end
emit(25,6)
assert(not state.Context.Cancelled2)
emit(26,3)
assert(state.Context.Cancelled2)
print("Asset formats, recycled IDs and balloon-aware wakeups passed")

local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local state={Active=true,Context={},FieldName="Rose",FieldPosition=V.zero,Console={Log=function() end}}
local cfg={enable_websocket=true,follow="A",follow_sprinkler_only=true}
local callbacks,jobs,sent={},{},{}
local build=0
local signal={Connect=function() end}
local ws={OnMessage=signal,OnClose=signal,Send=function(_,msg) table.insert(sent,msg) end}
local players={FindFirstChild=function(_,name)
	return {IsA=function() return true end,UserId=if name=="A" then 10 else 20}
end}
local modules={
	["@s/library/preferences"]={Text=function(v) return v end},
	["@s/types"]={},["@s/state"]=state,["@s/features/follow"]={},["@s/movement/field"]={},
	["@s/core/config"]={State=cfg,OnChange=function(id,f) callbacks[id]=f end},
	["@s/core/tasks"]={Cancel=function() end,Add=function(_,f) f() end},
	["@s/core/manager"]={Cancel=function() end,Add=function(k,f) jobs[k]=f end},
	["@s/movement"]={FarmParticle=function() return true end},
	["@s/movement/walk"]={WaitUntilLanded=function() end},
	["@s/integrations"]={GetUrl=function() return "mock" end},
	["@s/services"]={Players=players,LocalPlayer={UserId=1},HttpService={JSONEncode=function(_,msg) return msg end}},
	["@s/remotes"]={Cache=function() return {EquippedSprinkler="Basic Sprinkler"} end,
		Event={PlayerActivesCommand=function() build+=1 end}},
	["@s/utils/format"]=require("../../src/utils/format"),
}
local toy={FindFirstChild=function(_,name)
	if name=="PlaytimeCooldown" then return {Value=100,IsA=function() return true end} end
	return "requirements"
end}
modules.requirements={}
local function load(path)
	local code=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(code,setmetatable({Vector3=V,task={wait=function() end},
		WebSocket={connect=function() return ws end},workspace={Toys={FindFirstChild=function() return toy end}},
		require=function(k) return assert(modules[k],k) end},{__index=getfenv()}))
	return code()
end
local socket=load("integrations/websocket")
modules["@s/integrations/websocket"]=socket
load("tasks/main/30.follow")
load("tasks/farm/11.sprinklers")
socket.Connect()
assert(sent[1].data==10)
cfg.follow="B"
callbacks.follow()
assert(sent[2].data==20)
assert(jobs.sprinklers({}) and build==0)
cfg.follow="None"
callbacks.follow()
assert(sent[3].data==nil and sent[3].type=="follow")
assert(jobs.sprinklers({}) and build==1)
local text,play,built=nil,50,false
state.Notify=function(_,msg) text=msg end
local remote=modules["@s/remotes"]
remote.StatTools={GetTotalPlaytime=function() return play end,CheckReqs=function() return built end}
remote.Cache=function() return {SystemTimes={GingerbreadPlaytime=0},Totals={GBCRem=0.25}} end
local check=load("features/gingerbread_house")
check()
assert(text:find("not built"))
built=true
check()
assert(text:find("00:00:50"))
play=210
check()
assert(text:find("ready: 2") and text:find("00:00:55"),text)
print("Live follow subscription, sprinklers and Gingerbread House passed")

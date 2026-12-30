local fs=require("@lune/fs")
local V=require("@lune/roblox").Vector3
local signals,actions,connections={},{},{}
local function signal()
	local s={}
	s.Connect=function(_,cb) s.cb=cb return {Disconnect=function() end} end
	s.Once=s.Connect
	return s
end
local http={GenerateGUID=function() return string.rep("a",32) end,
	JSONDecode=function(_,v) return signals[v] end,JSONEncode=function(_,v) return v end}
local function open(url)
	local ws={url=url,OnClose=signal(),OnMessage=signal(),Send=function(self,v) self.message=v end,Close=function(self) self.closed=true end}
	table.insert(connections,ws)
	return ws
end
local now=100
local beat=signal()
local screen={Destroying=signal()}
local state={Root={Position=V.zero}}
local stats={Honey={Value=30},Pollen={Value=40},Capacity={Value=50}}
local services={LocalPlayer={CoreStats=stats,Name="Me"},HttpService=http,RunService={Heartbeat=beat}}
local cfg={enable_websocket=true,storm_url="wss://example.test",field="Rose",autofarm=false}
local modules={
	["@s/services"]=services,["@s/state"]=state,["@s/core/config"]={State=cfg,
		OnChange=function(k,v) actions[k]=v end,Set=function(k,v) cfg[k]=v end,GetUpdateEvent=function() end},
	["@s/movement/field"]={FieldNames={Rose=true,Pine=true}},
	["@s/utils/digest"]=function() return string.rep("f",64) end,
	["@s/integrations/radar"]={Create=function() return function() end end,
		Scan=function() return {{kind="player",name="secret"}} end}
}
local clipboard
local fn=assert(loadstring(fs.readFile("src/integrations/live.luau")))
setfenv(fn,setmetatable({game={JobId="demo"},WebSocket={connect=open},require=function(k) return assert(modules[k],k) end,
	setclipboard=function(v) clipboard=v end,task={spawn=function(f) f() end},os={clock=function() return now end}},{__index=getfenv()}))
fn()(screen)
assert(#connections==0)
actions.live_start()
local host=connections[1]
signals.start={type="farm",running=true}
host.OnMessage.cb("start")
assert(not cfg.autofarm)
signals.pair={type="paired",key=string.rep("b",32)}
host.OnMessage.cb("pair")
actions.live_copy()
assert(clipboard=="https://example.test/#"..string.rep("a",32).."."..string.rep("b",32))
actions.party_create()
local party=connections[2]
signals.join={type="joined"}
party.OnMessage.cb("join")
party.OnMessage.cb("start")
assert(not cfg.autofarm)
host.OnMessage.cb("start")
assert(cfg.autofarm)
signals.bad={type="field",field="missing"}
host.OnMessage.cb("bad")
assert(cfg.field=="Rose")
signals.good={type="field",field="Pine"}
host.OnMessage.cb("good")
assert(cfg.field=="Pine")
beat.cb()
assert(host.message.bag==80 and host.message.points[1].name~="secret" and party.message.type=="status")
actions.live_stop()
signals.stop={type="farm",running=false}
host.OnMessage.cb("stop")
assert(cfg.autofarm and host.closed)
screen.Destroying.cb()
assert(party.closed)
print("Local opt-in, pairing, privacy, field checks, party isolation, revoke passed")

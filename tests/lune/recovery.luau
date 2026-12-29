local fs = require("@lune/fs")
local queue, events, cfg = {}, {}, {auto_rejoin=false}
local count, saves, code = 0, 0, 277
local function bind(key)
	local function subscribe(_,fn)
		events[key]=fn
		return {Disconnect=function() events[key]=nil end}
	end
	return {Connect=subscribe,Once=subscribe}
end
local gui={ErrorMessageChanged=bind("error"), GetErrorCode=function() return {Value=code} end}
local teleport={TeleportInitFailed=bind("failed"),Teleport=function() count+=1 end}
local modules={
	["@s/state"]={},["@s/services"]={LocalPlayer=1},["@s/library/preferences"]={Text=tostring},
	["@s/core/diagnostics"]=require("../../src/core/diagnostics"),
	["@s/core/tasks"]={Add=function() end,Cancel=function() end},
	["@s/core/config"]={State=cfg,SaveConfig=function() saves+=1 return true end,
		GetUpdateEvent=function() end,OnChange=function() end,
		Subscribe=function(_,cb) events.reset=cb return function() end end},
}
local chunk=assert(loadstring(fs.readFile("src/features/recovery.luau")))
setfenv(chunk,setmetatable({
	require=function(id) return assert(modules[id]) end,
	game={GetService=function(_,key) return if key=="GuiService" then gui else teleport end},
	task={delay=function(delay,fn) table.insert(queue,{delay,fn}) end},
},{__index=getfenv()}))
chunk()({Destroying=bind("close")})
events.error("lost")
cfg.auto_rejoin=true
code=267
events.error("kick")
assert(#queue==0)
code=277
events.error("lost")
events.error("")
table.remove(queue,1)[2]()
assert(count==0)
events.error("lost")
events.error("lost")
for _,seconds in {3,6,12} do
	assert(#queue==1 and queue[1][1]==seconds)
	table.remove(queue,1)[2]()
	events.failed(1,nil,"offline")
	events.failed(1,nil,"duplicate")
end
assert(#queue==0 and count==3 and saves==3)
events.reset()
events.error("lost")
events.close()
table.remove(queue,1)[2]()
assert(count==3 and saves==4 and not events.error)
print("Rejoin: opt-in, network codes, cancellation, backoff, deduplication and shutdown passed")
local state=modules["@s/state"]
local saved=0
state.Night={deadline=os.time()+3600,retries=0}
state.SaveNight=function() saved+=1 end
chunk()({Destroying=bind("close")})
events.error("lost")
for _,seconds in {3,6,12,24,48,96,120,120} do
	assert(#queue==1 and queue[1][1]==seconds)
	table.remove(queue,1)[2]()
	events.failed(1,nil,"offline")
end
assert(#queue==0 and state.Night.retries==8 and saved==8)
events.reset()
events.error("lost")
state.Night.deadline=os.time()-1
table.remove(queue,1)[2]()
assert(count==11 and saved==8)
events.close()
print("Night reconnect backoff, checkpoint and deadline passed")

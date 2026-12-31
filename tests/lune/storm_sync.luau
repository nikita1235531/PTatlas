local fs = require("@lune/fs")
local r = require("@lune/roblox")
local function event()
	local e = {}
	function e:Connect(fn)
		self.fire = fn
		return {Disconnect=function() self.fire=nil end}
	end
	e.Once=e.Connect
	return e
end
local me = {UserId=1}
local root = {Position=r.Vector3.zero,CFrame=r.CFrame.new()}
local char = {FindFirstChild=function() return root end, FindFirstChildOfClass=function() return {Health=10} end}
local peer = {UserId=2,Character=char}
local players = {PlayerAdded=event(),PlayerRemoving=event(),GetPlayers=function() return {me,peer} end}
local step, destroyed = event(),event()
local state = {Root={Position=r.Vector3.zero}}
local cfg = {enable_websocket=true,storm_sync=true,storm_show=true,storm_range=200,storm_url="ws://127.0.0.1:8788"}
local now, open, connects, current = 0,0,0,nil
local shown, heading
local modules = {
	["@s/services"]={LocalPlayer=me,Players=players,RunService={RenderStepped=step}},
	["@s/state"]=state,
	["@s/core/config"]={State=cfg,GetUpdateEvent=function() end},
	["@s/library/preferences"]={English=function() return true end},
	["@s/utils/digest"]=function(input) return string.rep(input:sub(-1),64) end,
	["@s/movement/storm_shadow"]=function(c,_,_,opts,id)
		assert(c==char and not opts.flight_cam and id==string.rep("2",64))
		open+=1
		return {Move=function(p,_,d) shown,heading=p,d end,Close=function() open-=1 end}
	end,
}
local function connect(url)
	assert(url==cfg.storm_url.."/v1/"..string.rep("a",64).."/"..string.rep("1",64))
	connects+=1
	current={OnMessage=event(),OnClose=event(),Send=function(self,msg) self.sent=msg end,Close=function(self) self.closed=true end}
	return current
end
local chunk = assert(loadstring(fs.readFile("src/integrations/storm_sync.luau")))
setfenv(chunk,setmetatable({require=function(id) return assert(modules[id]) end,game={JobId="a",PlaceId=1},
	WebSocket={connect=connect},task={spawn=function(fn) fn() end},os={clock=function() return now end}},{__index=getfenv()}))
chunk()({Destroying=destroyed})
local function frame(dt) now+=dt or 0.2 step.fire(dt or 0.2) end
frame()
state.StormFlight=true
frame()
assert(current.sent=="1")
local msg=string.rep("2",64).."1"
current.OnMessage.fire(string.rep("1",65))
frame()
assert(open==0)
current.OnMessage.fire(msg)
frame()
assert(open==1)
-- Alternating lateral corrections and repeated snapshots must not swing the nose.
for _,fps in {30,60,120} do
	local start = root.Position.X
	for i=1,fps/2 do
		root.Position=r.Vector3.new(start+math.floor(i*15/fps)*4,0,if i%2==0 then 0.6 else -0.6)
		frame(1/fps)
		if i>fps*0.2 then
			assert(heading.X>0.98 and math.abs(shown.Z)<0.22)
		end
	end
end
local before=shown
root.Position-=r.Vector3.xAxis*2
frame(1/60)
assert(heading.X>0.98 and (shown-before).Magnitude<1)
for i=1,30 do
	root.Position+=r.Vector3.zAxis
	frame(1/60)
end
assert(heading.Z>0.99)
root.Position=-r.Vector3.xAxis*110
frame(1/60)
assert(shown==root.Position and heading==root.CFrame.LookVector)
root.Position=r.Vector3.xAxis*300
frame()
assert(open==0)
root.Position=r.Vector3.zero
frame()
assert(open==1)
frame(3.1)
assert(open==0)
state.StormFlight=false
current.OnMessage.fire(msg)
frame()
assert(open==1 and current.sent=="0")
local old=current
old.OnClose.fire()
assert(open==0)
frame(2)
old.OnMessage.fire(msg)
frame()
assert(connects==2 and open==0)
current.OnMessage.fire(msg)
frame()
assert(open==1)
players.PlayerRemoving.fire(peer)
assert(open==0)
frame(26)
assert(current.sent=="p")
frame(15)
assert(current.closed)
frame(2)
assert(connects==3)
destroyed.fire()
assert(current.closed and not step.fire and not players.PlayerAdded.fire)
print("Storm sync, range, expiry, stale socket, timeout, reconnect and cleanup passed")

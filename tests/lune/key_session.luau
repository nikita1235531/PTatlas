local fs=require("@lune/fs")
local globals={}
local now=100.25
local pending,notifications=nil,0
local state={Context={},Active=true}
local function load(name,env)
	local f=assert(loadstring(fs.readFile("src/checks/"..name..".luau")))
	setfenv(f,setmetatable(env,{__index=getfenv()}))
	return f()
end
local world={GetServerTimeNow=function() return now end}
local policy=load("key_policy",{workspace=world})
assert(policy.now()==now)
local mods={
	["@s/checks/key_policy"]=policy,["@s/state"]=state,
	["@s/library/preferences"]={English=function() return false end},
}
local start=load("key_session",{
	_G=globals,require=function(name) return assert(mods[name]) end,
	task={
		delay=function(dt,cb)
			assert(not pending and dt>0 and dt<=1)
			pending={dt=dt,cb=cb}
			return pending
		end,
		cancel=function(job) assert(job==pending) pending=nil end,
	},
	game={GetService=function(_,name)
		assert(name=="StarterGui")
		return {SetCore=function(_,event,msg)
			assert(event=="SendNotification" and msg.Title=="Universe")
			notifications+=1
		end}
	end},
})
local function session(expires)
	local s={Parent=true,Enabled=false,destroyed=0}
	s.Destroying={Once=function(_,cb) s.finish=cb end}
	function s:Destroy()
		self.destroyed+=1
		self.Parent=nil
		if self.finish then self.finish() end
	end
	policy.Expires=expires
	state.Active=true
	state.Context={}
	globals.atlas=s
	return s,start(s)
end
local function advance(to)
	local job=pending
	pending=nil
	now=to
	job.cb()
end
local s,ok=session(0)
assert(ok and not pending and state.Active)
s,ok=session(102)
assert(ok and pending.dt==1)
advance(101.25)
assert(state.Active and pending.dt==.75 and s.Parent)
advance(102)
assert(s.destroyed==1 and not pending and notifications==1)
assert(not state.Active and state.Context.Cancelled and state.Context.Cancelled2)
s,ok=session(101)
assert(not ok and s.destroyed==1 and notifications==2)
s,ok=session(110)
s:Destroy()
assert(not pending and notifications==2)
s,ok=session(110)
globals.atlas={}
advance(111)
assert(not pending and s.destroyed==0 and state.Active)
s,ok=session(120)
advance(500)
assert(not state.Active and notifications==3 and s.destroyed==1)
world.GetServerTimeNow=function() error("unavailable") end
assert(math.abs(policy.now()-os.time())<=1)
print("Key expiry, hidden UI, lifetime access, manual close, delayed wake and reload passed")

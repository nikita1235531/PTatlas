local r=require("@lune/roblox")
local fs=require("@lune/fs")
local clock,anchors,objects=0,{},{}
local services={
	GuiService={ReducedMotionEnabled=false},
	Debris={AddItem=function(_,o,duration) assert(duration==1.2) table.insert(anchors,o) end},
	TweenService={Create=function(_,o,_,props) return {Play=function() o.goal=props end} end},
}
local function make(class,parent)
	local obj={ClassName=class,Parent=parent,Emit=function(self,n) self.emitted=n end}
	table.insert(objects,obj)
	return obj
end
local f=assert(loadstring(fs.readFile("src/movement/landing_fx.luau")))
setfenv(f,setmetatable({game={GetService=function(_,key) return services[key] end},Instance={new=make},
	workspace={},os={clock=function() return clock end},TweenInfo={new=function() return {} end},
},{__index=function(_,k) return r[k] or getfenv(0)[k] end}))
local burst=f()
local function check(y,air,expected)
	local before=#objects
	local point=r.Vector3.new(2,y,3)
	burst(point,false,air)
	local count,flash,rings=0,0,0
	for i=before+1,#objects do
		local item=objects[i]
		if item.ClassName=="ParticleEmitter" then count+=1 assert(item.emitted>0) end
		if item.ClassName=="SurfaceGui" then rings+=1 end
		if item.Name=="ArrivalFlash" then
			assert(not item.CanCollide and not item.CanTouch and item.goal.Transparency==1)
			assert(item.Parent==anchors[#anchors] and item.Position==item.Parent.Position)
			flash+=1
		end
	end
	assert(count==expected and flash==1)
	assert(rings==(if air or expected==1 then 0 else 1))
end
check(0,false,3)
clock=.12
check(1,false,1)
clock=1.5
check(10,true,3)
services.GuiService.ReducedMotionEnabled=true
burst(r.Vector3.zero)
assert(#anchors==3)
print("Landing bursts survive rapid arrivals and respect reduced motion")

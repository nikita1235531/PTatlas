-- Simulate a crowded scene without thousands of GUI objects or real frame delays.
local r=require("@lune/roblox")
local fs=require("@lune/fs")
local V,CF=r.Vector3,r.CFrame
local function signal()
	local s={}
	function s:Connect(cb)
		assert(not s.run)
		s.run=cb
		return {Disconnect=function() s.run=nil end}
	end
	return s
end
local world={DescendantAdded=signal(),DescendantRemoving=signal()}
local heartbeat=signal()
local objects={}
function world:GetChildren() return table.clone(objects) end
function world:FindFirstChild() return nil end
local function empty() return {} end
local function isPart(_,class) return class=="BasePart" or class=="Part" end
for i=1,2600 do
	local pos=V.new(i%65-32,math.floor(i/65)-20,0)
	objects[i]={Parent=world,Name="Wall",IsA=isPart,GetChildren=empty,
		Position=pos,CFrame=CF.new(pos),Size=V.one*3,Shape=r.Enum.PartType.Block,
		Color=r.Color3.fromHex("8CADD1"),Transparency=0,LocalTransparencyModifier=0}
end
local function destroy(self) self.Parent=nil end
local instances={}
local function create(class)
	local v={Destroy=destroy}
	if class=="Part" then table.insert(instances,v) end
	return v
end
local saved={{pos=V.zero,width=1,depth=1,color=r.Color3.fromHex("FF2200")}}
local deps={
	["@s/services"]={RunService={Heartbeat=heartbeat}},
	["@s/features/ai/field_plot"]={Archived=function()
		return saved
	end},
}
local fn=assert(loadstring(fs.readFile("src/library/features/world_scene.luau")))
setfenv(fn,setmetatable({workspace=world,Instance={new=create},Vector3=V,CFrame=CF,Enum=r.Enum,
	require=function(k) return assert(deps[k]) end,os={clock=function() return 0 end}},{__index=getfenv()}))
local scene=fn()({},1/12)
local camera={FieldOfView=44,CFrame=CF.new(0,0,10)}
local layers=table.create(9,true)
local t=0
local function render(detail,low)
	t+=.25
	return scene.Update(camera,640,480,layers,detail,low,t)
end
local function flush(detail,low)
	render(detail,low)
	for i=1,120 do
		heartbeat.run()
		if i%12==0 then render(detail,low) end
	end
	local n,busy=render(detail,low)
	assert(not busy)
	return n
end
local n,busy=render(1)
assert(busy and n==85)
assert(flush(1)==2400)
assert(flush(2)==2601)
layers[7]=false
assert(flush(2)==2600)
assert(flush(3)==450)
assert(flush(1,true)==450)
camera.CFrame=CF.new(100,0,10)
assert(flush(2)==0)
camera.CFrame=CF.new(0,0,10)
assert(flush(2)==2600)
scene.Suspend()
assert(not heartbeat.run and not world.DescendantAdded.run and not world.DescendantRemoving.run)
for _,part in instances do assert(not part.Parent) end
print("3D map detail budgets, archived flowers, frustum and disposal passed")

local fs=require("@lune/fs")
local r=require("@lune/roblox")
local data=require("../../src/movement/storm_data")
local process=require("@lune/process")
local unpacked=process.exec("node",{"-e",[[
const fs=require('fs'), z=require('zlib'), file=fs.readFileSync("src/movement/storm_data.luau","utf8");
const get=k=>z.zstdDecompressSync(Buffer.from(file.split(k+' = "')[1].split('"')[0],"base64"));
if(get("Pixels").length!==512*512*4) throw Error("texture");
process.stdout.write(get("Mesh"))
]]})
assert(unpacked.ok,unpacked.stderr)
local function load(path,modules,env)
	local chunk=assert(loadstring(fs.readFile("src/movement/"..path..".luau")))
	setfenv(chunk,setmetatable({require=function(id) return assert(modules[id]) end,Vector3=r.Vector3,Vector2=r.Vector2,
		CFrame=r.CFrame, Enum=r.Enum, Color3=r.Color3, Instance=env and env.Instance, game=env and env.game,
		Content={fromObject=function(v) return v end}, task={wait=function() end,spawn=function(fn) fn() end}, workspace={}},{__index=getfenv()}))
	return chunk()
end

local verts, faces, uvs, normals = {},0,0,0
local mesh={}
function mesh:AddVertex(v) table.insert(verts,v) return #verts end
function mesh:AddNormal(v) assert(v.Magnitude>0.99) normals+=1 return normals end
function mesh:AddUV(v) assert(v.X>=0 and v.X<=1 and v.Y>=0 and v.Y<=1) uvs+=1 return uvs end
function mesh:AddTriangle(a,b,c) assert(verts[a] and verts[b] and verts[c]) faces+=1 return faces end
function mesh:SetFaceUVs(id,list) assert(id==faces and #list==3) end
mesh.SetFaceNormals=mesh.SetFaceUVs
local model={Size=r.Vector3.new(2,1,8),PivotTo=function(self,frame) self.frame=frame end}
local service={
	CreateEditableMesh=function() return mesh end,
	CreateMeshPartAsync=function(_,obj) assert(obj==mesh) return model end,
	CreateEditableImage=function() return {WritePixelsBuffer=function() end} end,
	Base64Decode=function(_,v) return v end, DecompressBuffer=function() return buffer.fromstring(unpacked.stdout) end,
}
local asset=load("storm_mesh",{["@s/movement/storm_data"]=data},{game={GetService=function() return service end}})
asset.Preload()
asset.Preload()
assert(asset.Get()==model and asset.Scale==3 and model.Size==r.Vector3.new(6,3,24))
assert(not model.CanCollide and not model.CanTouch and not model.CanQuery)
assert(faces==12478 and #verts==8817 and normals==uvs)
local render, removed, binding
local run={}
function run:BindToRenderStep(key,priority,fn)
	assert(not render and priority==r.Enum.RenderPriority.Last.Value)
	render,binding=fn,key
end
function run:UnbindFromRenderStep(key)
	assert(key==binding)
	render,binding=nil,nil
end
local loaded,failed
local modules={
	["@s/movement/storm_mesh"]={Scale=asset.Scale,Preload=function() end,Get=function() return loaded,failed end},
	["@s/services"]={RunService=run},
}
local fallback
local function new(kind)
	local obj={}
	if kind=="Model" then
		fallback=obj
		function obj:PivotTo(frame) self.frame=frame end
		function obj:ScaleTo(value) self.scale=value end
	end
	return obj
end
local begin=load("storm_shadow",modules,{Instance={new=new}})
local function part(kind,value)
	return {LocalTransparencyModifier=value,IsA=function(_,name) return name==kind end}
end
local body,face,hat=part("BasePart",0.25),part("Decal",0),part("BasePart",0.1)
local meter,off=part("SurfaceGui"),part("BillboardGui")
meter.Enabled,off.Enabled=true,false
local character={GetDescendants=function() return {body, face, meter, off} end, DescendantRemoving={
	Connect=function(_,fn) removed=fn return {Disconnect=function() removed=nil end} end,
}}
local function signal()
	return {Connect=function(self,callback)
		self.fire=callback
		return {Disconnect=function() self.fire=nil end}
	end}
end
local floating,other=part("BillboardGui"),part("SurfaceGui")
floating.Enabled,other.Enabled=true,true
floating.Adornee={IsDescendantOf=function(_,model) return model==character end}
other.Adornee={IsDescendantOf=function() return false end}
local gui={DescendantAdded=signal(),DescendantRemoving=signal(),GetDescendants=function() return {floating,other} end}
modules["@s/services"].LocalPlayer={FindFirstChildOfClass=function() return gui end}
local config={flight_model="Storm Shadow",flight_scale=3}
local pending=begin(character,r.Vector3.zero,r.Vector3.xAxis,config)
pending.Move(r.Vector3.xAxis,0.01)
assert(not fallback and not render and body.LocalTransparencyModifier==0.25)
pending.Close()
loaded=model
pending.Move(r.Vector3.xAxis,0.01)
assert(not model.Parent and not render)
loaded=nil
pending=begin(character,r.Vector3.zero,r.Vector3.xAxis,config)
loaded=model
pending.Move(r.Vector3.xAxis,0.01)
assert(model.Parent and not fallback and model.frame.Position==r.Vector3.xAxis)
pending.Close()
assert(not model.Parent and body.LocalTransparencyModifier==0.25)
for _,delta in {r.Vector3.new(10,6,-3),r.Vector3.yAxis} do
	local flight=begin(character,r.Vector3.zero,delta)
	assert(not floating.Enabled and other.Enabled)
	gui.DescendantRemoving.fire(floating)
	assert(floating.Enabled)
	gui.DescendantAdded.fire(floating)
	assert(not floating.Enabled)
	assert(not meter.Enabled and not off.Enabled)
	meter.Enabled=true
	assert(body.LocalTransparencyModifier==1 and face.LocalTransparencyModifier==1)
	assert(model.Parent and not fallback)
	flight.Hide(hat)
	body.LocalTransparencyModifier,face.LocalTransparencyModifier,hat.LocalTransparencyModifier=0,0,0
	render()
	assert(not meter.Enabled)
	assert(body.LocalTransparencyModifier==1 and face.LocalTransparencyModifier==1 and hat.LocalTransparencyModifier==1)
	removed(hat)
	render()
	assert(hat.LocalTransparencyModifier==0.1)
	flight.Move(delta,0.2)
	assert(not fallback and model.Parent and model.frame.LookVector:Dot(delta.Unit)>0.999)
	local stale=render
	flight.Close()
	flight.Close()
	stale()
	assert(not render and not removed and not model.Parent)
	assert(meter.Enabled and not off.Enabled)
	assert(floating.Enabled and other.Enabled and not gui.DescendantAdded.fire and not gui.DescendantRemoving.fire)
	assert(body.LocalTransparencyModifier==0.25 and face.LocalTransparencyModifier==0)
end
print("Storm Shadow geometry, triple scale, camera overrides, accessories and avatar restoration passed")
for _,mode in {"Glider","Delta","Storm Shadow"} do
	for _,size in {1,10,3} do
		local flight=begin(character,r.Vector3.zero,r.Vector3.xAxis,{flight_model=mode,flight_scale=size})
		if mode=="Storm Shadow" then
			assert(not fallback.Parent and model.Parent and model.Size==r.Vector3.new(2,1,8)*size)
		else
			assert(fallback.Parent and fallback.scale==size)
		end
		flight.Move(r.Vector3.xAxis,0.4)
		if mode=="Storm Shadow" then
			assert(model.Parent and model.Size==r.Vector3.new(2,1,8)*size)
		else
			assert(fallback.Parent and not model.Parent)
		end
		flight.Close()
		assert(not fallback.Parent and not model.Parent and body.LocalTransparencyModifier==0.25)
	end
end
print("Alternate aircraft, deploy phase, scale reset and cleanup passed")

loaded,failed=nil,true
local flight=begin(character,r.Vector3.zero,r.Vector3.xAxis,config)
assert(fallback.Parent and not model.Parent)
flight.Close()
assert(not fallback.Parent and body.LocalTransparencyModifier==0.25)
print("Storm first frame, pending load, cancellation and unavailable mesh passed")
local preview=begin(nil,nil,nil,{previewOnly=true,size=2})
assert(preview.scale==2 and preview.PrimaryPart.Anchored and not preview.PrimaryPart.CanCollide)

loaded,failed=model,false
local clone
function model:Clone()
	clone={Size=self.Size,PivotTo=self.PivotTo,ClearAllChildren=function() end,Destroy=function(self) self.destroyed=true end}
	return clone
end
local keys={}
function run:BindToRenderStep(key,_,fn) assert(not keys[key]) keys[key]=fn end
function run:UnbindFromRenderStep(key) keys[key]=nil end
local remoteBody=part("BasePart",0.15)
local remote={DescendantAdded=signal(),DescendantRemoving=signal(),GetDescendants=function() return {remoteBody} end}
local own=begin(character,r.Vector3.zero,r.Vector3.xAxis,config)
local otherFlight=begin(remote,r.Vector3.zero,r.Vector3.yAxis,{flight_scale=5},"peer")
assert(model.Parent and clone.Parent and remoteBody.LocalTransparencyModifier==1)
assert(clone.Size==r.Vector3.new(10,5,40) and model.Size==r.Vector3.new(6,3,24))
otherFlight.Move(r.Vector3.xAxis,0.1,r.Vector3.xAxis)
assert(clone.frame.Position==r.Vector3.xAxis and model.frame.Position==r.Vector3.zero)
local first = clone.frame.LookVector
assert(first.X>0 and first.X<1 and first.Y>0)
for i=1,40 do otherFlight.Move(r.Vector3.xAxis,1/60,r.Vector3.xAxis) end
assert(clone.frame.LookVector.X>0.999)
otherFlight.Close()
assert(clone.destroyed and remoteBody.LocalTransparencyModifier==0.15 and model.Parent and body.LocalTransparencyModifier==1)
own.Close()
assert(not next(keys) and body.LocalTransparencyModifier==0.25)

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
local function load(path,modules)
	local chunk=assert(loadstring(fs.readFile("src/movement/"..path..".luau")))
	setfenv(chunk,setmetatable({require=function(id) return assert(modules[id]) end,Vector3=r.Vector3,Vector2=r.Vector2,
		CFrame=r.CFrame, task={wait=function() end}, workspace={}},{__index=getfenv()}))
	return chunk()
end
local asset=load("storm_mesh",{["@s/movement/storm_data"]=data})
local verts, faces, uvs, normals = {},0,0,0
local mesh={}
function mesh:AddVertex(v) table.insert(verts,v) return #verts end
function mesh:AddNormal(v) assert(v.Magnitude>0.99) normals+=1 return normals end
function mesh:AddUV(v) assert(v.X>=0 and v.X<=1 and v.Y>=0 and v.Y<=1) uvs+=1 return uvs end
function mesh:AddTriangle(a,b,c) assert(verts[a] and verts[b] and verts[c]) faces+=1 return faces end
function mesh:SetFaceUVs(id,list) assert(id==faces and #list==3) end
mesh.SetFaceNormals=mesh.SetFaceUVs
asset.Fill(mesh,buffer.fromstring(unpacked.stdout))
assert(faces==12478 and #verts==8817 and normals==uvs)
local model={PivotTo=function(self,frame) self.frame=frame end}
local begin=load("storm_shadow",{["@s/movement/storm_mesh"]={Get=function() return model end}})
local part={LocalTransparencyModifier=0.25,IsA=function() return true end}
local character={GetDescendants=function() return {part} end}
for _,delta in {r.Vector3.new(10,6,-3),r.Vector3.yAxis} do
	local flight=begin(character,r.Vector3.zero,delta)
	assert(model.Parent and part.LocalTransparencyModifier==1)
	flight.Move(delta,0.2)
	assert(model.frame.LookVector:Dot(delta.Unit)>0.999)
	flight.Close()
	flight.Close()
	assert(not model.Parent and part.LocalTransparencyModifier==0.25)
end
print("Storm Shadow geometry, UVs, colors, direction and avatar restoration passed")

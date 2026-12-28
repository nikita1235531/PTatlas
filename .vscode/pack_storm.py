# Convert the specific user-supplied Sketchfab glTF primitive to Luau buffers.
# python .vscode/pack_storm.py <storm_shadow_ukraine.glb> (Pillow and Node 24)
import base64, io, json, struct, subprocess, sys
from pathlib import Path
from PIL import Image

raw = Path(sys.argv[1]).read_bytes()
assert raw[:4] == b"glTF"
length = struct.unpack_from("<I",raw,12)[0]
doc = json.loads(raw[20:20+length])
data = memoryview(raw)[28+length:]
primitive = doc["meshes"][0]["primitives"][0]

def view(idx):
    v = doc["bufferViews"][idx]
    start = v.get("byteOffset",0)
    return data[start:start+v["byteLength"]]

def items(idx, fmt):
    a = doc["accessors"][idx]
    block = view(a["bufferView"])
    start = a.get("byteOffset",0)
    stride = doc["bufferViews"][a["bufferView"]].get("byteStride",struct.calcsize(fmt))
    return [struct.unpack_from(fmt,block,start+i*stride) for i in range(a["count"])]

attr = primitive["attributes"]
points = items(attr["POSITION"],"<3f")
normals = items(attr["NORMAL"],"<3f")
uv = items(attr["TEXCOORD_0"],"<2f")
indices = items(primitive["indices"],"<I")
assert len(points)==8817 and len(indices)==37434 and max(indices)[0]<len(points)
packed = bytearray()
for (x,y,z),(a,b,c),(u,v) in zip(points,normals,uv,strict=True):
    # Source nose +X and dorsal +Z -> Roblox forward -Z and up +Y.
    packed += struct.pack("<3h3b2H", *(round(t*12000) for t in (-y,z,-x)),
                         *(round(t*127) for t in (-b,c,-a)),round(u*65535),round(v*65535))
for index, in indices:
    packed += struct.pack("<H", index)
assert len(packed)==len(points)*13+len(indices)*2
tex = doc["materials"][0]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
source = doc["images"][doc["textures"][tex]["source"]]["bufferView"]
pixels = Image.open(io.BytesIO(view(source))).convert("RGBA").resize((512,512), Image.Resampling.LANCZOS).tobytes()

def pack(blob):
    js = """const z=require('node:zlib'),b=require('node:fs').readFileSync(0);
    const c=z.zstdCompressSync(b);if(!z.zstdDecompressSync(c).equals(b))throw Error('roundtrip');
    process.stdout.write(c)"""
    return base64.b64encode(subprocess.check_output(["node","-e",js],input=blob)).decode()

credit = doc["asset"]["extras"]
out = f"""-- {credit["title"]} by {credit["author"]}, {credit["license"]}
-- {credit["source"]}
-- Converted with .vscode/pack_storm.py. Quantized positions/normals/UVs and 512px base color.
return {{
    Vertices = {len(points)}, Faces = {len(indices)//3},
    Mesh = "{pack(packed)}",
    Pixels = "{pack(pixels)}",
}}
"""
Path("src/movement/storm_data.luau").write_bytes(out.encode())
print(len(points), len(indices)//3, len(out))

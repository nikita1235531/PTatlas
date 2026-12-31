local fs=require("@lune/fs")
local r=require("@lune/roblox")
local objects={}
local function new(kind)
	local obj={Name=kind,Visible=true,Image="",IsLoaded=false}
	function obj:GetPropertyChangedSignal(key)
		assert(key=="IsLoaded")
		return {Connect=function(_,fn) self.changed=fn end}
	end
	table.insert(objects,obj)
	return obj
end
local function get(name)
	for _,obj in objects do if obj.Name==name then return obj end end
	error(name)
end
local chunk=assert(loadstring(fs.readFile("src/library/features/field_icons.luau")))
setfenv(chunk,setmetatable({Instance={new=new},Enum=r.Enum,UDim=r.UDim,UDim2=r.UDim2,
	Vector2=r.Vector2,Color3=r.Color3,ColorSequence=r.ColorSequence},{__index=getfenv()}))
local art=chunk()
local show=art.Marker({})
show("Bubble")
local blue=get("UIStroke").Color
show("Gold")
assert(get("Bubble").Visible and blue~=get("UIStroke").Color)
show("Planter","rbxassetid://8284645953")
assert(not get("Bubble").Visible and get("Sprout").Visible)
local image=get("PotImage")
image.IsLoaded=true
image.changed()
assert(not get("Sprout").Visible)
show("Planter",nil)
assert(get("Sprout").Visible and image.Image=="")
local count=#objects
for i=1,100 do
	show("Bubble")
	assert(get("UIStroke").Color==blue and not get("Pot").Visible)
	show("Planter",nil)
	show(nil)
	assert(not get("Bubble").Visible and not get("Pot").Visible)
end
assert(count==#objects)
print("Bubble colors, planter fallback, loading and marker reuse passed")

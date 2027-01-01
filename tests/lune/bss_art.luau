local fs=require("@lune/fs")
local r=require("@lune/roblox")
local sheet=require("../../src/library/elements/bss_sheet")
local chunk=assert(loadstring(fs.readFile("src/library/elements/bss_icons.luau")))
local mods={["@s/library/elements/bss_sheet"]=sheet,["@s/library/elements/embedded_texture"]=function() return function() return true end end}
setfenv(chunk,setmetatable({require=function(k) return assert(mods[k]) end,Vector2=r.Vector2},{__index=getfenv()}))
local show=chunk()
local count=0
local img={}
for i,name in sheet.Names do
	assert(show(img,name))
	assert(img.ImageRectOffset==r.Vector2.new((i-1)%12*64,math.floor((i-1)/12)*64))
	if name:sub(1,6)=="Gifted" then count+=1 assert(show(img,name:sub(7))) end
end
assert(count==46 and show(img,"Mondo Chick (Lvl 8)") and show(img,"CocoCrab") and not show(img,"Unknown"))
print("BSS artwork and cell offsets passed")

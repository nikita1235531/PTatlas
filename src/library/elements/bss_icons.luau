local sheet=require("@s/library/elements/bss_sheet")
local embedded=require("@s/library/elements/embedded_texture")
local bind=embedded(sheet,"atlas/universe-bss-portraits.png")
local slots={}
for i,name in sheet.Names do slots[name:lower()]=i-1 end
local alias={cococrab="coconutcrab",commando="commandochick",mondo="mondochick",windymob="windy",
	wildwindybee="windy",rogueviciousbee="vicious",viciousbee="vicious",windybee="windy",normalaphid="aphid",
	spidercave="cavemonster",mondochickboss="mondochick",snowbear="snowbear",stickbugnymph="sticknymph"}
local assigned=setmetatable({},{__mode="k"})
return function(image,name)
	if type(name)~="string" then return false end
	local key=name:lower():gsub("%b()",""):gsub("lvl.*$",""):gsub("[^a-z]","")
	local i=slots[alias[key] or key]
	if not i then return false end
	if assigned[image]==i then return true end
	if not assigned[image] and not bind(image) then return false end
	image.ImageRectSize=Vector2.new(64,64)
	image.ImageRectOffset=Vector2.new(i%12*64,math.floor(i/12)*64)
	assigned[image]=i
	return true
end

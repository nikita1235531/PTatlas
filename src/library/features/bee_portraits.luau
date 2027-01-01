-- Prefer the bundled wiki render, then live hive art or the game catalog.
-- A streamed-out hive can become available later, so misses are never permanent.
local picture=require("@s/library/elements/bss_icons")
local Services=require("@s/services")
local U=require("@s/library/utils")
local fallbackColors={}
for group,words in require("@s/features/ai/analytics").HiveColors do
	for word in words:gmatch("%S+") do fallbackColors[word]=({Blue="6DBBFF",Red="FF7B77",White="E8DBFF"})[group] end
end
local function species(name)
	return (name:gsub("Gifted",""):gsub("%s",""):gsub("Bee$",""))
end
local function uri(value)
	if typeof(value)=="Instance" then
		if value:IsA("Decal") then value=value.Texture
		elseif value:IsA("ImageLabel") or value:IsA("ImageButton") then value=value.Image
		elseif value:IsA("StringValue") then value=value.Value
		else return end
	end
	if type(value)=="number" then value=tostring(value) end
	if type(value)~="string" or value=="" or value=="0" then return end
	if value:match("^%d+$") then return "rbxassetid://"..value end
	if value:match("^rbxasset") or value:match("^https?://") then return value end
end
local function portrait(node)
	if not node then return end
	local direct=uri(node)
	if direct then return direct end
	local best
	for _,obj in node:GetDescendants() do
		local name=obj.Name:lower()
		if name:find("gifted") or name:find("star") or name:find("level") then continue end
		if obj:IsA("Decal") or obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
			local asset=uri(obj)
			if asset and (name:find("bee") or name:find("face") or name:find("icon")) then return asset end
			best=best or asset
		end
	end
	return best
end
local function catalog(name)
	local types=Services.ReplicatedStorage:FindFirstChild("BeeTypes")
	if not types then return end
	for _,suffix in {"Icon","BeeIcon","Bee",""} do
		local asset=portrait(types:FindFirstChild(name..suffix))
		if asset then return asset end
	end
	if types:IsA("ModuleScript") then
		local ok,db=pcall(require,types)
		if ok and type(db)=="table" and type(db.GetStat)=="function" then
			for _,stat in {"Icon","CellIcon","Image","Face","Texture","IconID"} do
				local found,v=pcall(db.GetStat,db,name,stat)
				if found and uri(v) then return uri(v) end
			end
		end
	end
end

local byName,byCell,gifts,retry={},{},{},{}
local nextScan=0
local function scan()
	local now=os.clock()
	if now<nextScan then return end
	nextScan=now+2
	local player=Services.LocalPlayer
	local ref=player and player:FindFirstChild("Honeycomb")
	local hive=ref and ref.Value
	local cells=hive and hive:FindFirstChild("Cells")
	if not cells then return end
	table.clear(byCell)
	table.clear(gifts)
	for _,cell in cells:GetChildren() do
		local kind=cell:FindFirstChild("CellType") or cell:FindFirstChild("BeeType")
		if not kind or not kind:IsA("StringValue") or kind.Value=="Empty" then continue end
		local name=species(kind.Value)
		local x,y=cell.Name:match("(%d+)%D+(%d+)")
		local asset=portrait(cell)
		if asset then byName[name]=asset end
		if not x then continue end
		local id=name..":"..x..":"..y
		byCell[id]=asset
		local flag=cell:FindFirstChild("Gifted") or cell:FindFirstChild("IsGifted")
		if flag and flag:IsA("BoolValue") then gifts[id]=flag.Value
		elseif kind.Value:find("Gifted",1,true) then gifts[id]=true end
	end
end
local function resolve(key,id)
	local name=species(key)
	local exact=byCell[name..":"..id]
	if exact then return exact end
	if not byName[name] and os.clock()>=(retry[name] or 0) then
		retry[name]=os.clock()+5
		byName[name]=catalog(name)
	end
	return byName[name] or ""
end
local function gifted(key,x,y)
	return gifts[species(key)..":"..x..":"..y]
end
-- Small winged silhouette while Roblox streams the portrait.
local function bind(image)
	image.Name="BeePortrait"
	local body,photo
	local function piece(x,y,w,h,hex,angle)
		local f=Instance.new("Frame")
		f.AnchorPoint=Vector2.new(.5,.5)
		f.Position=UDim2.fromScale(x,y)
		f.Size=UDim2.fromScale(w,h)
		f.BackgroundColor3=Color3.fromHex(hex)
		f.BorderSizePixel=0
		f.Rotation=angle or 0
		U.AddCorner(f,5)
		f.Parent=image
		return f
	end
	local function update()
		local missing=not (photo and photo.Visible) and (image.Image=="" or not image.IsLoaded)
		if missing and not body then
			piece(.23,.24,.41,.32,"D8F3FF",32)
			piece(.77,.24,.41,.32,"D8F3FF",-32)
			body=piece(.5,.58,.75,.66,"FFCD56")
			piece(.36,.57,.10,.18,"152039")
			piece(.64,.57,.10,.18,"152039")
			piece(.50,.75,.18,.06,"152039")
		end
		if body then for _,f in image:GetChildren() do if f~=photo and f:IsA("Frame") then f.Visible=missing end end end
	end
	image:GetPropertyChangedSignal("IsLoaded"):Connect(update)
	return function(key,id,isGifted)
		if not photo then
			photo=Instance.new("ImageLabel")
			photo.Name="BSSPortrait"
			photo.Size=UDim2.fromScale(1,1)
			photo.ScaleType=Enum.ScaleType.Fit
			photo.BackgroundTransparency=1
			photo.Parent=image
		end
		local name=species(key)
		photo.Visible=picture(photo,(if isGifted or key:find("Gifted") then "Gifted" else "")..name)
		local src=if photo.Visible then "" else resolve(key,id)
		if image.Image~=src then image.Image=src end
		update()
		if body then body.BackgroundColor3=Color3.fromHex(fallbackColors[species(key)] or "FFCD56") end
	end
end
return {Scan=scan,Gifted=gifted,Bind=bind}

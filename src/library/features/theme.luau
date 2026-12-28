local Field=require("@s/movement/field")
local State=require("@s/state")
local cfg=require("@s/core/config").State
local palettes={
	Dark={"0C0508","301019","591521","D3233A","FF8590","FFF4F4"},
	Gummy={"FFF9FE","F4EAF5","E2D9EF","EFA9DB","007368","281B38"},
	["Ultra Black"]={"000000","080808","202020","464646","DDDDDD","FFFFFF"},
}
local policy=require("@s/features/field_policy")
local function selected()
	return policy.Theme(cfg,State.FarmingFieldName,Field)
end
for _,palette in palettes do for i,v in palette do palette[i]=Color3.fromHex(v) end end
return function(screen)
	local cache=setmetatable({},{__mode="k"})
	local current=selected()
	local function tone(color,text)
		local p=palettes[current]
		if not p then return color end
		local h,s,v=color:ToHSV()
		if text then
			if v<0.35 then return if current=="Gummy" then p[6] else p[1] end
			return if v>0.92 and s<0.2 then p[6] elseif s>0.3 then p[5] else p[6]:Lerp(p[3],0.23)
		end
		if v>0.92 and s<0.12 then return color end
		if v<0.14 then return p[1] elseif v<0.26 then return p[2] elseif v<0.47 then return p[3] end
		if v<0.93 then return p[4] end
		return p[5]
	end
	local function paint(o)
		if o.Name=="DigitalBee" then o:SetAttribute("BeeTheme",current) return end
		if o.Name=="Universe" or o:FindFirstAncestor("Universe") or o:FindFirstAncestor("DigitalBee") then return end
		if not o.Parent or o:FindFirstAncestor("RouteMap") or o.Name=="RouteMap" then return end
		local t=o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")
		local grad=o:IsA("UIGradient")
		local border=o:IsA("UIStroke")
		if not (o:IsA("GuiObject") or grad or border) then return end
		local props=cache[o] or {}
		cache[o]=props
		local function apply(k,isText)
			local v=o[k]
			local item=props[k]
			if not item or item.last~=v then item={base=v} props[k]=item end
			local base=item.base
			if grad then
				if palettes[current] then
					local points={}
					for _,pt in base.Keypoints do table.insert(points,ColorSequenceKeypoint.new(pt.Time,tone(pt.Value,false))) end
					o[k]=ColorSequence.new(points)
				else o[k]=base end
			else o[k]=tone(base,isText) end
			item.last=o[k]
		end
		if grad or border then apply("Color",border) return end
		if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.ImageColor3~=Color3.new(1,1,1) then apply("ImageColor3",true) end
		apply("BackgroundColor3",false)
		if t then
			apply("TextColor3",true)
			if o.Font~=Enum.Font.Code or o.Text:find("[\208\209]") then
				local bold=o.FontFace.Weight.Value>=600
				o.Font=if bold then Enum.Font.BuilderSansBold else Enum.Font.BuilderSansMedium
				o.TextSize=math.max(11,math.round(o.TextSize))
			end
		end
	end
	local motion=require("@s/library/motion")
	motion.SetPalette(function(o,goals)
		if not palettes[current] or not cache[o] then return goals end
		local result
		for k,base in goals do
			if typeof(base)=="Color3" and cache[o][k] then
				result=result or table.clone(goals)
				result[k]=tone(base,k=="TextColor3" or o:IsA("UIStroke"))
				cache[o][k]={base=base,last=result[k]}
			end
		end
		return result or goals
	end)
	screen.Destroying:Once(function() motion.SetPalette(nil) end)
	local function refresh()
		for _,node in screen:GetDescendants() do paint(node) end
	end
	refresh()
	screen.DescendantAdded:Connect(function(node) task.defer(paint,node) end)
	return function()
		local nextName=selected()
		if current~=nextName then current=nextName refresh() end
	end
end

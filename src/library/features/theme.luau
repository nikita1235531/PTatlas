local Field = require("@s/movement/field")
local State = require("@s/state")
local Config = require("@s/core/config")
local policy = require("@s/features/field_policy")
local motion = require("@s/library/motion")
local Log = require("@s/core/diagnostics")
local frame = require("@s/services").RunService.RenderStepped
local palettes = {
	Iris={"130E22","231937","40315F","8052D2","D1AAFF","FAF3FF"},
	Lagoon={"07171F","102B35","1D4653","0E897F","70F3D0","F0FFFD"},
	Blue={"031125","082449","123E72","125BB9","6BE3FF","EFFAFF"},
	Red={"0C0508","301019","591521","B11D35","FF8590","FFF4F4"},
	Gummy={"FFF9FE","F4EAF5","E2D9EF","EFA9DB","007368","281B38"},
	["Ultra Black"]={"000000","0E0E0E","252525","505050","DDDDDD","FFFFFF"},
}
for _,palette in palettes do
	for i,v in palette do palette[i]=Color3.fromHex(v) end
end

return function(screen)
	local cache = setmetatable({}, {__mode="k"})
	local current, disposed, customColor, customKit
	local version=0
	local pending, connection, collecting
	local function stop()
		if connection then connection:Disconnect() connection=nil end
		pending=nil
	end
	local function blend(a,b,t,kind)
		if t>=1 then return b end
		if kind~="gradient" then return a:Lerp(b,t) end
		local points,goal={},b.Keypoints
		for i,pt in a.Keypoints do
			points[i]=ColorSequenceKeypoint.new(pt.Time,pt.Value:Lerp(goal[i].Value,t))
		end
		return ColorSequence.new(points)
	end
	local custom,shapes=nil,setmetatable({},{__mode="k"})
	local function shape(o)
		local property,value
		if o:IsA("UICorner") then
			if not shapes[o] and (o.CornerRadius.Scale~=0 or o.CornerRadius.Offset<6 or o.CornerRadius.Offset>17) then return end
			if o.Parent.Name=="Check" or o.Parent.Name=="Knob" or o.Parent.Name=="Fill" then return end
			property="CornerRadius"
			if custom then value=UDim.new(0,Config.State.paint_radius) end
		elseif o:IsA("UIStroke") then
			property="Thickness"
			if custom then value=Config.State.paint_width end
		elseif o:IsA("UIGradient") and (o.Parent.Name=="Session" or o.Parent.Name=="HoneyHistory" or o.Parent.Name=="Favorites") then
			property="Rotation"
			if custom then value=Config.State.paint_angle end
		else return end
		if not shapes[o] then shapes[o]=o[property] end
		o[property]=value or shapes[o]
	end
	local function tone(color,kind)
		local p=palettes[current]
		if not p then return color end
		local _,s,v=color:ToHSV()
		if custom then
			if custom[kind] and kind~="button" then return custom[kind] end
			if kind=="border" then return custom.outline end
			if kind=="image" and s>0.04 then return custom.icons end
			if kind=="button" then return if v>.92 then p[4] else custom.button end
			if kind=="text" and s>.25 and color.G>color.R*1.35 and color.G>color.B then return custom.success end
			if kind=="text" and s>.25 and color.R>color.G*1.35 and color.R>color.B then return custom.error end
			if kind=="text" and s<=.3 and v>=.35 and v<=.92 then return custom.muted end
		end
		if kind=="image" and s<0.03 and v>0.98 then return color end
		if kind=="text" or kind=="image" then
			if v<0.35 then return if current=="Gummy" then p[6] else p[1] end
			if s>0.3 then return p[5] end
			return if v>0.92 then p[6] else p[6]:Lerp(p[3],0.23)
		end
		if kind=="border" then return p[3]:Lerp(p[5],0.24) end
		if v>0.92 and s<0.12 then return color end
		if v<0.14 then return p[1] elseif v<0.26 then return p[2] elseif v<0.47 then return p[3] end
		if v<0.93 or current=="Gummy" then return p[4] end
		return p[5]
	end
	local function resolve(base,kind)
		if kind~="gradient" or not palettes[current] then return tone(base,kind) end
		local points={}
		for _,pt in base.Keypoints do
			local c=tone(pt.Value,"surface")
			if custom then c=c:Lerp(custom.gradient1:Lerp(custom.gradient2,pt.Time),Config.State.paint_blend/100) end
			table.insert(points,ColorSequenceKeypoint.new(pt.Time,c))
		end
		return ColorSequence.new(points)
	end
	local function write(o,k,item)
		local value=resolve(item.base,item.kind)
		item.last=value
		if o[k]~=value then o[k]=value end
		item.last=o[k]
	end
	-- One clock for all visible controls, including ColorSequence gradients.
	local function transition(o,k,item)
		item.theme=version
		if item.tween then
			local old=item.tween
			item.tween=nil
			old:Cancel()
		end
		local goal=resolve(item.base,item.kind)
		local from=o[k]
		item.last=from
		if from==goal then return end
		local parent=o
		while collecting and parent and parent~=screen do
			if parent:IsA("GuiObject") and parent.Visible==false then break end
			parent=parent.Parent
		end
		if not collecting or parent~=screen then
			item.last=goal
			o[k]=goal
			item.last=o[k]
			return
		end
		pending[item]={o,k,from,goal}
	end
	local function paint(o)
		if disposed or not o.Parent then return end
		if o.Name=="DigitalBee" then o:SetAttribute("BeeTheme",if current=="Custom" then "Standard" else current) return end
		if o.Name=="UniverseWrapped" or o:FindFirstAncestor("UniverseWrapped") or o.Name=="CosmicRim" then return end
		if o.Name=="ActivityInk" or o.Name=="GiftedRim" or o.Name=="BeePortrait" or o:FindFirstAncestor("BeePortrait") or o.Name=="FieldOutline" then return end
		if o.Name=="BossBadge" or o:FindFirstAncestor("BossBadge") then return end
		if o.Name=="PaletteSwatch" or o:FindFirstAncestor("PaletteSwatch") then return end
		if o.Name=="Universe" or o:FindFirstAncestor("Universe") or o:FindFirstAncestor("DigitalBee") then return end
		if o:FindFirstAncestor("RouteMap") and not (o:IsA("TextButton") and o.ZIndex>=22) then return end
		local grad,border=o:IsA("UIGradient"),o:IsA("UIStroke")
		if grad or border or o:IsA("UICorner") then shape(o) end
		if not (o:IsA("GuiObject") or grad or border) then return end
		local props=cache[o]
		if props then
			for k,item in props do
				if item.theme~=version then
					transition(o,k,item)
				end
			end
			return
		end
		props={}
		cache[o]=props
		local function bind(k,kind)
			local item={base=o[k],kind=kind,theme=version}
			props[k]=item
			write(o,k,item)
			o:GetPropertyChangedSignal(k):Connect(function()
				if disposed or item.tween or o[k]==item.last then return end
				if pending then pending[item]=nil end
				item.base=o[k]
				write(o,k,item)
			end)
		end
		if grad or border then bind("Color",if grad then "gradient" else "border") return end
		local kind="surface"
		if o.Name=="Check" then kind="off"
		elseif o.Name=="Fill" and o.Parent.Name=="Check" then kind="on"
		elseif o.Name=="Knob" then kind="knob"
		elseif o.Name=="Track" then kind="track"
		elseif o.Name=="Thumb" then kind="thumb"
		elseif o:IsA("TextBox") then kind="control"
		elseif o:IsA("TextButton") then kind="button" end
		bind("BackgroundColor3",kind)
		if kind=="button" and o.MouseEnter and o.BackgroundTransparency<1 then
			local item=props.BackgroundColor3
			local function highlight(nextKind)
				item.kind=nextKind
				if not custom or item.tween then return end
				if pending then pending[item]=nil end
				write(o,"BackgroundColor3",item)
			end
			o.MouseEnter:Connect(function() highlight("hover") end)
			o.MouseLeave:Connect(function() highlight("button") end)
		end
		if o:IsA("ScrollingFrame") then bind("ScrollBarImageColor3","text") end
		if o:IsA("ImageLabel") or o:IsA("ImageButton") then bind("ImageColor3","image") end
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			bind("TextColor3","text")
			if o:IsA("TextBox") then bind("PlaceholderColor3","text") end
			if o.Font~=Enum.Font.Code or o.Text:find("[\208\209]") then
				local bold=o.FontFace.Weight.Value>=600
				o.Font=if bold then Enum.Font.BuilderSansBold else Enum.Font.BuilderSansMedium
				o.TextSize=math.max(11,math.round(o.TextSize))
			end
		end
	end
	local function safePaint(o)
		local ok,err=pcall(paint,o)
		if not ok then Log.Record("Theme",err) end
	end
	-- Preserve the original target through hover and selection tweens.
	motion.SetPalette(function(o,goals)
		local props=cache[o]
		if not props then return goals end
		local result,changed
		for k,base in goals do
			local item=props[k]
			if item and typeof(base)=="Color3" then
				result=result or table.clone(goals)
				changed=changed or {}
				if pending then pending[item]=nil end
				item.base=base
				result[k]=resolve(base,item.kind)
				changed[k]=item
			end
		end
		if not changed then return goals end
		return result,function(tween)
			for _,item in changed do item.tween=tween end
			tween.Completed:Once(function()
				for k,item in changed do
					if item.tween==tween then
						item.tween=nil
						if not disposed and o.Parent then write(o,k,item) end
					end
				end
			end)
		end
	end)
	local keys={"muted","outline","control","button","hover","on","off","knob","track","thumb","icons","gradient1","gradient2","success","error"}
	local extra={"paint_enabled","paint_angle","paint_blend","paint_radius","paint_width"}
	for _,key in keys do table.insert(extra,"paint_"..key) end
	local function refresh()
		local name=policy.Theme(Config.State,State.FarmingFieldName,Field) or "Standard"
		local cfg=Config.State
		local kit=tostring(cfg.studio_canvas)..tostring(cfg.studio_surface)..tostring(cfg.studio_text)
		if name=="Custom" then for _,key in extra do kit..=tostring(cfg[key]) end end
		if disposed or (current==name and (name~="Custom" or customColor==cfg.color and customKit==kit)) then return end
		custom=nil
		if name=="Custom" then
			customColor=Config.State.color
			local ok,c=pcall(Color3.fromHex,customColor)
			if not ok then c=Color3.fromHex("756AFF") end
			local dark,white=Color3.fromHex("080A14"),Color3.fromHex("FAFCFF")
			customKit=kit
			local panel=dark:Lerp(c,.13)
			pcall(function()
				dark=Color3.fromHex(cfg.studio_canvas)
				panel=Color3.fromHex(cfg.studio_surface)
				white=Color3.fromHex(cfg.studio_text)
			end)
			palettes.Custom={dark,panel,panel:Lerp(c,.28),c,c:Lerp(white,.38),white}
			if cfg.paint_enabled then
				custom={}
				for _,key in keys do
					local valid,value=pcall(Color3.fromHex,cfg["paint_"..key])
					custom[key]=if valid then value else c
				end
				palettes.Custom[3]=custom.control
			end
		end
		version+=1
		stop()
		collecting=current~=nil and motion.Enabled() and not Config.State.perf_slow
		pending={}
		current=name
		for _,o in screen:GetDescendants() do safePaint(o) end
		collecting=false
		if not next(pending) then stop() return end
		local elapsed=0
		local duration=if Config.State.perf_light then 0.18 else 0.32
		connection=frame:Connect(function(dt)
			elapsed+=dt
			local t=if motion.Enabled() then math.min(1,elapsed/duration) else 1
			local alpha=t*t*(3-2*t)
			for item,entry in pending do
				local o,k=entry[1],entry[2]
				if not o.Parent or item.tween then pending[item]=nil continue end
				item.last=blend(entry[3],entry[4],alpha,item.kind)
				o[k]=item.last
				item.last=o[k]
			end
			if t>=1 or not next(pending) then stop() end
		end)
	end
	screen.Destroying:Once(function() disposed=true stop() motion.SetPalette(nil) end)
	screen.Destroying:Once(Config.Subscribe("theme",refresh))
	screen.Destroying:Once(Config.Subscribe("theme_field",refresh))
	local queued=false
	local function schedule()
		if queued or disposed then return end
		queued=true
		task.defer(function() queued=false refresh() end)
	end
	for _,key in extra do screen.Destroying:Once(Config.Subscribe(key,schedule)) end
	screen.Destroying:Once(Config.Subscribe("color",schedule))
	for _,key in {"studio_canvas","studio_surface","studio_text"} do
		screen.Destroying:Once(Config.Subscribe(key,schedule))
	end
	screen.DescendantAdded:Connect(function(o) task.defer(safePaint,o) end)
	refresh()
	return refresh
end

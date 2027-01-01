local C=require("@s/core/config")
local cfg=C.State
local Services=require("@s/services")
local Motion=require("@s/library/motion")
local T=require("@s/library/features/panel_kit").T
local Utils=require("@s/library/utils")
local function subscribe(screen,id,fn)
	screen.Destroying:Once(C.Subscribe(id,fn))
	fn(cfg[id])
end

return function(ui,book)
	local screen=ui.Screen
	C.OnChange("fx_preview",function() Motion.Reveal(ui.Content,true) end)
	local badge=ui.Main:FindFirstChild("NovaBadge",true)
	if badge then
		local createBee=require("@s/library/elements/bee")
		local bee=createBee(badge,15)
		bee.Position=UDim2.fromOffset(17,24)
		bee.ZIndex=badge.ZIndex+3
		subscribe(screen,"fx_bee",function(on) bee.Visible=on end)
	end
	local avatar=ui.Main:FindFirstChild("UniverseProfile",true)
	if avatar then
		local rim=Utils.AddBorder(avatar,Color3.new(1,1,1))
		rim.Name="CosmicRim"
		rim.Thickness=2
		local grad=Instance.new("UIGradient")
		grad.Name="CosmicRim"
		grad.Parent=rim
		local colors={Aurora={"6BFBEB","AE68FF"},Solar={"FFDD75","F54B6D"},Frost={"CEFBFF","567DFF"}}
		local animation
		local function refresh()
			if animation then animation:Cancel() animation=nil end
			local palette=colors[cfg.fx_frame]
			rim.Enabled=palette~=nil
			if not palette then return end
			grad.Color=ColorSequence.new(Color3.fromHex(palette[1]),Color3.fromHex(palette[2]))
			grad.Rotation=0
			if Motion.Enabled() and not cfg.perf_light and screen.Enabled and avatar.Visible and avatar.Parent.Visible and ui.Main.Visible then
				animation=Services.TweenService:Create(grad,TweenInfo.new(3,Enum.EasingStyle.Linear,Enum.EasingDirection.InOut,-1),{Rotation=360})
				animation:Play()
			end
		end
		for _,id in {"fx_frame","reduce_motion","perf_light"} do screen.Destroying:Once(C.Subscribe(id,refresh)) end
		for _,o in {avatar,avatar.Parent,ui.Main} do o:GetPropertyChangedSignal("Visible"):Connect(refresh) end
		screen:GetPropertyChangedSignal("Enabled"):Connect(refresh)
		screen.Destroying:Once(function() if animation then animation:Cancel() end end)
		refresh()
	end
	local sound=Instance.new("Sound")
	sound.Name="UniverseClick"
	sound.SoundId="rbxasset://sounds/electronicpingshort.wav"
	sound.Parent=screen
	local last=-1
	local function click()
		if os.clock()-last<0.06 then return end
		last=os.clock()
		sound.Volume=math.clamp(cfg.fx_volume or 25,0,100)/100
		sound.PlaybackSpeed=(cfg.fx_pitch or 115)/100
		sound.TimePosition=0
		sound:Play()
	end
	C.OnChange("fx_test",click)
	local wired=setmetatable({},{__mode="k"})
	local function attach(o)
		if o:IsA("GuiButton") and not wired[o] then
			wired[o]=true
			o.Activated:Connect(function() if cfg.fx_sound then click() end end)
		end
	end
	for _,o in screen:GetDescendants() do attach(o) end
	screen.DescendantAdded:Connect(attach)
	local function status(text)
		local fn=C.GetUpdateEvent("studio_unlock")
		if fn then fn(text) end
	end
	local function unlock(key,score,threshold,colors)
		C.OnChange(key,function()
			local best=tonumber(book[score]) or 0
			if best<threshold then
				status(T("Пока закрыто","Locked").." · "..math.floor(best).." / "..threshold)
				return
			end
			for i,id in {"studio_canvas","studio_surface","studio_accent","studio_text"} do C.Set(id,"#"..colors[i]) end
			C.Set("paint_enabled",false)
			C.Set("theme_field",false)
			C.Set("color","#"..colors[3])
			C.Set("theme","Custom")
			status(T("Тема применена","Theme applied"))
		end)
	end
	unlock("fx_aurora","honey",1000000,{"031A25","103A47","40ECCD","E4FFFA"})
	unlock("fx_eclipse","tickets",5,{"160B20","37182D","FF9059","FFF1CA"})
end

const Config = require("@s/core/config")
const Prefs = require("@s/library/preferences")
const Motion = require("@s/library/motion")
const Utils = require("@s/library/utils")
const Services = require("@s/services")

return function(screen, main, panel, gradient)
	local reflection=require("@s/library/features/liquid").Reflection(panel)
	local sky = Instance.new("Frame")
	sky.Name = "NightSky"
	sky.BackgroundTransparency = 1
	sky.Interactable = false
	sky.ClipsDescendants = true
	sky.Position = UDim2.fromOffset(8,5)
	sky.Size = UDim2.new(1,-16,1,-10)
	sky.Parent = panel
	local stars = {}
	for i=1,28 do
		local star = Instance.new("Frame")
		star.BackgroundColor3 = if i%3==0 then Utils.Lilac else Utils.Ice
		star.BorderSizePixel = 0
		local d = if i%7==0 then 3 else 2
		star.Size = UDim2.fromOffset(d,d)
		Utils.AddCorner(star,2)
		star.Parent = sky
		stars[i] = star
	end
	local mist=Instance.new("ImageLabel")
	mist.Name="Nebula"
	mist.BackgroundTransparency=1
	mist.Image="rbxasset://textures/particles/smoke_main.dds"
	mist.ImageColor3=Utils.Lilac
	mist.ImageTransparency=0.76
	mist.AnchorPoint=Vector2.new(.5,.5)
	mist.Size=UDim2.fromScale(1.3,1.8)
	mist.Parent=sky
	local meteor=Instance.new("Frame")
	meteor.BorderSizePixel=0
	meteor.BackgroundColor3=Utils.Ice
	meteor.Size=UDim2.fromOffset(48,2)
	meteor.Rotation=-27
	meteor.Parent=sky
	local tail=Instance.new("UIGradient")
	tail.Transparency=NumberSequence.new(0.1,1)
	tail.Parent=meteor
	local elapsed, phase, connection = 0,0,nil
	local lastHour,nextCheck=nil,0
	local function paint()
		local hour=lastHour
		if not hour or phase>=nextCheck then
			hour=os.date("*t").hour
			nextCheck=phase+30
		end
		if hour~=lastHour then
			lastHour=hour
			local tint=if hour<6 or hour>=21 then "9DA8FF" elseif hour<10 then "FFC299" elseif hour<17 then "8CE6FF" else "E8A6E5"
			sky.BackgroundColor3=Color3.fromHex(tint)
			sky.BackgroundTransparency=.965
			for i,star in stars do
				star.BackgroundColor3=if i%3==0 then Utils.Lilac else Color3.fromHex(tint)
			end
		end
		reflection(phase)
		gradient.Rotation = 80 + 34*math.sin(phase*0.18)
		gradient.Offset = Vector2.new(math.sin(phase*0.19)*0.16,math.cos(phase*0.23)*0.12)
		if not sky.Visible then return end
		mist.Visible = Config.State.fx_space == true
		if mist.Visible then
			mist.Position=UDim2.fromScale(.5+.28*math.sin(phase*.19),.5+.2*math.cos(phase*.27))
			mist.Rotation=phase*3%360
		end
		local t=phase%6
		meteor.Visible=mist.Visible and t<1.6
		if meteor.Visible then meteor.Position=UDim2.fromScale(1.1-.78*t,.06+.5*t) end
		for i, star in stars do
			local x = (i*0.618 + phase*(0.003+0.001*(i%4)))%1
			local y = (i*i*0.187 + i*0.211 - phase*(if lastHour>=6 and lastHour<17 then 0.016 else 0.009))%1
			star.Position = UDim2.fromScale(x,y)
			star.BackgroundTransparency = 0.66 + math.sin(phase*1.1 + i)*0.23
		end
	end
	local function stop()
		if connection then connection:Disconnect() connection=nil end
	end
	local function refresh()
		local cfg = Config.State
		local visible = main.Visible and screen.Enabled and panel.Visible
		sky.Visible = visible and (cfg.fx_space or Prefs.Extra.sky ~= false)
		paint()
		if not visible or (not sky.Visible and Prefs.Extra.finish~=4) or cfg.perf_light or cfg.perf_slow or cfg.perf_mode == "Ultra Low" or not Motion.Enabled() then
			stop()
			gradient.Rotation = 80
			gradient.Offset = Vector2.zero
			return
		end
		if connection then return end
		connection = Services.RunService.Heartbeat:Connect(function(dt)
			elapsed += dt
			if elapsed < 0.05 then return end
			phase += math.min(0.1, elapsed)*(Config.State.fx_speed or 100)/100
			elapsed = 0
			paint()
		end)
	end
	paint()
	main:GetPropertyChangedSignal("Visible"):Connect(refresh)
	panel:GetPropertyChangedSignal("Visible"):Connect(refresh)
	screen:GetPropertyChangedSignal("Enabled"):Connect(refresh)
	for _, id in {"fx_space","reduce_motion","perf_light","perf_slow","perf_mode"} do
		sky.Destroying:Once(Config.Subscribe(id,refresh))
	end
	local listener = Services.GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(refresh)
	sky.Destroying:Once(function() stop() listener:Disconnect() end)
	refresh()
	return refresh
end
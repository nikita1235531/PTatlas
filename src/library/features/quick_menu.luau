const Config = require("@s/core/config")
const Prefs = require("@s/library/preferences")
const Motion = require("@s/library/motion")
const Scale = require("@s/library/features/scale")
const U = require("@s/library/utils")

return function(screen, shell, home, search)
	local veil = Instance.new("Frame")
	veil.Name = "QuickMenu"
	veil.BackgroundTransparency = 1
	veil.Size = UDim2.fromScale(1,1)
	veil.ZIndex = 95
	veil.Visible = false
	veil.Parent = screen

	local shade = Instance.new("TextButton")
	shade.Text = ""
	shade.AutoButtonColor = false
	shade.Modal = true
	shade.BackgroundColor3 = Color3.fromHex("060912")
	shade.BackgroundTransparency = 0.34
	shade.Size = UDim2.fromScale(1,1)
	shade.BorderSizePixel = 0
	shade.ZIndex = 95
	shade.Parent = veil

	local wheel = Instance.new("Frame")
	wheel.Name = "Wheel"
	wheel.BorderSizePixel = 0
	wheel.AnchorPoint = Vector2.new(0.5,0.5)
	wheel.Position = UDim2.fromScale(0.5,0.5)
	wheel.Size = UDim2.fromOffset(312,312)
	wheel.BackgroundColor3 = U.BackgroundColor
	wheel.BackgroundTransparency = 0.12
	wheel.ZIndex = 96
	U.AddCorner(wheel,156)
	U.AddBorder(wheel,U.Line)
	wheel.Parent = veil
	local scale = Instance.new("UIScale",wheel)
	Scale.Bind(wheel,screen,function()
		scale.Scale = Scale.Fit(screen.AbsoluteSize,Vector2.new(320,320))
	end)

	local function close()
		if not veil.Visible then return false end
		veil.Visible=false
		return true
	end
	shade.Activated:Connect(close)
	local widgets, toggle
	widgets = require("@s/library/features/widgets")(screen,function() toggle() end)
	local function edit()
		close()
		shell.Appearance.Close()
		widgets.Edit()
	end
	local function action(x,y,w,h,invoke)
		local b = Instance.new("TextButton")
		b.AnchorPoint = Vector2.new(0.5,0.5)
		b.Position = UDim2.new(0.5,x,0.5,y)
		b.Size = UDim2.fromOffset(w,h)
		b.ZIndex = 97
		b.BorderSizePixel = 0
		b.BackgroundColor3 = U.ObjectColor
		b.TextColor3 = U.Text
		b.TextSize = 13
		b.Font = Enum.Font.BuilderSansBold
		b.Text = ""
		U.AddCorner(b,math.floor(h/2))
		Motion.Button(b)
		b.Activated:Connect(function()
			close()
			invoke()
		end)
		b.Parent = wheel
		return b
	end
	local center = action(0,0,74,74,function() end)
	center.BackgroundColor3 = U.ObjectLightColor
	center.Text = "×"
	center.TextSize = 28
	local buttons = {}
	for i, entry in {
		{"▶",function() Config.Set("autofarm",not Config.State.autofarm) end},
		{"⌂",function() shell.Open() home() end},
		{"✦",function() shell.Open() shell.Appearance.Toggle() end},
		{"▦",edit},
		{"◉",widgets.ToggleIsland},
		{"⌕",function() shell.Open() search() end},
	} do
		local angle = (i-1)*math.pi/3
		local b = action(math.round(math.sin(angle)*109),-math.round(math.cos(angle)*109),96,61,entry[2])
		local icon = Instance.new("TextLabel")
		icon.Text = entry[1]
		icon.TextColor3 = U.Ice
		icon.TextSize = 19
		icon.Font = Enum.Font.BuilderSansBold
		icon.BackgroundTransparency = 1
		icon.Size = UDim2.new(1,0,0,24)
		icon.Position = UDim2.fromOffset(0,7)
		icon.ZIndex = 98
		icon.Parent = b
		local label = icon:Clone()
		label.Position = UDim2.fromOffset(0,30)
		label.TextColor3 = U.Text
		label.TextSize = 12
		label.Parent = b
		buttons[i] = {b,icon,label,b.Position}
	end
	toggle = function()
		if close() then return end
		widgets.Finish()
		shell.Appearance.Close()
		local active = Config.State.autofarm
		local titles = {if active then "Stop" else "Start","Home",if Prefs.English() then "Style" else "Стиль",
			if Prefs.English() then "HUD editor" else "Редактор HUD","Island","Search"}
		veil.Visible=true
		for i, parts in buttons do
			local b, icon, label, pos = table.unpack(parts)
			label.Text = Prefs.Text(titles[i])
			if i==1 then
				icon.Text = if active then "■" else "▶"
				icon.TextColor3 = if active then Color3.fromHex("FFA6BA") else Color3.fromHex("81F7CD")
			elseif i==5 then
				icon.Text = if widgets.IslandVisible() then "◉" else "○"
			end
			if Motion.Enabled() and not Config.State.perf_light then
				b.Position = UDim2.fromScale(0.5,0.5)
				Motion.Play(b,Motion.Enter,{Position=pos})
			else b.Position=pos end
		end
	end
	shell.Badge.Activated:Connect(toggle)
	shell.Appearance.Connect(toggle,edit)
	return {Toggle=toggle, Close=close, Widgets=widgets, IsOpen=function() return veil.Visible end}
end
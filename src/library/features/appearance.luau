-- Local display options never enter farming profiles.
const Prefs = require("@s/library/preferences")
const Config = require("@s/core/config")
const Utils = require("@s/library/utils")
const Motion = require("@s/library/motion")
const extra = Prefs.Extra

const presets = {
	{"Standard", "Nova", "6F77FF"}, {"Iris", "Iris", "C78DFF"},
	{"Lagoon", "Lagoon", "5BE4CE"}, {"Blue", "Blue", "61C5FF"},
	{"Red", "Red", "FF7289"}, {"Gummy", "Gummy", "F2B1DF"},
	{"Ultra Black", "Onyx", "ACB2BE"}, {"Custom", "Custom", "A6A1FF"},
}

return function(main: Frame, apply: () -> ())
	const cfg = Config.State
	const veil = Instance.new("Frame")
	veil.Name = "Appearance"
	const outside = Instance.new("TextButton")
	outside.Text = ""
	outside.BackgroundTransparency = 1
	outside.Size = UDim2.fromScale(1,1)
	outside.ZIndex = 40
	outside.Parent = veil
	veil.BackgroundColor3 = Color3.fromHex("060914")
	veil.BackgroundTransparency = 0.68
	veil.Visible = false
	veil.BorderSizePixel = 0
	veil.Size = UDim2.fromScale(1,1)
	veil.ZIndex = 40
	Utils.AddCorner(veil, 16)
	veil.Parent = main

	const panel = Instance.new("Frame")
	panel.Name = "StylePanel"
	panel.Active = true
	panel.AnchorPoint = Vector2.new(1,0)
	panel.Size = UDim2.fromOffset(292, 370)
	panel.BackgroundColor3 = Utils.ModalBackgroundColor
	panel.BorderSizePixel = 0
	panel.ZIndex = 41
	Utils.AddCorner(panel, 15)
	Utils.AddBorder(panel, Utils.Line)
	panel.Parent = veil

	const function label(parent, text, x, y, w, h, size)
		const node = Instance.new("TextLabel")
		node.BackgroundTransparency = 1
		node.Font = Enum.Font.BuilderSansBold
		node.TextColor3 = Utils.Text
		node.TextSize = size
		node.TextXAlignment = Enum.TextXAlignment.Left
		node.Position = UDim2.fromOffset(x, y)
		node.Size = UDim2.fromOffset(w, h)
		node.TextTruncate = Enum.TextTruncate.AtEnd
		node.Text = text
		node.ZIndex = 43
		node.Parent = parent
		return node
	end
	const function button(parent, text, x, y, w, h, fn)
		const b = Instance.new("TextButton")
		b.Name = text
		b.BackgroundColor3 = Utils.ObjectColor
		b.BorderSizePixel = 0
		b.Text = text
		b.TextSize = 12
		b.TextColor3 = Utils.Text
		b.Font = Enum.Font.BuilderSansBold
		b.Size = UDim2.fromOffset(w,h)
		b.Position = UDim2.fromOffset(x,y)
		b.ZIndex = 43
		Utils.AddCorner(b,8)
		Motion.Button(b)
		b.Activated:Connect(fn)
		b.Parent = parent
		return b
	end

	const function close()
		local wasOpen = veil.Visible
		veil.Visible = false
		return wasOpen
	end
	outside.Activated:Connect(close)
	const heading = label(panel,"",16,0,180,44,17)
	const key = label(panel,"F6",218,0,24,44,11)
	key.TextColor3 = Utils.Muted
	button(panel,"×",248,8,30,28,close).TextSize = 19

	const body = Instance.new("ScrollingFrame")
	body.Name = "StyleOptions"
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.Position = UDim2.fromOffset(0,44)
	body.Size = UDim2.new(1,0,1,-52)
	body.CanvasSize = UDim2.fromOffset(0,390)
	body.ScrollBarThickness = 2
	body.ScrollBarImageColor3 = Utils.Muted
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.ZIndex = 42
	body.Parent = panel

	const scheme = label(body,"",16,0,260,18,11)
	scheme.TextColor3 = Utils.Muted
	const opacity = label(body,"",16,125,260,18,11)
	opacity.TextColor3 = Utils.Muted
	const choices, layers, rows = {}, {}, {}
	const function style(b, selected)
		b.BackgroundColor3 = if selected then Color3.fromHex("39457A") else Utils.ObjectColor
		b.TextColor3 = if selected then Utils.Ice else Utils.Text
	end
	local redraw
	const function update()
		apply()
		redraw()
		Prefs.Save()
	end

	Config.OnChange("studio_redraw",update)
	for i, entry in presets do
		const name = entry[1]
		const b = button(body,entry[2],16+(i-1)%4*66,24+math.floor((i-1)/4)*50,61,44,function()
			Config.Set("theme_field",false)
			Config.Set("theme",name)
		end)
		b.TextYAlignment = Enum.TextYAlignment.Bottom
		b.TextSize = 11
		Utils.AddPadding(b, {Bottom = 5})
		const swatch = Instance.new("Frame")
		swatch.Name = "PaletteSwatch"
		swatch.Size = UDim2.fromOffset(43,13)
		swatch.Position = UDim2.fromOffset(9,7)
		swatch.BackgroundColor3 = Color3.fromHex(entry[3])
		swatch.BorderSizePixel = 0
		swatch.ZIndex = 44
		Utils.AddCorner(swatch,5)
		const shine = Instance.new("UIGradient")
		shine.Color = ColorSequence.new(Color3.fromHex("8085B0"),Color3.new(1,1,1))
		shine.Parent = swatch
		swatch.Parent = b
		const check = label(swatch,"✓",0,0,43,13,11)
		check.TextXAlignment = Enum.TextXAlignment.Center
		check.TextColor3 = Color3.fromHex("0C1229")
		check.ZIndex = 45
		choices[name] = {b,swatch,check}
	end
	for i, name in {"Solid","Soft","Glass","Liquid Glass"} do
		layers[i] = button(body,name,16+(i-1)*66,148,62,28,function()
			extra.finish = i
			update()
		end)
	end
	for i, id in {"rail","farm_hud","reduce_motion","sky"} do
		const b = button(body,id,16,184+(i-1)*34,260,30,function()
			if id == "sky" then
				extra.sky = not (cfg.fx_space or extra.sky ~= false)
				if not extra.sky and cfg.fx_space then Config.Set("fx_space",false) end
				update()
			elseif id == "rail" then
				extra.rail = extra.rail ~= true
				update()
			else
				Config.Set(id,not cfg[id])
			end
		end)
		b.Text = ""
		const title = label(b,"",11,0,194,30,12)
		const status = label(b,"",204,0,44,30,12)
		status.TextXAlignment = Enum.TextXAlignment.Right
		title.ZIndex, status.ZIndex = 44,44
		rows[i] = {title,status}
	end
	local openQuick, openEditor
	const quick = button(body,"Quick",16,322,127,28,function()
		if openQuick then close() openQuick() end
	end)
	const editor = button(body,"Editor",149,322,127,28,function()
		if openEditor then close() openEditor() end
	end)
	const reset = button(body,"Reset",16,356,260,28,function()
		extra.sky = true
		extra.finish, extra.rail = 2,false
		Config.Set("theme_field",false)
		Config.Set("theme","Standard")
		update()
	end)

	redraw = function()
		const en = Prefs.English()
		heading.Text = if en then "Appearance" else "Оформление"
		scheme.Text = if cfg.theme_field then (if en then "THEME  ·  BY FIELD" else "ТЕМА  ·  ПО ЦВЕТУ ПОЛЯ") else (if en then "THEME" else "ТЕМА")
		opacity.Text = if extra.finish==4 then "LIQUID GLASS" elseif en then "WINDOW" else "ФОН ОКНА"
		for name, pair in choices do
			const selected = not cfg.theme_field and cfg.theme == name
			style(pair[1],selected)
			pair[3].Visible = selected
		end
		const ok, color = pcall(Color3.fromHex,cfg.color)
		choices.Custom[2].BackgroundColor3 = if ok then color else Utils.OriginalColor
		const captions = if en then {"Solid","Soft","Glass","Liquid"} else {"Плотный","Мягкий","Стекло","Liquid"}
		for i, b in layers do
			const selected = i == (if extra.finish == 1 or extra.finish == 3 or extra.finish == 4 then extra.finish else 2)
			b.TextSize=11
			b.Text = captions[i]
			b.BackgroundTransparency = if selected then 0 else .28
			style(b,selected)
		end
		const names = if en then {"Compact sidebar","Farm HUD","Animations","Live background"} else {"Компактное меню","HUD фарма","Анимации","Живой фон"}
		const flags = {extra.rail == true,cfg.farm_hud == true,cfg.reduce_motion ~= true,cfg.fx_space or extra.sky ~= false}
		for i, pair in rows do
			pair[1].Text = names[i]
			pair[2].Text = Prefs.Text(if flags[i] then "On" else "Off")
			pair[2].TextColor3 = if flags[i] then Utils.Ice else Utils.Muted
		end
		quick.Text = if en then "Quick menu  F4" else "Быстрое меню  F4"
		editor.Text = if en then "HUD editor" else "Редактор HUD"
		reset.Text = if en then "Reset theme and layout" else "Сбросить тему и вид меню"
	end
	Prefs.Watch(veil,redraw)
	for _, id in {"theme","theme_field","color","farm_hud","reduce_motion"} do
		veil.Destroying:Once(Config.Subscribe(id,redraw))
	end
	const function resize(size)
		panel.Size = UDim2.fromOffset(math.min(292,size.X-20),math.min(442,size.Y-54))
	end
	const function toggle()
		if close() then return end
		redraw()
		veil.Visible = true
		panel.Position = UDim2.new(1,-10,0,36)
		Motion.Play(panel,Motion.Enter,{Position=UDim2.new(1,-10,0,44)})
	end
	return {Toggle=toggle, Close=close, Resize=resize, Connect=function(menu, edit)
		openQuick, openEditor = menu, edit
	end}
end
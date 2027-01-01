const Config = require("@s/core/config")
const Prefs = require("@s/library/preferences")
const CreatePill = require("@s/library/elements/pill")
const Motion = require("@s/library/motion")
const CreateLogo = require("@s/library/elements/logo")
const Services = require("@s/services")
const Utils = require("@s/library/utils")
const SetupWindow = require("@s/library/elements/window")
const CreateBarButton = require("@s/library/elements/button_bar")

const HEADER = 50
const SIDEBAR = 154
const RAIL = 58

const function label(parent: Instance, text: string, size: number, x: number)
	const item = Instance.new("TextLabel")
	item.Text = text
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.BuilderSansBold
	item.TextSize = size
	item.TextColor3 = Color3.fromRGB(243, 243, 243)
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Position = UDim2.fromOffset(x, 0)
	item.Size = UDim2.new(1, -x, 1, 0)
	item.Parent = parent
	return item
end

return function(main: Frame, screen: ScreenGui, title: string, on_layout: (Vector2, number) -> ())
	const panel = Instance.new("Frame")
	panel.BackgroundColor3 = Color3.new(1,1,1)
	const glass = Instance.new("UIGradient")
	glass.Rotation = 80
	glass.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromHex("25234C")),
		ColorSequenceKeypoint.new(0.54, Color3.fromHex("111729")),
		ColorSequenceKeypoint.new(1, Color3.fromHex("12293B")),
	})
	glass.Transparency = NumberSequence.new(0.02, 0.01)
	glass.Parent = panel
	panel.BorderSizePixel = 0
	Utils.AddCorner(panel, 14)
	Utils.AddBorder(panel, Color3.fromHex("2D334A"))
	panel.Parent = main
	const refreshSky = require("@s/library/features/sky")(screen,main,panel,glass)

	const content = Instance.new("Frame")
	content.Name = "Viewport"
	content.ClipsDescendants = true
	content.BackgroundTransparency = 1
	content.Parent = panel

	const stage = Instance.new("Frame")
	stage.Name = "Content"
	stage.Size = UDim2.fromScale(1, 1)
	stage.BackgroundTransparency = 1
	stage.Parent = content

	const tabs = Instance.new("ScrollingFrame")
	tabs.Name = "Sidebar"
	tabs.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabs.BackgroundTransparency = 1
	tabs.BorderSizePixel = 0
	tabs.CanvasSize = UDim2.new()
	tabs.ScrollBarThickness = 0
	tabs.ScrollingDirection = Enum.ScrollingDirection.Y
	tabs.Position = UDim2.fromOffset(8, HEADER + 39)
	Utils.AddPadding(tabs, { Bottom = 8 })
	Utils.AddListLayout(tabs, 2)
	tabs.Parent = main

	const search = CreateBarButton(main, "", UDim2.fromOffset(8, HEADER))
	search.Name = "Search"
	search.BackgroundTransparency = 0
	search.ClipsDescendants = true
	const lens = Instance.new("Frame")
	lens.BackgroundTransparency = 1
	lens.Size = UDim2.fromOffset(9, 9)
	lens.Position = UDim2.fromOffset(11, 9)
	Utils.AddCorner(lens, 6)
	Utils.AddBorder(lens, Utils.Muted)
	lens.Parent = search
	const handle = Instance.new("Frame")
	handle.BorderSizePixel = 0
	handle.BackgroundColor3 = Utils.Muted
	handle.Size = UDim2.fromOffset(6, 1)
	handle.Position = UDim2.fromOffset(7, 9)
	handle.Rotation = 45
	handle.Parent = lens
	const prompt = label(search, "Поиск", 12, 29)
	Prefs.Bind(prompt, "Search")
	prompt.Font = Enum.Font.BuilderSansMedium
	prompt.TextColor3 = Utils.Muted
	const hint = label(search, "Ctrl K", 10, 0)
	hint.TextXAlignment = Enum.TextXAlignment.Center
	hint.TextColor3 = Utils.Muted
	hint.BackgroundColor3 = Utils.FolderColor
	hint.BackgroundTransparency = 0
	hint.Position = UDim2.new(1, -47, 0, 7)
	hint.Size = UDim2.fromOffset(40, 16)
	Utils.AddCorner(hint, 5)

	local collapsed = false
	local function opacity()
		return if Prefs.Extra.finish == 4 then 0.39 elseif Prefs.Extra.finish == 3 then 0.46 elseif Prefs.Extra.finish == 1 then 0 else 0.09
	end
	local free = true
	local compact: boolean? = nil
	local layout: (Vector2) -> ()
	local refresh_cursor: () -> ()
	const window = SetupWindow(main, title, screen, Prefs.WindowSize(), Vector2.new(320, 240), {
		HeaderHeight = HEADER,
		CompactWidth = 278,
		Opacity = opacity,
		OnResizeEnd = Prefs.SetWindowSize,
		OnSizeChanged = function(size)
			layout(size)
		end,
		OnCollapsed = function(value)
			collapsed = value
			if not value then
				free = true
				Motion.Reveal(stage)
			end
			refresh_cursor()
		end,
	})
	main.Position = Utils.CenteredPosition(screen.AbsoluteSize, window.GetPhysicalSize())
	const bar = window.Bar
	bar.BackgroundTransparency = 1
	bar.ImageButton.Size = UDim2.fromOffset(14, 14)
	bar.ImageButton.Position = UDim2.new(1, -32, 0, 19)
	bar.ImageButton.ImageTransparency = 0.4
	-- Keep the full silhouette and its outline inside the clipped header at all scales.
	const badge = Instance.new("TextButton")
	badge.Text = ""
	badge.AutoButtonColor = false
	badge.Name = "NovaBadge"
	badge.BackgroundColor3 = Utils.ObjectColor
	badge.BorderSizePixel = 0
	badge.Size = UDim2.fromOffset(36,36)
	badge.Position = UDim2.fromOffset(7,7)
	Utils.AddCorner(badge,11)
	const rim = Utils.AddBorder(badge,Utils.Ice)
	rim.Transparency = 0.72
	badge.Parent = bar
	const mark = CreateLogo(badge,32)
	mark.Position = UDim2.fromOffset(2,2)
	badge.MouseEnter:Connect(function()
		Motion.Play(rim, Motion.Enter, { Transparency = 0.2 })
	end)
	badge.MouseLeave:Connect(function()
		Motion.Play(rim, Motion.Enter, { Transparency = 0.72 })
	end)
	const brand = bar.TextLabel
	brand.Size = UDim2.fromOffset(SIDEBAR - 50, HEADER)
	brand.TextSize = 14
	brand.Position = UDim2.fromOffset(47, 0)
	brand.TextTruncate = Enum.TextTruncate.AtEnd
	if require("@s/checks/key_policy").Expires then
		brand.Position = UDim2.fromOffset(47, 6)
		brand.Size = UDim2.fromOffset(SIDEBAR - 50, 20)
		const timer = label(brand, "", 11, 0)
		timer.Name = "UniverseKeyCountdown"
		timer.Position = UDim2.fromOffset(0, 20)
		timer.Size = UDim2.fromOffset(SIDEBAR - 50, 15)
		timer.TextColor3 = Utils.Ice
		timer.TextTruncate = Enum.TextTruncate.AtEnd
		require("@s/library/elements/bluestacks")(brand, timer)
	end
	const heading = label(bar, "", 17, 0)
	heading.Size = UDim2.fromOffset(110, HEADER)
	heading.TextTruncate = Enum.TextTruncate.AtEnd

	const nav = Instance.new("Frame")
	nav.Name = "Navigation"
	nav.BackgroundTransparency = 1
	nav.Parent = main
	nav.ClipsDescendants = true
	local has_nav = false
	local currentPage = ""
	const language = CreateBarButton(bar, "", UDim2.new(1, -163, 0, 13))
	language.Size = UDim2.fromOffset(36, 24)
	language.TextSize = 11
	language.TextColor3 = Utils.Ice
	language.Activated:Connect(Prefs.ToggleLanguage)

	const style = CreateBarButton(bar, "", UDim2.new(1, -245, 0, 13))
	style.Name = "Style"
	style.TextSize = 11
	style.TextColor3 = Utils.Lilac
	const appearance = require("@s/library/features/appearance")(main, function()
		require("@s/library/features/liquid").Refresh()
		refreshSky()
		layout(window.GetExpandedSize())
	end)
	style.Activated:Connect(appearance.Toggle)

	const mini = CreatePill(bar)
	-- A sibling of the draggable bar keeps a tap from expanding the window.
	const toggle = require("@s/library/elements/farm_toggle")(main)
	toggle.Position = UDim2.new(1,-8,0,HEADER/2)
	toggle.Visible = false
	-- Roblox releases the cursor for a visible modal GuiButton without
	-- changing MouseBehavior, which the camera and Shift Lock still own.
	const cursor = CreateBarButton(bar, "", UDim2.new(1, -121, 0, 13))
	cursor.Name = "Cursor"
	cursor.Size = UDim2.fromOffset(78, 24)
	cursor.TextSize = 11
	cursor.Visible = Services.UserInputService.MouseEnabled
	refresh_cursor = function()
		bar.Size = if collapsed then UDim2.new(1, 0, 0, HEADER) else UDim2.fromOffset(window.GetExpandedSize().X, HEADER)
		const active = main.Visible and screen.Enabled and not collapsed
		cursor.Modal = active and free and Services.UserInputService.MouseEnabled
		cursor.Text = Prefs.Text(if free then "Cursor F8" else "Camera F8")
		mini.Visible = collapsed
		toggle.Visible = collapsed
		badge.Visible = not collapsed
		bar.ImageButton.Visible = not collapsed
		heading.Visible = not collapsed
		language.Visible = not collapsed
		style.Visible = not collapsed
		if collapsed or not active then appearance.Close() end
		brand.Visible = not compact and not collapsed
		panel.Visible = not collapsed
		cursor.TextColor3 = if free then Utils.Ice else Utils.Muted
		cursor.Visible = Services.UserInputService.MouseEnabled and not collapsed
		nav.Visible = has_nav and not collapsed
		content.Visible = not collapsed
		tabs.Visible = not collapsed
		search.Visible = not collapsed
	end
	const function toggle_cursor()
		if main.Visible and not collapsed and cursor.Visible then
			free = not free
			refresh_cursor()
		end
	end
	Prefs.Watch(bar, function()
		language.Text = if Prefs.English() then "RU" else "EN"
		heading.Text = Prefs.Text(currentPage)
		refresh_cursor()
	end)
	cursor.Activated:Connect(toggle_cursor)
	const function present()
		if main.Visible and main.Parent and not collapsed then
			window.Present()
			Motion.Reveal(stage)
		end
	end
	main:GetPropertyChangedSignal("Visible"):Connect(function()
		if main.Visible then
			free = true
			present()
		end
		refresh_cursor()
	end)
	task.defer(present)
	screen:GetPropertyChangedSignal("Enabled"):Connect(refresh_cursor)
	refresh_cursor()

	const function arrange_header(size: Vector2)
		const width = if compact then RAIL else SIDEBAR
		const small = size.X - width < 360
		const reserved = if small then 201 else 245
		style.Size = UDim2.fromOffset(reserved - 169, 24)
		style.Position = UDim2.new(1, -reserved, 0, 13)
		style.Text = if small then "F6" elseif Prefs.English() then "Style  F6" else "Стиль  F6"
		appearance.Resize(size)
		heading.Size = UDim2.fromOffset(math.clamp(size.X - width - reserved - 18, 0, 110), HEADER)
		const stacked = has_nav and size.X - width < 620
		const offset = if stacked then 34 else 0
		nav.Position = if stacked then UDim2.fromOffset(width + 12, HEADER) else UDim2.fromOffset(width + 125, 12)
		nav.Size = UDim2.fromOffset(math.max(0, size.X - width - (if stacked then 26 else 378)), 26)
		nav.Visible = has_nav and not collapsed
		content.Position = UDim2.fromOffset(8, HEADER - 6 + offset)
		content.Size = UDim2.new(1, -16, 1, -HEADER + 2 - offset)
	end

	layout = function(size)
		-- These fields have no profile defaults. Keep the displayed values in
		-- sync without firing a second resize or writing on every drag step.
		Config.Set("window_width", size.X, true)
		Config.Set("window_height", size.Y, true)
		const narrow = size.X < 540 or Prefs.Extra.rail == true
		if not collapsed then main.BackgroundTransparency = opacity() end
		panel.BackgroundTransparency = if Prefs.Extra.finish == 4 then 0.37 elseif Prefs.Extra.finish == 3 then 0.56 elseif Prefs.Extra.finish == 1 then 0 else 0.06
		-- Keep the expanded layout stable while the outer window animates.
		const width = if narrow then RAIL else SIDEBAR
		if not collapsed then bar.Size = UDim2.fromOffset(size.X, HEADER) end
		panel.Size = UDim2.fromOffset(size.X - width - 6, size.Y - 12)
		const inset = if narrow then (RAIL - 34) / 2 else 8
		tabs.Size = UDim2.fromOffset(width - 2*inset, size.Y - HEADER - 45)
		if compact ~= narrow then
			compact = narrow
			panel.Position = UDim2.fromOffset(width, 6)
			badge.Position = UDim2.fromOffset(if narrow then (RAIL-36)/2 else 7,7)
			tabs.Position = UDim2.fromOffset(inset,HEADER+39)
			search.Position = UDim2.fromOffset(inset,HEADER)
			search.Size = UDim2.fromOffset(width - 2*inset, 30)
			brand.Visible = not narrow and not collapsed
			prompt.Visible = not narrow
			hint.Visible = not narrow
			heading.Position = UDim2.fromOffset(width + 14, 2)
			for _, child in tabs:GetChildren() do
				if child:IsA("TextLabel") then
					child.Visible = not narrow
				end
			end
		end
		arrange_header(size)
		on_layout(size, width)
	end
	Prefs.Watch(style, function() arrange_header(window.GetExpandedSize()) end)
	layout(window.GetExpandedSize())
	const function fit_preferred_size()
		const size = Prefs.WindowSize()
		window.SetSize(size.X, size.Y)
	end

	const function change_dimension(axis: string, value: Config.ConfigValue?)
		const size = window.GetExpandedSize()
		if type(value) ~= "number" or value <= 0 or value >= math.huge or value ~= value then
			layout(size)
			return
		end
		const fit = if axis == "width" then window.SetSize(value, size.Y) else window.SetSize(size.X, value)
		Prefs.SetWindowSize(fit)
	end
	Config.OnChange("window_width", function(value)
		change_dimension("width", value)
	end)
	Config.OnChange("window_height", function(value)
		change_dimension("height", value)
	end)
	Config.OnChange("reset_window_size", function()
		Prefs.SetWindowSize(nil)
		fit_preferred_size()
		main.Position = Utils.CenteredPosition(screen.AbsoluteSize, window.GetPhysicalSize())
	end)

	return {
		Tabs = tabs,
		Content = stage,
		Navigation = nav,
		Search = search,
		Cursor = cursor,
		Appearance = appearance,
		Badge = badge,
		SetSection = function(name: string, navigation: boolean)
			appearance.Close()
			if currentPage ~= name then
				currentPage = name
				heading.Text = Prefs.Text(name)
				if Motion.Enabled() then
					heading.TextTransparency = 0.6
					Motion.Play(heading, Utils.Tween16, { TextTransparency = 0 })
					Motion.Reveal(stage)
				end
				Motion.Play(search, Utils.Tween16, {
					BackgroundColor3 = if name == "Search" then Utils.ObjectLightColor else Utils.ObjectColor,
				})
			end
			has_nav = navigation
			arrange_header(window.GetExpandedSize())
		end,
		SetTitle = function(value: string?)
			brand.Text = if value and value:match("%S") then value else title
		end,
		ToggleCursor = toggle_cursor,
		CameraMode = function()
			if free and cursor.Modal then
				free = false
				refresh_cursor()
			end
		end,
		ToggleMenu = function()
			if collapsed then
				main.Visible = true
				window.SetCollapsed(false)
			else
				main.Visible = not main.Visible
			end
		end,
		ToggleMini = function()
			main.Visible = true
			window.SetCollapsed(not collapsed)
		end,
		Open = function()
			main.Visible = true
			window.SetCollapsed(false)
			free = true
			refresh_cursor()
		end,
	}
end

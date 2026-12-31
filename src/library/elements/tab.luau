const Prefs = require("@s/library/preferences")
const Types = require("@s/types")
const State = require("@s/state")
const Motion = require("@s/library/motion")

const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
const AddListLayout = Utils.AddListLayout

const NAV_HEIGHT = 26
const PAGE_GUTTER = 6

export type NavGroup = {
	Button: TextButton,
	Folders: { Types.Folder2 },
}

export type TabButtonInstance = TextButton & {
	read UICorner: UICorner,
	read ImageLabel: ImageLabel,
	read TextLabel: TextLabel,
}

export type TabPageInstance = ScrollingFrame & {
	read UIPadding: UIPadding,
	read Frame: Frame & {
		read UIListLayout: UIListLayout,
	},
}

local tab_btn_instance: TabButtonInstance?
local tab_page_instance: TabPageInstance?

local nav_row_instance: ScrollingFrame?
local nav_button_instance: TextButton?

const function clone_tab_button()
	if tab_btn_instance then
		return tab_btn_instance:Clone()
	end

	const button = Instance.new("TextButton") :: TabButtonInstance
	button.AutoButtonColor = false
	button.BackgroundColor3 = Color3.fromHex("454D95")
	button.BackgroundTransparency = 1
	button.BorderSizePixel = 0
	button.Text = ""
	button.ClipsDescendants = true
	button.Size = UDim2.new(1, 0, 0, 31)
	AddCorner(button, 8)

	const icon = Instance.new("ImageLabel")
	icon.BackgroundTransparency = 1
	icon.Position = UDim2.fromOffset(9, 8)
	icon.Size = UDim2.fromOffset(16, 16)
	icon.Parent = button

	const title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.BuilderSansMedium
	title.TextColor3 = Utils.Muted
	icon.ImageColor3 = Utils.Muted
	title.TextSize = 13
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.fromOffset(34, 0)
	title.Size = UDim2.new(1, -43, 0, 31)
	title.TextTruncate = Enum.TextTruncate.AtEnd
	title.Parent = button

	tab_btn_instance = button
	return button:Clone()
end

const function clone_tab_page()
	if tab_page_instance then
		return tab_page_instance:Clone()
	end

	const tab = Instance.new("ScrollingFrame") :: TabPageInstance
	tab.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tab.BackgroundTransparency = 1
	tab.BorderSizePixel = 0
	tab.CanvasSize = UDim2.new()
	tab.ScrollBarThickness = 2
	tab.ScrollBarImageTransparency = 0.6
	tab.ScrollBarImageColor3 = Utils.Muted
	tab.ScrollingDirection = Enum.ScrollingDirection.Y
	tab.VerticalScrollBarInset = Enum.ScrollBarInset.None
	tab.Size = UDim2.fromScale(1, 1)
	AddPadding(tab, { Bottom = 12, Top = 5 })

	const box = Instance.new("Frame")
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 0
	-- ScrollingFrame padding can shift a full-width child past the scrollbar.
	box.Position = UDim2.fromOffset(PAGE_GUTTER, 0)
	box.Size = UDim2.new(1, -2 * PAGE_GUTTER, 0, 0)
	box.AutomaticSize = Enum.AutomaticSize.Y
	AddListLayout(box, 10)
	box.Parent = tab

	tab_page_instance = tab
	return tab:Clone()
end

const function clone_nav_row(): ScrollingFrame
	if nav_row_instance then
		return nav_row_instance:Clone()
	end

	const row = Instance.new("ScrollingFrame")
	row.ScrollingDirection = Enum.ScrollingDirection.X
	row.ScrollBarThickness = 0
	row.AutomaticCanvasSize = Enum.AutomaticSize.X
	row.CanvasSize = UDim2.new()
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.ClipsDescendants = true
	row.Size = UDim2.fromScale(1, 1)
	row.Visible = false
	AddListLayout(row, 4).FillDirection = Enum.FillDirection.Horizontal

	nav_row_instance = row
	return row:Clone()
end

const function clone_nav_button(): TextButton
	if nav_button_instance then
		return nav_button_instance:Clone()
	end

	const button = Instance.new("TextButton")
	button.AutoButtonColor = false
	button.AutomaticSize = Enum.AutomaticSize.X
	button.BackgroundColor3 = Utils.FolderColor
	button.BorderSizePixel = 0
	button.Font = Enum.Font.BuilderSansMedium
	button.TextColor3 = Utils.Muted
	button.TextSize = 12
	button.Size = UDim2.fromOffset(0, NAV_HEIGHT)
	AddCorner(button, 8)
	AddPadding(button, { Left = 10, Right = 10 })

	nav_button_instance = button
	return button:Clone()
end

const function tween_button(target: TextButton, transparency: number)
	-- Search has no sidebar button
	if not target.Parent then
		return
	end

	Motion.Play(target, Utils.Tween16, {
		BackgroundTransparency = transparency,
	})
end

const function set_page_visible(page: TabPageInstance, parent: Instance, visible: boolean)
	if visible then
		page.Parent = parent
		page.Visible = true
	else
		page.Visible = false
		page.Parent = nil
	end
end

return function(ui: Types.UI, title: string, icon: string?, use_right: boolean?, use_nav_bar: boolean?)
	const button = clone_tab_button()
	Prefs.Bind(button.TextLabel, title)
	if title == "Planters" then
		require("@s/library/features/field_icons").Sprout(button.ImageLabel)
	else
		button.ImageLabel.Image = icon or ""
	end
	if title == "Farming" or title == "Webhook" then
		const section = Instance.new("TextLabel")
		section.BackgroundTransparency = 1
		section.Size = UDim2.new(1, 0, 0, 21)
		section.Font = Enum.Font.BuilderSansMedium
		section.TextSize = 11
		section.TextXAlignment = Enum.TextXAlignment.Left
		section.TextColor3 = Color3.fromHex("8894B5")
		Prefs.Bind(section, if title == "Farming" then "   ACTIVITIES" else "   TOOLS")
		section.Visible = ui.TabButtons.Size.X.Offset > 40
		section.Parent = ui.TabButtons
	end
	const marker = Instance.new("Frame")
	marker.BorderSizePixel = 0
	marker.Name = "ActiveTab"
	marker.AnchorPoint = Vector2.new(0, 0.5)
	marker.Size = UDim2.fromOffset(3, 0)
	marker.Position = UDim2.new(0, 1, 0.5, 0)
	marker.BackgroundTransparency = 1
	marker.BackgroundColor3 = Utils.Ice
	AddCorner(marker, 2)
	marker.Parent = button
	button.Parent = ui.TabButtons

	const tabs = ui.Tabs
	const tab_num = #tabs + 1

	const row = if use_nav_bar then clone_nav_row() else nil

	if row then
		row.Parent = ui.Navigation
	end

	const folders: { Types.Folder2? } = {}
	const folder_groups: { [Types.Folder2]: NavGroup? } = {}
	const nav_groups: { NavGroup } = {}
	local selected_group: NavGroup?

	const left_page = clone_tab_page()
	left_page.Visible = false
	local right_page: TabPageInstance?

	if use_right then
		const page = clone_tab_page()
		page.Visible = false
		right_page = page
	end

	-- If pages dont have a parent they wont be destroyed
	ui.Main.Destroying:Once(function()
		left_page:Destroy()
		if right_page then
			right_page:Destroy()
		end
	end)

	button.MouseEnter:Connect(function()
		const sel = State.SelectedTab
		if not sel or sel.Index ~= tab_num then
			tween_button(button, 0.9)
		end
	end)

	button.MouseLeave:Connect(function()
		const sel = State.SelectedTab
		if not sel or sel.Index ~= tab_num then
			tween_button(button, 1)
		end
	end)

	const function SetLayout(desktop: boolean?)
		if not right_page then
			return
		end

		const use_columns = desktop == true
		left_page.Size = UDim2.fromScale(if use_columns then 0.5 else 1, 1)
		right_page.Position = UDim2.fromScale(0.5, 0)
		right_page.Size = UDim2.fromScale(0.5, 1)
		set_page_visible(right_page, ui.Content, left_page.Visible and use_columns)

		for _, folder in folders do
			folder.SetLayout(use_columns)
		end
	end

	const function reveal_group()
		if not row or not selected_group or not row.Visible then
			return
		end
		const active = selected_group.Button
		const x = active.AbsolutePosition.X - row.AbsolutePosition.X
		const over = x + active.AbsoluteSize.X - row.AbsoluteWindowSize.X
		if x < 0 or over > 0 then
			row.CanvasPosition = Vector2.new(math.max(0, row.CanvasPosition.X + (if x < 0 then x else over)), 0)
		end
	end

	const function style_group(group: NavGroup, hovered: boolean)
		const selected = selected_group == group
		Motion.Play(group.Button, Utils.Tween16, {
			BackgroundColor3 = if selected or hovered then Utils.ObjectLightColor else Utils.FolderColor,
			BackgroundTransparency = if hovered and not selected then 0.3 else 0,
			TextColor3 = if selected then Utils.Ice else Utils.Muted,
		})
	end

	const function select_group(group: NavGroup?)
		if selected_group == group then
			return
		end
		const previous = selected_group
		selected_group = group
		if left_page.Visible and previous and group then
			Motion.Reveal(ui.Content, true)
		end

		for _, grp in nav_groups do
			if grp == previous or grp == group then
				style_group(grp, false)
				for _, folder in grp.Folders do
					folder.SetFiltered(grp ~= group)
				end
			end
		end

		task.defer(reveal_group)
		left_page.CanvasPosition = Vector2.new()
		if right_page then
			right_page.CanvasPosition = Vector2.new()
		end
	end

	const function select_first_available()
		for _, group in nav_groups do
			if group.Button.Visible then
				select_group(group)
				return
			end
		end

		select_group(nil)
	end

	const function AddNavGroup(group_title: string, group_folders: { Types.Folder2 })
		const button = clone_nav_button()
		Prefs.Bind(button, group_title)
		button.Parent = row

		const group: NavGroup = { Button = button, Folders = group_folders }
		table.insert(nav_groups, group)

		button.MouseEnter:Connect(function()
			style_group(group, true)
		end)
		button.MouseLeave:Connect(function()
			style_group(group, false)
		end)

		const function refresh_group()
			local available = false
			for _, folder in group_folders do
				if not folder.IsHidden() then
					available = true
					break
				end
			end

			button.Visible = available
			if (not available and selected_group == group) or (available and not selected_group) then
				select_first_available()
			end
		end

		for _, folder in group_folders do
			folder_groups[folder] = group
			folder.SetFiltered(true)
			folder.OnAvailabilityChanged(refresh_group)
		end
		refresh_group()

		button.Activated:Connect(function()
			select_group(group)
		end)
	end

	const function SelectGroup(folder: Types.Folder2)
		const group = folder_groups[folder]

		if group and not folder.IsHidden() then
			select_group(group)
		end
	end

	const function SetVisible(visible: boolean)
		if row then
			row.Visible = visible
			if visible then
				task.defer(reveal_group)
			end
		end

		if right_page then
			set_page_visible(right_page, ui.Content, visible and State.Desktop == true)
		end

		set_page_visible(left_page, ui.Content, visible)
		if visible then
			ui.SetSection(title, row ~= nil)
		end
		if button.Parent then
			Motion.Play(marker, Motion.Enter, {
				Size = UDim2.fromOffset(3, if visible then 17 else 0),
				BackgroundTransparency = if visible then 0 else 1,
			})
			button.TextLabel.Font = if visible then Enum.Font.BuilderSansBold else Enum.Font.BuilderSansMedium
			Motion.Play(button.TextLabel, Utils.Tween16, {
				TextColor3 = if visible then Color3.new(1, 1, 1) else Utils.Muted,
			})
			Motion.Play(button.ImageLabel, Utils.Tween16, {
				ImageColor3 = if visible then Utils.Ice else Utils.Muted,
			})
			tween_button(button, if visible then 0.46 else 1)
		end
	end

	const function Select()
		const sel = State.SelectedTab
		SetLayout(State.Desktop)

		if sel then
			if sel.Index ~= tab_num then
				const prev_tab = tabs[sel.Index]

				if prev_tab then
					prev_tab.SetVisible(false)
				end
			end

			sel.Name = title
			sel.Index = tab_num
		else
			State.SelectedTab = {
				Name = title,
				Index = tab_num,
			}
		end

		SetVisible(true)
	end

	-- stylua: ignore
	-- 1 instead of 0 to skip search tab
	if #tabs == 1 then Select() end
	button.Activated:Connect(Select)

	export type Tab = {
		read Folders: { Types.Folder2? },
		read Button: TabButtonInstance,
		read Left: TabPageInstance,
		read Right: TabPageInstance?,

		read AddNavGroup: (string, { Types.Folder2 }) -> (),
		read SelectGroup: (Types.Folder2) -> (),

		read SetVisible: (boolean) -> (),
		read SetLayout: (desktop: boolean?) -> (),
		read Select: (InputObject?, number?) -> (),
	}

	const Tab: Tab = {
		Folders = folders,
		Button = button,
		Left = left_page,
		Right = right_page,

		AddNavGroup = AddNavGroup,
		SelectGroup = SelectGroup,

		SetVisible = SetVisible,
		SetLayout = SetLayout,
		Select = Select,
	}

	SetLayout(State.Desktop)
	table.insert(tabs, Tab)
	return Tab
end

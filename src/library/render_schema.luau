const Motion = require("@s/library/motion")
const Types = require("@s/types")
const Config = require("@s/core/config")
const Utils = require("@s/library/utils")

const Highlight = require("@s/library/features/search/highlight")
const CreateHome = require("@s/library/features/home")
const CreateTab = require("@s/library/elements/tab")
const CreateFolder = require("@s/library/elements/folder")
const CreateSpace = require("@s/library/elements/space")
const CreateLabel = require("@s/library/elements/label")
const CreateSwitch = require("@s/library/elements/switch")
const CreateDropdown = require("@s/library/elements/dropdown")
const CreateSlider = require("@s/library/elements/slider")
const CreateTextBox = require("@s/library/elements/textbox")
const CreateButton = require("@s/library/elements/button")
const CreateColorPicker = require("@s/library/elements/colorpicker")

const function set_value(id: string, value: Types.ConfigValue, silent: boolean?)
	Config.Set(id, value, silent)
end

const function create_search_item(
	title: string,
	path: string,
	kind: Types.SearchKind,
	id: string?,
	target: GuiObject,
	tab: Types.Tab,
	folder: Types.Folder2
): Types.SearchItem
	const function is_available(): boolean
		return (kind == "Section" or target.Visible) and not folder.IsHidden()
	end

	const function navigate_to()
		tab.Select()
		tab.SelectGroup(folder)
		folder.SetOpen(true)

		task.delay(if Motion.Enabled() then Utils.LayoutTween.Time + 0.03 else 0, function()
			local page = target.Parent
			while page and not page:IsA("ScrollingFrame") do
				page = page.Parent
			end

			if not page or not page:IsA("ScrollingFrame") or not page.Visible or not page.Parent then
				return
			end

			const target_y = target.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 12
			const max_y = math.max(0, page.AbsoluteCanvasSize.Y - page.AbsoluteWindowSize.Y)
			page.CanvasPosition = Vector2.new(0, math.clamp(target_y, 0, max_y))
			Highlight(target)
		end)
	end

	return {
		Title = title,
		Path = path,
		Kind = kind,
		ID = id,
		IsAvailable = is_available,
		NavigateTo = navigate_to,
	}
end

-- The sidebar marks enabled activities, not every preference in a tab.
const status_keys: { [string]: { string } } = {
	Farming = { "autofarm" },
	Combat = {
		"crab",
		"tunnel_bear",
		"king_beetle",
		"mondo",
		"snail",
		"windy",
		"vicious",
		"ant",
		"roboparty",
		"snowbear",
		"aphid",
		"ladybug",
		"beetle",
		"spider",
		"mantis",
		"scorpion",
		"werewolf",
	},
	Quests = { "quest_enabled" },
	Planters = { "planters_enabled" },
	Toys = { "toys_enabled" },
	RBC = { "rbc_enabled" },
	Webhook = { "universe_discord" },
}

const function bind_status(tab: Types.Tab, title: string)
	const keys = status_keys[title]
	if not keys then
		return
	end
	const dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(6, 6)
	const function place()
		dot.Position = if tab.Button.AbsoluteSize.X / require("@s/library/features/scale").Of(tab.Button) < 60 then UDim2.new(1, -7, 0, 3) else UDim2.new(1, -15, 0, 10)
	end
	place()
	tab.Button:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	dot.BorderSizePixel = 0
	dot.BackgroundColor3 = Color3.fromRGB(196, 180, 255)
	Utils.AddCorner(dot, 3)
	dot.Parent = tab.Button
	const function refresh()
		for _, id in keys do
			if Config.Values[id] == true then
				dot.Visible = true
				return
			end
		end
		dot.Visible = false
	end
	for _, id in keys do
		dot.Destroying:Once(Config.Subscribe(id, refresh))
	end
	refresh()
end

return function(ui: Types.UI, schema: Types.Schema): { Types.SearchItem }
	const search_items: { Types.SearchItem } = {}

	for _, tab_data in schema do
		if tab_data.Title == "Admin" and require("@s/checks/key_policy").Expires ~= 0 then continue end
		local has_nav = false
		local use_right = false

		const folders: { { Data: Types.SchemaFolder, Group: Types.SchemaNavBar? } } = {}
		const groups: { [Types.SchemaNavBar]: { Types.Folder2 } } = {}

		for _, child in tab_data.Children do
			if child.Kind == "navbar" then
				has_nav = true
				groups[child] = {}

				for _, folder in child.Children do
					table.insert(folders, {
						Data = folder,
						Group = child,
					})
				end
			else
				table.insert(folders, {
					Data = child,
				})
			end
		end

		for _, entry in folders do
			const options = entry.Data.Options
			if options and options.Right then
				use_right = true
				break
			end
		end

		-- stylua: ignore
		const tab = CreateTab(ui, tab_data.Title, tab_data.Icon, use_right, has_nav)
		bind_status(tab, tab_data.Title)
		table.insert(search_items, {
			Title = tab_data.Title,
			Path = "Universe",
			Kind = "Page",
			IsAvailable = function()
				return true
			end,
			NavigateTo = function()
				tab.Select()
			end,
		})

		if tab_data.Title == "Home" then
			CreateHome(tab, search_items, ui.OpenSearch)
		elseif tab_data.Title == "Universe OS" then
			require("@s/library/features/universe_os")(ui,tab,search_items)
		elseif tab_data.Title == "3D Map" then
			require("@s/library/features/world_map")(ui,tab)
		elseif tab_data.Title == "Inventory" or tab_data.Title == "Hive" or tab_data.Title == "Loot History" or tab_data.Title == "AI Inspector" or tab_data.Title == "Performance Inspector" then
			require("@s/library/features/insights")(ui,tab,tab_data.Title)
		end

		for _, entry in folders do
			const folder_data = entry.Data
			const group = entry.Group

			const folder = CreateFolder(
				tab,
				folder_data.Title,
				tab.Left.Frame,
				if tab.Right then tab.Right.Frame else nil,
				folder_data.Options
			)

			if group then
				table.insert(groups[group], folder)
			end

			if not folder_data.Children then
				continue
			end

			const path = if group and group.Title ~= folder_data.Title
				then `{tab_data.Title} / {group.Title} / {folder_data.Title}`
				else `{tab_data.Title} / {folder_data.Title}`

			if folder_data.Title ~= tab_data.Title then
				table.insert(
					search_items,
					create_search_item(folder_data.Title, path, "Section", nil, folder.Instance, tab, folder)
				)
			end
			local enabled_count = 0
			for _, item in folder_data.Children do
				local target: GuiObject
				local kind: Types.SearchKind

				if item.Kind == "label" then
					if item.ID and item.ID:match("^boss_timer_%d+$") then
                        local row = Instance.new("Frame")
                        row.BackgroundTransparency = 1
                        row.Size = UDim2.new(1,-10,0,24)
                        require("@s/library/elements/boss_icon")(row,tonumber(item.ID:match("%d+$")),0,2)
                        local label = CreateLabel(row,item.Text,item.ID,item.Options)
                        label.Position = UDim2.fromOffset(26,0)
                        label.Size = UDim2.new(1,-26,1,0)
                        row.Parent = folder.Box
                    elseif item.ID and item.ID:match("^planter_growth_%d+$") then
						require("@s/library/features/planter_row")(folder.Box, item.ID)
					elseif item.ID == "gift_list" or (item.ID and (item.ID:match("^diag_row_%d+$") or item.ID:match("^doctor_") or item.ID=="wrapped_status")) then
						local label = CreateLabel(folder.Box, "")
						label.TextWrapped = true
						label.TextTruncate = Enum.TextTruncate.None
						label.Visible = false
						local function resize()
							if not label.Visible then return end
							local size = game:GetService("TextService"):GetTextSize(label.Text, label.TextSize, label.Font,
								Vector2.new(math.max(80, label.AbsoluteSize.X / require("@s/library/features/scale").Of(label)), 10000))
							local h = math.ceil(size.Y) + 6
							if h == label.Size.Y.Offset then return end
							label.Size = UDim2.new(1, -11, 0, h)
							folder.SetChildHeight(label, h)
						end
						label:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
						Config.BindUpdate(label, item.ID, function(value)
							label.Text = tostring(value)
							label.Visible = value ~= ""
							resize()
						end)
					elseif (item.ID and (item.ID:match("^economy_") or item.ID:match("^studio_"))) or item.ID == "boss_summary" or item.ID == "decision_log" or item.ID == "pot_eta" or item.ID == "income_forecast" or item.ID == "report_fields" or item.ID == "report_daily" then
						const label = CreateLabel(folder.Box, "")
						label.TextYAlignment = Enum.TextYAlignment.Top
						label.LineHeight = 1.3
						label.TextTruncate = Enum.TextTruncate.None
						Config.BindUpdate(label, item.ID, function(value)
							if type(value) ~= "string" or value == label.Text then return end
							label.Text = value
							const height = 19 * #string.split(value, "\n")
							label.Size = UDim2.new(1, -11, 0, height)
							folder.SetChildHeight(label, height)
						end)
					elseif item.ID == "farm_rows" or item.ID == "token_rows" then
						require("@s/library/features/order")(ui, folder, item.ID == "token_rows")
					elseif item.ID == "ai_map" then
						require("@s/library/features/ai_map")(ui, folder)
					else
						CreateLabel(folder.Box, item.Text, item.ID, item.Options)
					end
					continue
				elseif item.Kind == "space" then
					CreateSpace(folder.Box, item.Height)
					continue
				elseif item.Kind == "button" then
					target = CreateButton(folder.Box, item.Title, item.ID, item.Options)
					kind = "Button"
				elseif item.Kind == "switch" then
					const saved = Config.Values[item.ID]
					const initial_value = if type(saved) == "boolean" then saved else item.Default

					target = CreateSwitch(folder.Box, item.Title, item.ID, initial_value, set_value, item.Options)
					const row = target
					const id = item.ID
					local counted = false
					const function count_visible()
						const enabled = row.Visible and Config.Values[id] == true
						if counted ~= enabled then
							counted = enabled
							enabled_count += if counted then 1 else -1
							folder.SetCount(enabled_count)
						end
					end
					count_visible()
					row:GetPropertyChangedSignal("Visible"):Connect(count_visible)
					row.Destroying:Once(Config.Subscribe(id, count_visible))
					kind = "Switch"
				elseif item.Kind == "dropdown" then
					const saved = Config.Values[item.ID]
					const initial_value = if saved ~= nil then saved else item.Default

					const options = item.Options
					const on_change = if options and options.Clear then Config.RunAction else set_value

					local dropdown: Frame
					dropdown = CreateDropdown(
						folder.Box,
						item.Title,
						item.ID,
						item.Values,
						initial_value,
						on_change,
						options,
						function(height)
							folder.SetChildHeight(dropdown, height)
						end
					)

					target = dropdown
					kind = "Dropdown"
				elseif item.Kind == "slider" then
					kind = "Slider"
					const saved = Config.Values[item.ID]

					const initial_value = if type(saved) == "number"
							and saved <= item.Max
							and saved >= item.Min
						then saved
						else (item.Default or item.Min)

					target = CreateSlider(
						folder.Box,
						item.Title,
						item.ID,
						item.Min,
						item.Max,
						initial_value,
						set_value,
						item.Options
					)
				elseif item.Kind == "textbox" then
					const saved = Config.Values[item.ID]
					const initial_value = if saved ~= nil then saved else item.Default
					const options = item.Options

					const on_change: (string, string | number, boolean?) -> () = if options and options.Clear
						then Config.RunAction
						else set_value

					target = CreateTextBox(folder.Box, item.Title, item.ID, initial_value, on_change, options)
					kind = "TextBox"
				elseif item.Kind == "colorpicker" then
					const saved = Config.Values[item.ID]

					const initial_value = if type(saved) ~= "string"
						then (item.Default or `#{Utils.OriginalColor:ToHex()}`)
						else saved

					-- stylua: ignore
					target = CreateColorPicker(ui, folder.Box, item.Title, item.ID, initial_value, set_value, item.Options)
					kind = "ColorPicker"
				else
					warn(`Unknown item kind: {item.Kind}`)
					continue
				end

				if item.ID=="replay_start" then
					require("@s/library/features/shortcuts").Replay=create_search_item(item.Title,path,kind,item.ID,target,tab,folder).NavigateTo
				end
				if item.ID and target and kind~="Button" then
					require("@s/library/features/shortcuts").Attach(target,item.ID,item.Title)
				end
				table.insert(search_items, create_search_item(item.Title, path, kind, item.ID, target, tab, folder))
			end
		end

		for _, child in tab_data.Children do
			if child.Kind == "navbar" then
				tab.AddNavGroup(child.Title, groups[child])
                if tab_data.Title=="Quests" and child.Title=="QuestPanel" then
                    require("@s/library/features/quest_panel")(groups[child])
                end
			end
		end
	end

	return search_items
end

const LogoMode = require("@s/library/elements/logo_mode")
const Prefs = require("@s/library/preferences")
const Ru = require("@s/library/ru")

const function localPath(path: string, forIndex: boolean?): string
	const parts = path:split(" / ")
	for index, part in parts do
		parts[index] = if forIndex then Ru(part) else Prefs.Text(part)
	end
	return table.concat(parts, " / ")
end

const Motion = require("@s/library/motion")
const Types = require("@s/types")
const State = require("@s/state")
const StateConfig = require("@s/core/config").Values

const UserInputService = require("@s/services").UserInputService
const Listeners = require("@s/core/listeners")

const CreateTab = require("@s/library/elements/tab")

const Utils = require("@s/library/utils")
const Prefabs = require("@s/library/features/search/prefabs")

const Query = require("@s/library/features/search/query")

const PAGE_SIZE = 24
export type SearchKind = "Page" | "Section" | "Button" | "Switch" | "Dropdown" | "Slider" | "TextBox" | "ColorPicker"

export type SearchItem = {
	read Title: string,
	read Path: string,
	read Kind: SearchKind,
	read ID: string?,
	read IsAvailable: () -> boolean,
	read NavigateTo: () -> (),
}

export type Search = {
	read TextBox: TextBox,
	read IsOpen: () -> boolean,
	read Close: () -> (),
	read Toggle: (InputObject?, number?) -> (),
	read SetItems: (items: { SearchItem }) -> (),
}

const function is_open(): boolean
	const sel = State.SelectedTab
	return sel ~= nil and sel.Name == "Search"
end

return function(ui: Types.UI): Search
	const search_tab = CreateTab(ui, "Search")
	search_tab.Button:Destroy()

	const page = search_tab.Left
	page.Position = UDim2.fromOffset(0, 62)
	page.Size = UDim2.new(1, 0, 1, -62)
	const results_box = page.Frame
	const contents = Prefabs.CreateContents(ui.Content)
	page:GetPropertyChangedSignal("Visible"):Connect(function()
		contents.Header.Visible = page.Visible
		if not page.Visible then
			contents.TextBox:ReleaseFocus()
		end
	end)
	const result_count = contents.TextLabel
	const text_box = contents.TextBox

	const result_buttons: { typeof(Prefabs.CloneResult()) } = {}
	const button_items: { SearchItem? } = {}
	type Entry = { Item: SearchItem, Title: string, Context: string, Order: number, Rank: number }
	const index: { Entry } = {}

	local previous_tab: Types.Tab?
	local search_query, selected_slot = "", 0
	local shown, offset = 0, 0
	const matches: { Entry } = {}

	const function select_result(slot: number)
		const old = selected_slot
		selected_slot = slot

		if old ~= 0 then
			result_buttons[old].SelectionOutline.Enabled = false
		end

		if slot ~= 0 then
			const button = result_buttons[slot]
			button.SelectionOutline.Color = Utils.MainColor()
			button.SelectionOutline.Enabled = true

			const window_height = page.AbsoluteWindowSize.Y
			const top = button.AbsolutePosition.Y - page.AbsolutePosition.Y
			const bottom = top + button.AbsoluteSize.Y

			if top < 0 or bottom > window_height then
				const offset = if top < 0 or button.AbsoluteSize.Y >= window_height then top else bottom - window_height
				const max_y = math.max(0, page.AbsoluteCanvasSize.Y - window_height)

				const position = page.CanvasPosition
				page.CanvasPosition = Vector2.new(position.X, math.clamp(position.Y + offset, 0, max_y))
			end
		end
	end

	const function navigate_to(slot: number)
		const item = button_items[slot]
		if item and item.IsAvailable() then
			previous_tab = nil
			text_box:ReleaseFocus()
			item.NavigateTo()
		end
	end

	const function display(start: number)
		select_result(0)
		page.CanvasPosition = Vector2.new()
		offset = start
		const old_shown = shown
		const total = #matches
		shown = math.min(PAGE_SIZE, total - offset)
		for slot = 1, shown do
			const item = matches[offset + slot].Item
			local button = result_buttons[slot]

			if not button then
				const btn = Prefabs.CloneResult()
				button = btn

				btn.LayoutOrder = slot + 2
				btn.Parent = results_box
				result_buttons[slot] = btn

				const function activate()
					navigate_to(slot)
				end

				btn.Pin.Activated:Connect(function()
					const selected = button_items[slot]
					if selected and selected.ID then Prefs.TogglePin(selected.ID) end
				end)
				btn.Activated:Connect(activate)
				btn.Back.Activated:Connect(activate)

				btn.MouseEnter:Connect(function()
					Motion.Play(btn, Utils.Tween12, { BackgroundColor3 = Utils.ObjectLightColor })
				end)
				btn.MouseLeave:Connect(function()
					Motion.Play(btn, Utils.Tween16, { BackgroundColor3 = Utils.FolderColor })
				end)
			end

			if button_items[slot] ~= item then
				button_items[slot] = item
				button.Visible = true
				button.Path.Text = localPath(item.Path)
				button.Title.Text = Prefs.Text(item.Title)
			end

			const id = item.ID
			button.Pin.Visible = id ~= nil
			const pinned = id and table.find(Prefs.Pins, id)
			button.Pin.Text = if pinned then "★" else "☆"
			button.Pin.TextColor3 = if pinned then Color3.new(1,1,1) else Utils.Muted
			-- Never put webhook addresses, keys or other free text in results.
			const value = if id and item.Kind ~= "TextBox" then StateConfig[id] else nil

			if value == nil then
				button.Value.Text = Prefs.Text(item.Kind)
			elseif type(value) == "boolean" then
				button.Value.Text = Prefs.Text(if value then "On" else "Off")
			elseif type(value) == "table" then
				const selected = {}
				for key, enabled in value do
					if enabled then
						table.insert(selected, key)
					end
				end

				table.sort(selected)
				button.Value.Text = if #selected > 0 then table.concat(selected, ", ") else Prefs.Text("None")
			else
				button.Value.Text = tostring(value)
			end
		end

		const paged = total > PAGE_SIZE
		contents.Previous.Visible = paged
		contents.Next.Visible = paged
		contents.Previous.Interactable = offset > 0
		contents.Next.Interactable = offset + shown < total
		contents.Previous.TextTransparency = if offset > 0 then 0 else 0.6
		contents.Next.TextTransparency = if offset + shown < total then 0 else 0.6
		result_count.Size = UDim2.new(1, if paged then -110 else -4, 0, 16)
		result_count.Text = if search_query == ""
			then Prefs.Text("↑ ↓ Select   ·   Enter Open   ·   Esc Back")
			elseif total == 0 then Prefs.Text("No results. Try a different name.")
			elseif paged then `{offset + 1}–{offset + shown} {Prefs.Text("of")} {total}`
			elseif total == 1 then Prefs.Text("1 result   ·   Enter to open")
			else `{total}   ·   {Prefs.Text("Enter to open")}`

		for slot = shown + 1, old_shown do
			result_buttons[slot].Visible = false
			button_items[slot] = nil
		end
	end

	contents.Previous.Activated:Connect(function()
		if offset > 0 then
			display(offset - PAGE_SIZE)
		end
	end)
	contents.Next.Activated:Connect(function()
		if offset + shown < #matches then
			display(offset + PAGE_SIZE)
		end
	end)

	const function refresh()
		const words = Query.Parse(search_query)
		const phrase = table.concat(words, " ")
		table.clear(matches)
		for _, entry in index do
			local rank = if #words == 0
				then (if entry.Item.Kind == "Page" then 0 else nil)
				else Query.Score(entry.Title, entry.Context, words, phrase)
			if rank and entry.Item.IsAvailable() then
				entry.Rank = rank
				table.insert(matches, entry)
			end
		end
		table.sort(matches, function(a, b)
			if a.Rank == b.Rank then
				return a.Order < b.Order
			end
			return a.Rank < b.Rank
		end)

		display(0)
	end

	const function close()
		text_box:ReleaseFocus()
		if is_open() and previous_tab then
			const tab = previous_tab
			previous_tab = nil
			tab.Select()
		end
	end

	text_box.FocusLost:Connect(function(entered)
		const slot = if selected_slot == 0 then 1 else selected_slot
		select_result(0)

		if entered and is_open() then
			navigate_to(slot)
		end
	end)

	-- stylua: ignore
	Listeners.Add("search_navigation", UserInputService.InputBegan:Connect(function(input: InputObject)
		const key = input.KeyCode
		if (key == Enum.KeyCode.Tab or key == Enum.KeyCode.Up or key == Enum.KeyCode.Down)
			and is_open() and text_box:IsFocused() then
			const count = shown

			if count > 0 then
				const back = key == Enum.KeyCode.Up or (key == Enum.KeyCode.Tab and (
					UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
					or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)))

				if back and selected_slot <= 1 then
					display(if offset > 0 then offset - PAGE_SIZE else math.floor((#matches - 1) / PAGE_SIZE) * PAGE_SIZE)
					select_result(shown)
				elseif not back and selected_slot == count then
					display(if offset + count < #matches then offset + count else 0)
					select_result(1)
				else
					select_result(selected_slot + (if back then -1 else 1))
				end
			end
		end
	end))

	text_box:GetPropertyChangedSignal("Text"):Connect(function()
		const text = text_box.Text
		const cleaned, tabs = text:gsub("\t", "")

		if tabs > 0 then
			const cursor = text_box.CursorPosition
			text_box.Text = cleaned

			if cursor > 0 then
				const _, tabs_before_cursor = text:sub(1, cursor - 1):gsub("\t", "")
				text_box.CursorPosition = cursor - tabs_before_cursor
			end
		end

		const query = string.lower(cleaned:match("^%s*(.-)%s*$") or "")
		if query ~= search_query then
			LogoMode.Command(query)
			search_query = query
			refresh()
		end
	end)

	const function Toggle()
		if is_open() then
			close()
		else
			const sel = State.SelectedTab
			previous_tab = if sel then ui.Tabs[sel.Index] else nil
			search_tab.Select()
			contents.Header.Visible = true

			search_query = ""
			text_box.Text = ""
			refresh()
			text_box:CaptureFocus()
		end
	end

	Prefs.Watch(contents.Header, function()
		for slot = 1, shown do
			const item = button_items[slot]
			if item then
				const button = result_buttons[slot]
				button.Path.Text = localPath(item.Path)
				button.Title.Text = Prefs.Text(item.Title)
				const pinned = item.ID and table.find(Prefs.Pins, item.ID)
				button.Pin.Text = if pinned then "★" else "☆"
				button.Pin.TextColor3 = if pinned then Color3.new(1,1,1) else Utils.Muted
			end
		end
	end, true)
	Prefs.Watch(contents.Header, function()
		if is_open() then display(offset) end
	end)

	const function SetItems(new_items: { SearchItem })
		table.clear(index)
		for order, item in new_items do
			index[order] = {
				Item = item,
				Order = order,
				Rank = 0,
				Title = Query.Normalize(item.Title .. " " .. Ru(item.Title)),
				Context = Query.Normalize(item.Path .. " " .. localPath(item.Path, true) .. " " .. (item.ID or "")),
			}
		end
	end

	return {
		TextBox = text_box,
		IsOpen = is_open,
		Close = close,

		Toggle = Toggle,
		SetItems = SetItems,
	}
end

const Order = require("@s/features/order")
const Types = require("@s/types")
const Config = require("@s/core/config")
const Prefs = require("@s/library/preferences")
const Motion = require("@s/library/motion")
const CreateModal = require("@s/library/elements/modal")
const CreateSwitch = require("@s/library/elements/switch")
const CreateBarButton = require("@s/library/elements/button_bar")
const CreateLabel = require("@s/library/elements/label")
const Catalog = require("@s/utils/constants/priority_tokens")
const Choices = Catalog.Choices

local active: Frame?

return function(library: Types.UI)
	if active then
		active:Destroy()
		return
	end

	const title = "Token Priority"
	const modal = CreateModal(library.Screen, library.Main, Prefs.Text(title))
	const window = modal.Instance
	active = window
	const box = modal.Box
	const search = box.TextBox
	search.ClearTextOnFocus = false
	search.Size = UDim2.new(1, -12, 0, 24)
	Motion.Focus(search, search)
	Prefs.Bind(modal.Bar.TextLabel, title)

	const summary = CreateLabel(box, "")
	summary.Size = UDim2.new(1, -12, 0, 23)
	const reset = CreateBarButton(summary, "", UDim2.new(1, -66, 0, 0))
	reset.Size = UDim2.fromOffset(66, 22)
	Prefs.Bind(reset, "Reset")
	reset.Activated:Connect(function()
		Config.Set("priority_tokens", {})
		Config.Set("token_order", "")
	end)

	for name in Config.State.priority_tokens do
		const id = name:match("^#(%d+)$")
		if id then Catalog.Discover(id) end
	end
	const rows: { [string]: Frame } = {}
	const updates: { [string]: (Types.ConfigValue) -> () } = {}
	for _, token in Choices do
		const name = token.Name
		const id = "priority_token_" .. name
		const row = CreateSwitch(box, name, id, Config.State.priority_tokens[name] == true, function(_, value)
			const selected = table.clone(Config.State.priority_tokens)
			selected[name] = if value then true else nil
			Config.Set("priority_tokens", selected)
			Config.Set("token_order", table.concat(Order.Tokens(Config.State), "|"))
		end)
		row.TextButton.Size = UDim2.new(1, -24, 1, 0)
		const icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Size = UDim2.fromOffset(18, 18)
		icon.Position = UDim2.new(1, -19, 0, 1)
		icon.Image = token.Icon
		icon.Parent = row
		rows[name] = row
		const update = Config.GetUpdateEvent(id)
		if update then
			updates[name] = update
		end
	end

	const empty = CreateLabel(box, "No tokens found")
	const function filter()
		const query = search.Text:lower()
		local found = false
		for name, row in rows do
			row.Visible = name:lower():find(query, 1, true) ~= nil
			found = found or row.Visible
		end
		empty.Visible = not found
		box.CanvasPosition = Vector2.zero
	end
	search:GetPropertyChangedSignal("Text"):Connect(filter)
	filter()

	const function refresh()
		local count = 0
		for name, update in updates do
			const selected = Config.State.priority_tokens[name] == true
			update(selected)
			if selected then
				count += 1
			end
		end
		summary.Text = `{Prefs.Text("Selected tokens")}   {count} / {#Choices}`
		reset.Interactable = count > 0
		reset.TextTransparency = if count > 0 then 0 else 0.55
	end
	Prefs.Watch(window, function()
		search.PlaceholderText = Prefs.Text("Search")
		refresh()
	end)
	const unsubscribe = Config.Subscribe("priority_tokens", refresh)
	window.Destroying:Once(function()
		unsubscribe()
		if active == window then
			active = nil
		end
	end)
end

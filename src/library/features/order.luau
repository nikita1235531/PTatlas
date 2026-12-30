local Config = require("@s/core/config")
local Order = require("@s/features/order")
local Catalog = require("@s/utils/constants/priority_tokens")
local Utils = require("@s/library/utils")
local Prefs = require("@s/library/preferences")
local ROW_STEP = 35
local Input = require("@s/services").UserInputService

return function(ui, folder, tokens)
	local cfg = Config.State
	local host = Instance.new("Frame")
	host.BackgroundTransparency = 1
	host.Parent = folder.Box
	local id = if tokens then "token_order" else "farm_order"
	local function button(parent, text, x, width, callback)
		local b = Instance.new("TextButton")
		b.Position = UDim2.new(if x < 0 then 1 else 0, x, 0, 0)
		b.Size = UDim2.new(if width <= 0 then 1 else 0, width, 1, 0)
		b.BackgroundTransparency = 1
		b.Font = Enum.Font.BuilderSansMedium
		b.TextSize = 13
		b.TextColor3 = if callback then Utils.Ice else Utils.Text
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.Text = text
		b.Parent = parent
		if callback then b.Activated:Connect(callback) end
		return b
	end
	local dragging
	local function refresh()
		dragging = nil
		host:ClearAllChildren()
		local list = if tokens then Order.Tokens(cfg) else Order.Farm(cfg.farm_order)
		local visible, icons = {}, {}
		for _, k in list do
			if tokens or Order.Visible(cfg, k) then table.insert(visible, k) end
		end
		folder.SetCount(#visible)
		local y = 0
		local function row()
			local frame = Instance.new("Frame")
			frame.Size = UDim2.new(1, 0, 0, 30)
			frame.Position = UDim2.fromOffset(0, y)
			frame.BorderSizePixel = 0
			frame.BackgroundColor3 = Utils.ObjectColor
			Utils.AddCorner(frame, 8)
			frame.Parent = host
			y += ROW_STEP
			return frame
		end
		if tokens then
			for _, entry in Catalog.Choices do icons[entry.Name] = entry.Icon end
			local header = row()
			local add = button(header, "  " .. Prefs.Text("Add Tokens"), 0, 0, function()
				Config.RunAction("priority_tokens_open")
			end)
			add.TextXAlignment = Enum.TextXAlignment.Left
			local count = Instance.new("TextLabel")
			count.BackgroundTransparency = 1
			count.Position = UDim2.new(1, -87, 0, 0)
			count.Size = UDim2.new(0, 85, 1, 0)
			count.Font = Enum.Font.BuilderSansBold
			count.TextSize = 12
			count.TextColor3 = Utils.Text
			count.Text = #visible .. " / " .. #Catalog.Choices .. "   ▾"
			count.Parent = add
			for i = 1, math.min(3, #visible) do
				local icon = Instance.new("ImageLabel")
				icon.Size = UDim2.fromOffset(18, 18)
				icon.Position = UDim2.new(1, -87 - 17 * i, 0, 6)
				icon.BackgroundTransparency = 1
				icon.Image = icons[visible[i]] or ""
				icon.Parent = add
			end
		end
		local function move(from, to)
			if not visible[to] or from == to then return end
			local a, b = table.find(list, visible[from]), table.find(list, visible[to])
			table.insert(list, b, table.remove(list, a))
			Config.Set(id, table.concat(list, "|"))
		end
		for i, k in visible do
			local frame = row()
			local handle = button(frame, "⠿ " .. i, 0, 36)
			handle.TextColor3 = if i == 1 then Utils.Ice else Utils.Lilac
			if i == 1 then Utils.AddBorder(frame, Utils.Ice).Transparency = 0.62 end
			handle.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					frame.BackgroundColor3 = Utils.ObjectLightColor
					dragging = { input, frame, function(delta) move(i, math.clamp(i + math.round(delta / ROW_STEP), 1, #visible)) end, input.Position.Y }
				end
			end)
			if tokens then
				local icon = Instance.new("ImageLabel")
				icon.Size = UDim2.fromOffset(19, 19)
				icon.Position = UDim2.fromOffset(36, 5)
				icon.BackgroundTransparency = 1
				icon.Image = icons[k] or ("rbxassetid://" .. (k:match("^#(%d+)$") or "0"))
				icon.Parent = frame
			end
			local right = if tokens then -72 else -48
			local x = if tokens then 59 else 38
			button(frame, if tokens then k else Prefs.Text(Order.Names[k]), x, right - x).TextXAlignment = Enum.TextXAlignment.Left
			if i > 1 then button(frame, "↑", right, 24, function() move(i, i-1) end) end
			if i < #visible then button(frame, "↓", right + 24, 24, function() move(i, i+1) end) end
			if tokens then
				button(frame, "×", -24, 24, function()
					local selected = table.clone(cfg.priority_tokens)
					selected[k] = nil
					Config.Set("priority_tokens", selected)
					Config.Set(id, table.concat(Order.Tokens(cfg), "|"))
				end)
			end
		end
		button(row(), Prefs.Text(if tokens then "Reset Tokens" else "Reset Order"), 0, 0, function()
			if tokens then Config.Set("priority_tokens", {}) end
			Config.Set(id, "")
		end)
		host.Size = UDim2.new(1, -11, 0, y)
		folder.SetChildHeight(host, y)
	end
	local release = Input.InputEnded:Connect(function(input)
		local drag = dragging
		if drag and (input == drag[1] or input.UserInputType == Enum.UserInputType.MouseButton1) then
			dragging = nil
			drag[2].BackgroundColor3 = Utils.ObjectColor
			drag[3](input.Position.Y - drag[4])
		end
	end)
	host.Destroying:Once(function() release:Disconnect() end)
	local pending = false
	local function queue()
		if pending then return end
		pending = true
		task.defer(function()
			pending = false
			if host.Parent then refresh() end
		end)
	end
	for key in Config.Defaults do
		if key == id or tokens and key == "priority_tokens" or not tokens and
			(Order.Names[key] or table.find({"ai_enabled","ai_flame","ai_bubble","pop_star","smiley","duped_tokens","quest_duped_tokens"}, key)) then
			host.Destroying:Once(Config.Subscribe(key, queue))
		end
	end
	Prefs.Watch(host, refresh)
end

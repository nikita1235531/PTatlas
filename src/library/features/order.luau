local Config = require("@s/core/config")
local Order = require("@s/features/order")
local Catalog = require("@s/utils/constants/priority_tokens")
local Utils = require("@s/library/utils")
local Prefs = require("@s/library/preferences")
local ROW_STEP = 35
local Services = require("@s/services")
local Input = Services.UserInputService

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
	local cancelDrag
	local function begin(input, rows, index, move)
		local touch = input.UserInputType == Enum.UserInputType.Touch
		if cancelDrag or (not touch and input.UserInputType ~= Enum.UserInputType.MouseButton1) then return end
		local frame = rows[index]
		local scale = frame.AbsoluteSize.Y / 30
		if scale <= 0 or #rows < 2 then return end
		-- Keep the rest of the row free for touch scrolling.
		if touch and input.Position.X - frame.AbsolutePosition.X > 36 * scale then return end
		local page = host:FindFirstAncestorWhichIsA("ScrollingFrame")
		local startY, hostY = input.Position.Y, host.AbsolutePosition.Y
		local y, target, active = startY, index, false
		local startOffset = frame.Position.Y.Offset
		local z, color = frame.ZIndex, frame.BackgroundColor3
		local listeners = {}
		local function layout(to)
			for i, row in rows do
				local slot = i
				if i > index and i <= to then slot -= 1 end
				if i < index and i >= to then slot += 1 end
				row.Position = UDim2.fromOffset(0, startOffset + (slot - index) * ROW_STEP)
			end
		end
		local function update(dt)
			local delta = y - startY
			if not active then
				if math.abs(delta) < 4 then return end
				active = true
				frame.ZIndex = z + 2
				frame.BackgroundColor3 = Utils.ObjectLightColor
			end
			local center = hostY + startOffset * scale + 15 * scale + delta
			if page and dt > 0 then
				local top, height = page.AbsolutePosition.Y, page.AbsoluteWindowSize.Y
				local edge = math.min(32, height / 3)
				if edge > 0 then
					local speed = math.clamp((center - top - height + edge) / edge, 0, 1)
						- math.clamp((top + edge - center) / edge, 0, 1)
					if speed ~= 0 then
						local pos = page.CanvasPosition
						local limit = math.max(0, page.AbsoluteCanvasSize.Y - height)
						page.CanvasPosition = Vector2.new(pos.X, math.clamp(pos.Y + speed * 420 * math.min(dt, 0.05), 0, limit))
					end
				end
			end
			local offset = math.clamp((delta + hostY - host.AbsolutePosition.Y) / scale,
				(1 - index) * ROW_STEP, (#rows - index) * ROW_STEP)
			local slot = index + math.round(offset / ROW_STEP)
			if slot ~= target then
				target = slot
				layout(target)
			end
			frame.Position = UDim2.fromOffset(0, startOffset + offset)
		end
		local function finish(commit)
			for _, conn in listeners do conn:Disconnect() end
			cancelDrag = nil
			if active and frame.Parent then
				frame.ZIndex, frame.BackgroundColor3 = z, color
				layout(if commit then target else index)
				if commit then move(index, target) end
			end
		end
		cancelDrag = function() finish(false) end
		listeners[1] = Input.InputChanged:Connect(function(event)
			if (touch and event == input) or (not touch and event.UserInputType == Enum.UserInputType.MouseMovement) then
				y = event.Position.Y
			end
		end)
		listeners[2] = Input.InputEnded:Connect(function(event)
			if (touch and event == input) or (not touch and event.UserInputType == Enum.UserInputType.MouseButton1) then
				y = event.Position.Y
				update(0)
				finish(event.UserInputState ~= Enum.UserInputState.Cancel)
			end
		end)
		listeners[3] = Input.WindowFocusReleased:Connect(cancelDrag)
		listeners[4] = Services.RunService.RenderStepped:Connect(function(dt)
			if not host.Parent or (page and not page.Visible) then finish(false) else update(dt) end
		end)
	end
	host.Destroying:Once(function() if cancelDrag then cancelDrag() end end)
	local function refresh()
		if cancelDrag then cancelDrag() end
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
		local rows = {}
		for i, k in visible do
			local frame = row()
			rows[i] = frame
			local handle = button(frame, "⠿ " .. i, 0, 36)
			handle.TextColor3 = if i == 1 then Utils.Ice else Utils.Lilac
			if i == 1 then Utils.AddBorder(frame, Utils.Ice).Transparency = 0.62 end
			if tokens then
				local icon = Instance.new("ImageLabel")
				icon.Size = UDim2.fromOffset(19, 19)
				icon.Position = UDim2.fromOffset(36, 5)
				icon.BackgroundTransparency = 1
				icon.Image = icons[k] or ("rbxassetid://" .. (k:match("^#(%d+)$") or "0"))
				icon.Parent = frame
			elseif k=="bubbles" then
				local orb=require("@s/library/features/field_icons").Bubble(frame,false)
				orb.Size=UDim2.fromOffset(14,14)
				orb.Position=UDim2.fromOffset(45,15)
			end
			local right = if tokens then -72 else -48
			local x = if tokens or k=="bubbles" then 59 else 38
			button(frame, if tokens then k else Prefs.Text(Order.Names[k]), x, right - x).TextXAlignment = Enum.TextXAlignment.Left
			local hit = button(frame, "", 0, right)
			hit.Name = "DragRow"
			hit.AutoButtonColor = false
			hit.ZIndex = 2
			hit.InputBegan:Connect(function(input) begin(input, rows, i, move) end)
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

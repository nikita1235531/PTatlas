local Input = require("@s/services").UserInputService
local Utils = require("@s/library/utils")
local levels = {1, 1.25, 1.5, 2, 2.5, 3, 4, 5, 6}

return function(panel, map, redraw)
	local view = { zoom = 1, x = 0, y = 0 }
	local level, drag, last, field = 1, nil, nil, nil
	local scroll = panel:FindFirstAncestorWhichIsA("ScrollingFrame")
	local held = false
	local function hold(value)
		if not scroll then return end
		if value and not held and scroll.ScrollingEnabled then
			scroll.ScrollingEnabled, held = false, true
		elseif not value and held then
			scroll.ScrollingEnabled, held = true, false
		end
	end
	local function button(x, width, text)
		local node = Instance.new("TextButton")
		node.Name = "Zoom" .. text
		node.Size = UDim2.fromOffset(width, 26)
		node.Position = UDim2.new(0.5, x, 1, -30)
		node.BackgroundColor3 = Utils.ObjectLightColor
		node.Font = Enum.Font.BuilderSansBold
		node.TextColor3 = Utils.Ice
		node.TextSize = if width > 40 then 13 else 18
		node.Text = text
		node.BorderSizePixel = 0
		Utils.AddCorner(node, 6)
		node.Parent = panel
		return node
	end
	local minus, reset, plus = button(-72, 36, "−"), button(-31, 62, "100%"), button(36, 36, "+")
	local function clamp()
		local size = map.AbsoluteSize
		local dx, dy = size.X * (view.zoom-1)/2, size.Y * (view.zoom-1)/2
		view.x, view.y = math.clamp(view.x,-dx,dx), math.clamp(view.y,-dy,dy)
	end
	local function change(index, pivot)
		level = math.clamp(index, 1, #levels)
		local ratio = levels[level] / view.zoom
		local offset = pivot or Vector2.zero
		view.x = (view.x - offset.X) * ratio + offset.X
		view.y = (view.y - offset.Y) * ratio + offset.Y
		view.zoom = levels[level]
		clamp()
		reset.Text = math.round(view.zoom*100) .. "%"
		minus.TextTransparency = if level == 1 then 0.6 else 0
		plus.TextTransparency = if level == #levels then 0.6 else 0
		redraw()
	end
	change(1)
	minus.Activated:Connect(function() change(level-1) end)
	plus.Activated:Connect(function() change(level+1) end)
	reset.Activated:Connect(function() change(1) end)
	map.Active = true
	map.MouseEnter:Connect(function() hold(true) end)
	map.MouseLeave:Connect(function() if not drag then hold(false) end end)
	map.InputBegan:Connect(function(input)
		if level > 1 and not (map.GetAttribute and map:GetAttribute("Selecting")) and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			drag, last = input, input.Position
			hold(true)
		end
	end)
	map.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			local pivot = Input:GetMouseLocation() - map.AbsolutePosition - map.AbsoluteSize/2
			change(level + math.sign(input.Position.Z), pivot)
		end
	end)
	local move = Input.InputChanged:Connect(function(input)
		if not drag or not last then return end
		if input == drag or drag.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = input.Position - last
			last = input.Position
			view.x += delta.X
			view.y += delta.Y
			clamp()
			redraw()
		end
	end)
	local stop = Input.InputEnded:Connect(function(input)
		if drag and (input == drag or input.UserInputType == Enum.UserInputType.MouseButton1) then
			drag = nil
			hold(false)
		end
	end)
	local function release()
		drag = nil
		hold(false)
	end
	local blur = Input.WindowFocusReleased:Connect(release)
	panel.Destroying:Once(function()
		release()
		move:Disconnect()
		stop:Disconnect()
		blur:Disconnect()
	end)
	return function(current)
		if not current then release() return view end
		if field and field ~= current then change(1) end
		field = current
		clamp()
		return view
	end
end

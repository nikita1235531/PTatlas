local C = require("@s/core/config")
local P = require("@s/library/preferences")
local Data = require("@s/library/features/studio_data")
local scale = require("@s/library/features/scale")
return function(root, cards, layout)
	local order = Data.order(P.Extra.cardOrder)
	local handles = {}
	local heights = { 56, 146, 100, 142, 132 }
	local function save()
		P.Extra.cardOrder = order
		P.Save()
		layout()
	end
	C.OnChange("studio_home", function()
		order = Data.order(nil)
		save()
	end)
	root.Destroying:Once(C.Subscribe("studio_edit", layout))
	for index, card in cards do
		local h = Instance.new("TextButton")
		h.Size = UDim2.fromScale(1, 1)
		h.Text = "⠿   " .. index
		h.BackgroundTransparency = 0.22
		h.BackgroundColor3 = Color3.fromHex("18254B")
		h.TextColor3 = Color3.fromHex("CEEEFF")
		h.TextSize = 18
		h.BorderSizePixel = 0
		h.ZIndex = 35
		h.Parent = card
		Instance.new("UICorner", h)
		handles[index] = h
		local drag = Instance.new("UIDragDetector")
		drag.ResponseStyle = Enum.UIDragDetectorResponseStyle.CustomOffset
		drag.Parent = h
		local start, at, z
		drag.DragStart:Connect(function(pos)
			start, at, z = pos, card.Position, card.ZIndex
			card.ZIndex = 40
		end)
		drag.DragContinue:Connect(function(pos)
			if not start then
				return
			end
			local delta = (pos - start) / scale.Of(root)
			card.Position = at + UDim2.fromOffset(delta.X, delta.Y)
		end)
		drag.DragEnd:Connect(function(pos)
			if not start then
				return
			end
			start = nil
			card.ZIndex = z
			for other, c in cards do
				local offset = pos - c.AbsolutePosition
				if
					index ~= other
					and offset.X >= 0
					and offset.Y >= 0
					and offset.X < c.AbsoluteSize.X
					and offset.Y < c.AbsoluteSize.Y
				then
					local from, to = table.find(order, index), table.find(order, other)
					order[from], order[to] = order[to], order[from]
					save()
					return
				end
			end
			layout()
		end)
	end
	return function(d, body, expanded, link, discord)
		for i, h in handles do
			h.Visible = C.State.studio_edit and not expanded
			h.Text = "⠿   " .. table.find(order, i)
		end
		if expanded then
			return
		end
		local y = { body, body }
		for slot, i in order do
			local column = if d.Wide and slot > 3 then 2 else 1
			local x = if column == 1 then 0 else d.Right
			local c = cards[i]
			c.Position = UDim2.fromOffset(x, y[column])
			c.Size = if column == 1 then UDim2.fromOffset(d.Left, heights[i]) else UDim2.new(1, -x, 0, heights[i])
			y[column] += heights[i] + 10
		end
		local bottom = y[if d.Wide then 2 else 1]
		link.Position = UDim2.fromOffset(d.Right, bottom)
		discord.Position = UDim2.fromOffset(d.Right + link.Size.X.Offset + 8, bottom)
		root.Size = UDim2.new(1, 0, 0, math.max(y[1] - 10, bottom + 28))
	end
end

-- Segmented ring shows remaining cooldown relative to the longest observed sample.
local P = require("@s/library/preferences")
return function(parent, label, y)
	local segments = {}
	local peak = 0
	for n = 1, 16 do
		local angle = n * math.pi / 8
		local tick = Instance.new("Frame")
		tick.Name = "BossBadge"
		tick.BorderSizePixel = 0
		tick.Size = UDim2.fromOffset(2, 3)
		tick.AnchorPoint = Vector2.new(0.5, 0.5)
		tick.Position = UDim2.fromOffset(19 + 10 * math.sin(angle), y + 8 - 10 * math.cos(angle))
		tick.Rotation = angle * 180 / math.pi
		tick.Parent = parent
		segments[n] = tick
	end
	local function draw()
		local s = label.Text
		local value = 0
		for number in s:gmatch("%d+") do
			value = value * 60 + tonumber(number)
		end
		local ready = s == P.Text("Ready")
		peak = if ready then 0 else math.max(peak, value)
		for n, t in segments do
			t.BackgroundColor3 = Color3.fromHex(
				if ready then "72E5B0" elseif n <= math.ceil(16 * value / math.max(1, peak)) then "80C9FF" else "424B69"
			)
		end
	end
	label:GetPropertyChangedSignal("Text"):Connect(draw)
	draw()
end

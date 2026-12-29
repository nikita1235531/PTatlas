local Config = require("@s/core/config")

local function detected()
	local ok, info = pcall(function()
		return game:GetService("CaptureService"):GetDeviceInfo()
	end)
	if ok and type(info) == "table" then
		for _, value in info do
			if type(value) == "string" and value:lower():find("bluestacks", 1, true) then
				return true
			end
		end
	end
	return false
end

return function(brand, timer)
	local device = detected()
	local tag = Instance.new("TextLabel")
	tag.Name = "BlueStacksBadge"
	tag.Position = UDim2.fromOffset(15, 29)
	tag.Size = UDim2.fromOffset(80, 13)
	tag.BackgroundTransparency = 1
	tag.Text = "BlueStacks"
	tag.Font = Enum.Font.BuilderSansBold
	tag.TextSize = 11
	tag.TextColor3 = Color3.fromRGB(228, 237, 255)
	tag.TextXAlignment = Enum.TextXAlignment.Left
	tag.Parent = brand
	local symbol = Instance.new("Frame", tag)
	symbol.Name = "Universe"
	symbol.BackgroundTransparency = 1
	symbol.Position = UDim2.fromOffset(-14, 0)
	symbol.Size = UDim2.fromOffset(12, 13)
	for i, hex in { "F65454", "55A6FF", "FFCD38", "79D655" } do
		local layer = Instance.new("Frame", symbol)
		layer.Size = UDim2.fromOffset(7, 7)
		layer.AnchorPoint = Vector2.new(0.5, 0.5)
		layer.Position = UDim2.fromOffset(6, 10 - i * 1.6)
		layer.Rotation = 45
		layer.BorderSizePixel = 0
		layer.BackgroundColor3 = Color3.fromHex(hex)
		layer.ZIndex = i + 1
		Instance.new("UICorner", layer).CornerRadius = UDim.new(0, 2)
	end
	local function refresh()
		local on = device or Config.State.perf_mode == "BlueStacks"
		tag.Visible = on
		brand.Position = UDim2.fromOffset(47, if on then 3 else 6)
		brand.Size = UDim2.fromOffset(104, if on then 16 else 20)
		timer.Position = UDim2.fromOffset(0, if on then 16 else 20)
	end
	tag.Destroying:Once(Config.Subscribe("perf_mode", refresh))
	refresh()
end

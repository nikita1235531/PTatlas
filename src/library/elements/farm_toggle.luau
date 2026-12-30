local Config = require("@s/core/config")
local Prefs = require("@s/library/preferences")

return function(parent)
	local button = Instance.new("TextButton")
	button.Name = "FarmToggle"
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.new(1, -6, 0.5, 0)
	button.Size = UDim2.fromOffset(60, 28)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.BuilderSansBold
	button.TextSize = 13
	button.TextColor3 = Color3.fromRGB(255,255,255)
	button.ZIndex = 8
	Instance.new("UICorner",button).CornerRadius = UDim.new(0, 9)
	local function refresh()
		local active = Config.State.autofarm
		button.Text = Prefs.Text(if active then "Stop" else "Start")
		button.BackgroundColor3 = if active then Color3.fromRGB(173,51,80) else Color3.fromRGB(19,120,104)
	end
	button.Activated:Connect(function()
		Config.Set("autofarm", not Config.State.autofarm)
	end)
	button.Destroying:Once(Config.Subscribe("autofarm",refresh))
	Prefs.Watch(button,refresh)
	button.Parent = parent
	return button
end

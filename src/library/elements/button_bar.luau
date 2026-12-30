const Motion = require("@s/library/motion")
const Utils = require("@s/library/utils")
local button_instance: TextButton

return function(parent: GuiObject, text: string, position: UDim2)
	if not button_instance then
		const button = Instance.new("TextButton")
		button_instance = button

		button.BackgroundColor3 = Utils.ObjectColor
		button.BackgroundTransparency = 0.35
		button.BorderSizePixel = 0
		button.Font = Enum.Font.BuilderSansBold
		button.TextColor3 = Color3.new(1, 1, 1)
		button.TextSize = 12
		button.Size = UDim2.new(0, 60, 0.8, 0)
		Utils.AddCorner(button, 7)
	end

	const button = button_instance:Clone()
	Motion.Button(button)
	button.Text = text
	button.Position = position
	button.Parent = parent
	return button
end

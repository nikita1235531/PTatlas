const Prefs = require("@s/library/preferences")
const Motion = require("@s/library/motion")
const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner
const AddPadding = Utils.AddPadding
local result_instance: any?

const function pager(parent: Frame, name: string, offset: number)
	const button = Instance.new("TextButton")
	Prefs.Bind(button, name)
	button.Font = Enum.Font.GothamMedium
	button.TextSize = 11
	button.TextColor3 = Utils.Text
	button.BackgroundColor3 = Utils.ObjectLightColor
	button.BorderSizePixel = 0
	button.Size = UDim2.fromOffset(48, 20)
	button.Position = UDim2.new(1, offset, 0, 36)
	AddCorner(button, 4)
	Motion.Button(button)
	button.Parent = parent
	return button
end

const function CreateContents(parent: Frame)
	const header = Instance.new("Frame")
	header.BackgroundTransparency = 1
	header.Position = UDim2.fromOffset(5, 2)
	header.Size = UDim2.new(1, -10, 0, 60)
	header.Visible = false
	header.Parent = parent

	const text_box = Instance.new("TextBox")
	text_box.BackgroundColor3 = Utils.ObjectColor
	text_box.BorderSizePixel = 0
	text_box.ClearTextOnFocus = false
	text_box.Font = Enum.Font.GothamMedium
	text_box.PlaceholderColor3 = Color3.fromRGB(200, 200, 200)
	Prefs.Watch(text_box, function() text_box.PlaceholderText = Prefs.Text("Find a setting to pin…") end)
	text_box.TextColor3 = Color3.fromRGB(200, 200, 200)
	text_box.TextSize = 13
	text_box.TextXAlignment = Enum.TextXAlignment.Left
	text_box.Size = UDim2.new(1, 0, 0, 30)
	AddCorner(text_box, 4)
	AddPadding(text_box, { Left = 7 })
	Motion.Focus(text_box, text_box)
	text_box.Parent = header

	const result_count = Instance.new("TextLabel")
	result_count.BackgroundTransparency = 1
	result_count.Font = Enum.Font.GothamMedium
	result_count.TextColor3 = Color3.fromRGB(200, 200, 200)
	result_count.TextSize = 11
	result_count.TextXAlignment = Enum.TextXAlignment.Left
	result_count.Text = "Введите название или раздел."
	result_count.Size = UDim2.new(1, -15, 0, 16)
	result_count.Position = UDim2.fromOffset(2, 38)
	result_count.TextTruncate = Enum.TextTruncate.AtEnd
	result_count.Parent = header

	return {
		Header = header,
		Previous = pager(header, "Prev", -101),
		Next = pager(header, "Next", -48),
		TextBox = text_box,
		TextLabel = result_count,
	}
end

const function CloneResult()
	if not result_instance then
		const button = Instance.new("TextButton")
		button.AutoButtonColor = false
		button.BackgroundColor3 = Utils.FolderColor
		button.BackgroundTransparency = 0
		button.BorderSizePixel = 0
		button.Text = ""
		button.Size = UDim2.new(1, 0, 0, 44)
		AddCorner(button, 4)

		const outline = Instance.new("UIStroke")
		outline.Name = "SelectionOutline"
		outline.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		outline.Thickness = 2
		outline.Enabled = false
		outline.Parent = button

		const title = Instance.new("TextLabel")
		title.Name = "Title"
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamMedium
		title.TextColor3 = Color3.fromRGB(200, 200, 200)
		title.TextSize = 13
		title.Font = Enum.Font.GothamBold
		title.TextTruncate = Enum.TextTruncate.AtEnd
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.Position = UDim2.fromOffset(34, 4)
		title.Size = UDim2.new(0.68, -50, 0, 18)
		title.Parent = button

		const path = Instance.new("TextLabel")
		path.Name = "Path"
		path.BackgroundTransparency = 1
		path.Font = Enum.Font.Gotham
		path.TextColor3 = Color3.fromRGB(165, 165, 165)
		path.TextTransparency = 0.1
		path.TextSize = 11
		path.TextTruncate = Enum.TextTruncate.AtEnd
		path.TextXAlignment = Enum.TextXAlignment.Left
		path.Position = UDim2.fromOffset(34, 23)
		path.Size = UDim2.new(0.68, -50, 0, 16)
		path.Parent = button

		const value = Instance.new("TextLabel")
		value.Name = "Value"
		value.BackgroundColor3 = Utils.ObjectLightColor
		value.BorderSizePixel = 0
		value.Font = Enum.Font.GothamMedium
		value.TextColor3 = Color3.fromRGB(200, 200, 200)
		value.TextSize = 12
		value.TextTruncate = Enum.TextTruncate.AtEnd
		value.Position = UDim2.new(0.68, -8, 0.25, 0)
		value.Size = UDim2.new(0.32, -26, 0.5, 0)
		AddCorner(value, 4)
		value.Parent = button

		const pin = Instance.new("TextButton")
		pin.Name = "Pin"
		pin.TextSize = 17
		pin.BackgroundTransparency = 1
		pin.Size = UDim2.fromOffset(32, 44)
		pin.Parent = button

		const arrow = Instance.new("TextButton")
		arrow.Name = "Back"
		arrow.AutoButtonColor = false
		arrow.BackgroundTransparency = 1
		arrow.Text = ""
		arrow.Position = UDim2.new(1, -26, 0.5, -8)
		arrow.Size = UDim2.fromOffset(16, 16)
		arrow.Parent = button

		for i = 1, 2 do
			const stroke = Instance.new("Frame")
			stroke.Name = "Stroke"
			stroke.AnchorPoint = Vector2.new(0.5, 0.5)
			stroke.BackgroundColor3 = Color3.fromRGB(171, 171, 171)
			stroke.BorderSizePixel = 0
			stroke.Rotation = if i == 1 then 231 else 129
			stroke.Position = UDim2.fromOffset(8, if i == 1 then 6 else 10)
			stroke.Size = UDim2.fromOffset(6, 1)
			stroke.Parent = arrow
		end

		result_instance = button
	end

	return (result_instance :: TextButton & {
		read Pin: TextButton,
		read SelectionOutline: UIStroke,
		read Title: TextLabel,
		read Path: TextLabel,
		read Value: TextLabel,
		read Back: TextButton,
	}):Clone()
end

return {
	CreateContents = CreateContents,
	CloneResult = CloneResult,
}

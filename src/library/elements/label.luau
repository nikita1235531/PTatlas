const Prefs = require("@s/library/preferences")
const Types = require("@s/types")
const Config = require("@s/core/config")
const ShowIf = require("@s/library/show_if")
const Utils = require("@s/library/utils")

local label_instance: TextLabel

return function(parent: Instance, text: string, id: string?, options: Types.LabelOptions?)
	if not label_instance then
		const label = Instance.new("TextLabel")
		label_instance = label

		label.BackgroundTransparency = 1
		label.Font = Enum.Font.BuilderSansMedium
		label.TextColor3 = Utils.Text
		label.TextSize = 13
		label.TextTruncate = Enum.TextTruncate.AtEnd
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Size = UDim2.new(1, -10, 0, 19)
	end

	const label = label_instance:Clone()
	if id == "party_status" then
		label.AutomaticSize = Enum.AutomaticSize.Y
		label.TextWrapped = true
		label.TextTruncate = Enum.TextTruncate.None
	elseif #text > 100 then
		label.TextWrapped = true
		label.TextTruncate = Enum.TextTruncate.None
		label.Size = UDim2.new(1, -10, 0, 96)
	end
	local current = text
	Prefs.Watch(label, function() label.Text = Prefs.Text(current) end)

	if id then
		Config.GetEvents(id).Update = function(new_text)
			if type(new_text) == "string" then
				current = new_text
				label.Text = Prefs.Text(current)
			end
		end
	end

	local frame = label
	if options and options.Indent then
		frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = label.Size

		const icon = Instance.new("ImageLabel")
		icon.BackgroundTransparency = 1
		icon.Image = Utils.IndentIcon
		icon.Position = UDim2.fromOffset(5, 2.5)
		icon.Size = UDim2.fromOffset(12, 12)
		icon.Parent = frame

		label.Position = UDim2.fromOffset(22, 0)
		label.Size = UDim2.new(1, -22, 1, 0)
		label.Parent = frame
	end

	ShowIf.Bind(frame, options and options.ShowIf)
	frame.Parent = parent
	return label
end

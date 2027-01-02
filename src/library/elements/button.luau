const Prefs = require("@s/library/preferences")
const Types = require("@s/types")
const Config = require("@s/core/config")

const TextService = require("@s/services").TextService
const Motion = require("@s/library/motion")

const CreateConfirm = require("@s/library/features/confirm")
const ShowIf = require("@s/library/show_if")
const Utils = require("@s/library/utils")
const AddCorner = Utils.AddCorner

local button_instance: TextButton

return function(parent: Instance, title: string, id: string?, options: Types.ButtonOptions?)
	if not button_instance then
		const button = Instance.new("TextButton")
		button_instance = button

		button.AutoButtonColor = false
		button.BorderSizePixel = 0
		button.ClipsDescendants = true
		button.Font = Enum.Font.BuilderSansBold
		button.TextColor3 = Utils.Text
		button.TextSize = 12
		button.Size = UDim2.fromOffset(91, 28)
		AddCorner(button, 8)
	end

	const instance = button_instance:Clone()
	instance.BackgroundColor3 = Utils.ObjectLightColor
	Motion.Button(instance)
	instance.TextTruncate = Enum.TextTruncate.AtEnd
	Prefs.Bind(instance, title)

	const confirm_msg = if options then options.Confirm else nil
	const confirm = if confirm_msg then CreateConfirm(title, confirm_msg) else nil

	-- Use the available row width even after resizing or moving to two columns.
	instance.Size = UDim2.new(1, -10, 0, 28)
	const limit = Instance.new("UISizeConstraint")
	limit.Parent = instance
	Prefs.Watch(instance, function()
		const width = TextService:GetTextSize(Prefs.Text(title), 12, Enum.Font.BuilderSansBold, Vector2.new(300, 0)).X
		limit.MaxSize = Vector2.new(if instance:FindFirstChild("PaletteSwatch") then 1024 else width + 26, 28)
	end)

	instance.Activated:Connect(function()
		if id and (not confirm or confirm()) then
			Config.RunAction(id)
		end
	end)

	ShowIf.Bind(instance, options and options.ShowIf)
	instance.Parent = parent
	return instance
end

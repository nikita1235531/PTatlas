const CreateLogo = require("@s/library/elements/logo")
const Utils = require("@s/library/utils")

return function(parent: ScreenGui, main: GuiObject): (boolean) -> ()
	const button = Instance.new("ImageButton")
	button.Name="MobileToggle"
	button.BackgroundTransparency = 1
	button.Image = "rbxasset://textures/ui/TopBar/iconBase.png"
	button.Position = UDim2.new(0.5, -22, 0, 12)
	button.Size = UDim2.fromOffset(44, 44)
	button.Visible = false
	Utils.AddCorner(button, 6)

	const icon = CreateLogo(button, 32)
	icon.Position = UDim2.fromOffset(6, 6)

	const drag = Instance.new("UIDragDetector")
	drag.Parent = button

	local drag_start: Vector2?

	drag.DragStart:Connect(function(position: Vector2)
		drag_start = position
	end)

	drag.DragEnd:Connect(function(position: Vector2)
		if drag_start and (position - drag_start).Magnitude < 4 then
			main.Visible = not main.Visible
		end

		drag_start = nil
	end)

	button.Parent = parent

	return function(enabled: boolean)
		-- without the button there would be no way to reopen the window on mobile
		if button.Visible and not enabled then
			main.Visible = true
		end

		button.Visible = enabled
	end
end

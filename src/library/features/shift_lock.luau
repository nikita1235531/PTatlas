const Services = require("@s/services")
const Input = Services.UserInputService
const Listeners = require("@s/core/listeners")
const Lock = require("@s/movement/face")
const State = require("@s/state")
const Config = require("@s/core/config")

-- Leave the keyboard action to Roblox. On emulators that only expose a
-- touch button, send one click after an unhandled tap and two camera frames.
return function(cameraMode: () -> ())
	local pending: InputObject? = nil
	local generation, started = 0, 0
	local before = false

	const function cancel()
		generation += 1
		pending = nil
	end
	const function manual()
		cancel()
		Lock.Manual(Config.State.autofarm)
		cameraMode()
	end

	-- Actual clicks/taps on the game's own switch must also override auto-facing.
	const function watchButton(button: Instance)
		if button.Name ~= "MouseLockLabel" or not button:IsA("GuiButton") then return end
		const parent = button.Parent
		if parent and (parent.Name == "ShiftLockButton" or parent.Name == "BottomLeftControl") then
			Listeners.Add("shift_button_" .. parent.Name, button.Activated:Connect(manual))
		end
	end
	const gui = Services.LocalPlayer.PlayerGui
	Listeners.Add("shift_gui", gui.DescendantAdded:Connect(watchButton))
	for _, name in { "ShiftLockButton", "ControlGui" } do
		const group = gui:FindFirstChild(name)
		const button = group and group:FindFirstChild("MouseLockLabel", true)
		if button then watchButton(button) end
	end

	Listeners.Add("shift_blur", Input.WindowFocusReleased:Connect(cancel))
	Listeners.Add("shift_press", Input.InputBegan:Connect(function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if pending == input then return end
		if input.KeyCode ~= Enum.KeyCode.LeftShift and input.KeyCode ~= Enum.KeyCode.RightShift then
			if pending then cancel() end
			return
		end
		if Input:GetFocusedTextBox() or Input:IsKeyDown(Enum.KeyCode.LeftControl)
			or Input:IsKeyDown(Enum.KeyCode.RightControl) or Input:IsKeyDown(Enum.KeyCode.LeftAlt)
			or Input:IsKeyDown(Enum.KeyCode.RightAlt) then return end

		before = Lock.IsEnabled()
		manual()
		if not processed then
			pending = input
			started = os.clock()
		end
	end))
	Listeners.Add("shift_release", Input.InputEnded:Connect(function(input)
		if not pending or pending.KeyCode ~= input.KeyCode then return end
		pending = nil
		if os.clock() - started > 0.45 then return end
		const press = generation
		for _ = 1, 2 do
			Services.RunService.PreRender:Wait()
			if not State.Active or generation ~= press or Input:GetFocusedTextBox() or Lock.IsEnabled() ~= before then
				return
			end
		end
		Lock.TapButton()
	end))
end

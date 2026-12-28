const State = require("@s/state")
const Stopped = require("@s/movement/walk").Stopped

const Services = require("@s/services")
const UserInputService = Services.UserInputService
const Heartbeat = Services.RunService.Heartbeat
const Player = Services.LocalPlayer

const function is_enabled(): boolean
	return UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
end

const function lock_button(): GuiButton?
	const gui = Player.PlayerGui:FindFirstChild("ShiftLockButton")
	const mobile = gui and gui:FindFirstChild("MouseLockLabel")

	if mobile and mobile:IsA("GuiButton") and mobile.Visible and (not gui:IsA("ScreenGui") or gui.Enabled) then
		return mobile
	else
		const container = Player.PlayerGui:FindFirstChild("ControlGui")
		const frame = container and container:FindFirstChild("BottomLeftControl")
		const button = frame and frame:FindFirstChild("MouseLockLabel")

		if button and button:IsA("GuiButton") and button.Visible then
			return button
		end
	end

	return nil
end

local owned, manual = false, false
local revision = 0

const function ShiftLock(enabled: boolean): boolean
	const request = revision
	if enabled == is_enabled() then
		return true
	end

	const humanoid = State.Humanoid
	local button = lock_button()

	if not button then
		UserSettings().GameSettings.ControlMode = Enum.ControlMode.MouseLockSwitch
		const end_time = os.clock() + 1

		while not button and os.clock() < end_time and Heartbeat:Wait() do
			if request ~= revision or Stopped(humanoid) then
				return false
			end

			button = lock_button()
		end
	end

	if request ~= revision then return false end
	if enabled == is_enabled() then return true end
	if button then
		firesignal(button.MouseButton1Click)
		return true
	end

	return false
end

const function release()
	if owned then
		owned = false
		ShiftLock(false)
	end
end

return {
	ShiftLock = ShiftLock,
	IsEnabled = is_enabled,
	Manual = function(farming: boolean)
		revision += 1
		owned, manual = false, farming
	end,
	TapButton = function()
		const button = lock_button()
		if button and type(firesignal) == "function" then firesignal(button.MouseButton1Click) end
	end,
	Acquire = function(): boolean
		if manual then return false end
		if is_enabled() then return true end
		if not ShiftLock(true) or manual then return false end
		owned = true
		return true
	end,
	Release = release,
	Reset = function()
		manual = false
		release()
	end,
}

-- Own the deadline independently of the visible countdown and the farm loop.
local policy = require("@s/checks/key_policy")
local State = require("@s/state")

return function(screen)
	local expires = policy.Expires
	if expires == 0 then return true end

	local closed = false
	local pending
	screen.Destroying:Once(function()
		closed = true
		if pending then task.cancel(pending) pending = nil end
	end)

	local function check()
		pending = nil
		if closed or _G.atlas ~= screen or not screen.Parent then return false end
		local remaining = if type(expires) == "number" then expires - policy.now() else 0
		if remaining > 0 and remaining < math.huge then
			pending = task.delay(math.min(remaining, 1), check)
			return true
		end

		closed = true
		State.Active = false
		State.Context.Cancelled, State.Context.Cancelled2 = true, true
		-- Use the same teardown as a manual unload, including active flights,
		-- task cancellation, saving settings and closing connections.
		screen:Destroy()
		pcall(function()
			local en = require("@s/library/preferences").English()
			game:GetService("StarterGui"):SetCore("SendNotification", {
				Title = "Universe",
				Text = if en then "Key expired. Universe stopped." else "Срок ключа истёк. Universe остановлен.",
				Duration = 7,
			})
		end)
		return false
	end
	return check()
end

local Config = require("@s/core/config")
local State = require("@s/state")
local policy = require("@s/checks/key_policy")
local function allowed(screen)
	return screen.Parent and policy.Expires == 0 and State.Root and State.Root.Parent
end

return function(screen)
	if policy.Expires ~= 0 then
		return
	end
	local model, connection
	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		if model then
			model:Destroy()
			model = nil
		end
	end
	screen.Destroying:Once(stop)
	local function show(orbit)
		stop()
		if not allowed(screen) then
			return
		end
		local root = State.Root
		local center = root.Position
		local size = math.clamp(Config.State.flight_scale or 1, 1, 3)
		model = require("@s/movement/storm_shadow")(nil, nil, nil, { previewOnly = true, size = size })
		local elapsed = 0
		local function step(dt)
			elapsed += dt
			if not allowed(screen) or root ~= State.Root then
				stop()
				return
			end
			local t = math.min(1, elapsed / (if orbit then 4 else 2))
			local a = t * math.pi * 2
			local point = if orbit
				then center + Vector3.new(20 * math.cos(a), 9 + 3 * math.sin(2 * a), 20 * math.sin(a))
				else center + Vector3.new(-65 * (1 - t), 32 * (1 - t) + 1, -12)
			local direction = if orbit then Vector3.new(-math.sin(a), 0, math.cos(a)) else Vector3.new(65, -32, 0)
			model:PivotTo(CFrame.lookAt(point, point + direction) * CFrame.Angles(0, 0, if orbit then a else 0))
			if t >= 1 then
				stop()
				if not orbit then
					require("@s/movement/landing_fx")(point, Config.State.perf_light)
				end
			end
		end
		step(0)
		model.Parent = workspace
		connection = game:GetService("RunService").RenderStepped:Connect(step)
	end
	Config.OnChange("fun_fly", function()
		show(false)
	end)
	Config.OnChange("fun_orbit", function()
		show(true)
	end)
	Config.OnChange("fun_stop", stop)
	Config.OnChange("fun_burst", function()
		if allowed(screen) then
			require("@s/movement/landing_fx")(State.Root.Position, Config.State.perf_light)
		end
	end)
end

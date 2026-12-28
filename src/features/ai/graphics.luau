local Session = require("@s/features/ai/session")
-- Change only local, reversible properties. Leave particles and field
-- objects intact because the farm tasks use them to identify targets.
local Config = require("@s/core/config")
local Lighting = require("@s/services").Lighting

return function(screen)
	local saved = {}
	local connections = {}
	local function restore()
		for _, conn in connections do
			conn:Disconnect()
		end
		table.clear(connections)
		for _, item in saved do
			pcall(function()
				if item.target[item.key] == item.value then
					item.target[item.key] = item.old
				end
			end)
		end
		table.clear(saved)
	end
	local function set(target, key, value)
		pcall(function()
			local old = target[key]
			if old == value then
				return
			end
			target[key] = value
			table.insert(saved, { target = target, key = key, old = old, value = value })
		end)
	end
	local function effect(child)
		if
			child:IsA("BloomEffect")
			or child:IsA("DepthOfFieldEffect")
			or child:IsA("BlurEffect")
			or child:IsA("SunRaysEffect")
		then
			set(child, "Enabled", false)
		end
	end
	local function apply()
		restore()
		local low = Session.Limited(Config.State)
		if low or Config.State.perf_shadows then
			set(Lighting, "GlobalShadows", false)
		end
		if low or Config.State.perf_water then
			set(workspace.Terrain, "WaterWaveSize", 0)
			set(workspace.Terrain, "WaterWaveSpeed", 0)
			set(workspace.Terrain, "WaterReflectance", 0)
		end
		if low or Config.State.perf_post then
			for _, parent in { Lighting, workspace.CurrentCamera } do
				for _, child in parent:GetChildren() do
					effect(child)
				end
				table.insert(connections, parent.ChildAdded:Connect(effect))
			end
			table.insert(connections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(apply))
		end
	end
	for _, id in { "perf_shadows", "perf_water", "perf_post" } do
		Config.OnChange(id, apply)
	end
	Session.Performance.Refresh = apply
	screen.Destroying:Once(function()
		Session.Performance.Refresh = nil
		restore()
	end)
	apply()
end

const Config = require("@s/core/config")
const Utils = require("@s/library/utils")
const OnChange = require("@s/core/config").OnChange
const Listeners = require("@s/core/listeners")

const Hooks = require("@s/listeners/state").List
const Services = require("@s/services")
const Players = Services.Players
const Player = Services.LocalPlayer
const RunService = Services.RunService
const Lighting = Services.Lighting

const Remotes = require("@s/remotes")
const Websocket = require("@s/integrations/websocket")
const RBCMobsToggle = require("@s/listeners/functions/rbc_mobs")

OnChange("enable_websocket", Websocket.Connect)

OnChange("color", function(value)
	if type(value) == "string" then
		const color = Color3.fromHex(value)
		-- Migrate the previous default while preserving custom accents.
		Utils.SetMainColor(if color == Color3.fromRGB(125, 106, 192) then Utils.OriginalColor else color)
	end
end)

do -- Anti Lag
	OnChange("hide_bees", function(value)
		RBCMobsToggle(value or Config.State.roboparty or Config.State.roboparty_spawn or Config.State.rbc_enabled)
		const fn = Remotes.LocalBees

		if value and not Listeners.Get("hide_bees") then
			const conn = workspace.Bees.ChildAdded:Connect(function(v)
				RunService.Heartbeat:Wait()
				if Listeners.Get("hide_bees") and v.Parent == workspace.Bees then v:Destroy() end
			end)

			workspace.Bees:ClearAllChildren()
			Listeners.Add("hide_bees", conn)

			if not isfunctionhooked(fn) then
				hookfunction(fn, function() end)
				Hooks[fn] = true
			end
		elseif not value then
			Listeners.Disconnect("hide_bees")

			if Hooks[fn] and isfunctionhooked(fn) then
				restorefunction(fn)
				Hooks[fn] = nil

				--the game only makes the models when a bee spawns
				const LocalBees = (require :: any)((Remotes.LocalAnimation :: any).LocalBees)
				for _, bees in LocalBees.GetOwnerBeeArrays() do
					for _, bee in bees do
						if bee.Body and not bee.Body.Parent then
							LocalBees.CreateBody(bee)
						end
					end
				end
			end
		end
	end)

	OnChange("hide_flowers", function(value)
		if value then
			local flowers = workspace:FindFirstChild("Flowers")
			if flowers then
				require("@s/features/ai/field_plot").Capture(flowers)
				flowers:Destroy()
			end

			local fn = Remotes.UpdateFieldBoostParticles
			if not isfunctionhooked(fn) then
				hookfunction(fn, function() end)
			end
		end
	end)

	-- Keep the balloon bodies available to field navigation.
	local hiddenBalloons = setmetatable({}, {__mode="k"})
	local function hideBalloonPart(part)
		if part:IsA("BasePart") and hiddenBalloons[part] == nil then
			hiddenBalloons[part] = part.LocalTransparencyModifier
			part.LocalTransparencyModifier = 1
		end
	end
	OnChange("hide_balloons", function(value)
		Listeners.Disconnect("hidden_balloon_parts")
		if not value then
			for part, previous in hiddenBalloons do
				if part.Parent then part.LocalTransparencyModifier = previous end
			end
			table.clear(hiddenBalloons)
			return
		end
		local balloons = workspace.Balloons:FindFirstChild("FieldBalloons")
		if balloons then
			Listeners.Add("hidden_balloon_parts", balloons.DescendantAdded:Connect(hideBalloonPart))
			for _, part in balloons:GetDescendants() do hideBalloonPart(part) end
		end
	end)

	-- Do not block profile loading while another player is respawning.
	OnChange("hide_other_players", function(value)
		local function key(player: Player) return "hide_character_" .. player.UserId end
		if not value then
			Listeners.Disconnect("hide_other_players")
			Listeners.Disconnect("hide_player_removed")
			for _, player in Players:GetPlayers() do Listeners.Disconnect(key(player)) end
			return
		end
		if Listeners.Get("hide_other_players") then return end
		local function hide(player: Player)
			if player == Player then return end
			local function hideCharacter(character: Model)
				character:Destroy()
			end
			Listeners.Add(key(player), player.CharacterAdded:Connect(hideCharacter))
			if player.Character then hideCharacter(player.Character) end
		end
		Listeners.Add("hide_other_players", Players.PlayerAdded:Connect(hide))
		Listeners.Add("hide_player_removed", Players.PlayerRemoving:Connect(function(player)
			Listeners.Disconnect(key(player))
		end))
		for _, player in Players:GetPlayers() do hide(player) end
	end)

	OnChange("hide_bss_ui", function(value)
		Player.PlayerGui.ScreenGui.Enabled = not value
	end)

	OnChange("hide_main", function(value)
		if value and not Listeners.Get("hide_main") then
			const data = Remotes.Cache()
			data.Settings.PollenPopUps = false

			Remotes.Event.PlayerSettingsEvent("PollenPopUps", false)
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01

			workspace.Terrain.WaterWaveSize = 0
			workspace.Terrain.WaterWaveSpeed = 0
			workspace.Terrain.WaterReflectance = 0
			workspace.Terrain.WaterTransparency = 0

			Lighting.GlobalShadows = false
			Lighting.FogEnd = math.huge
			Lighting.FogStart = math.huge
			Lighting.Brightness = 0

			-- stylua: ignore
			Listeners.Add("hide_main", Lighting.Changed:Connect(function()
				Lighting.GlobalShadows = false
				Lighting.FogEnd = math.huge
				Lighting.FogStart = math.huge
				Lighting.Brightness = 0
			end))
		end
	end)
end
return true

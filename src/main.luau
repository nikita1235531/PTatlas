-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only

while not game:IsLoaded() do
	task.wait()
end

const Services = require("@s/services")
const Player = Services.LocalPlayer

Services.WaitWhile(function()
	const gui = Player.PlayerGui:FindFirstChild("LoadingScreenGui")
	const message = if gui then gui:FindFirstChild("LoadingMessage") else nil
	return not message or message:IsA("GuiObject") and message.Visible
end, 10)

-- A previous activation gate is waiting on its own BindableEvent. Closing
-- that gate releases the previous startup lock without approving the login.
if _G.loading then
	local gui = Player.PlayerGui
	local old = gui and gui:FindFirstChild("UniverseAccess")
	if not old or not old:IsA("ScreenGui") or not old:FindFirstChild("Backdrop") then return end
	old:Destroy()
	Services.WaitWhile(function() return _G.loading == true end, 2)
	if _G.loading then return end
end
_G.loading = true

local function initialize()
	if not require("@s/checks/key_gate")(Player) then
		return
	end

	if not require("@s/checks/executor_support")() then
		return
	end

	-- Flush the previous UI before reading its profile on a quick reload.
	local old = _G.atlas
	if old then
		old:Destroy()
		Services.WaitWhile(function()
			return _G.atlas == old
		end, 3)
	end

	--this also loads other config actions
	const LibraryConfigActions = require("@s/ui_config_actions")
	require("@s/movement/field").Load()

	const ConfigSchema = require("@s/ui_schema")
	const Config = require("@s/core/config")
	Config.GenerateDefaults(ConfigSchema)
	Config.GenerateDefaults(require("@s/ui_modals").Schemas)
	require("@s/utils/autoload").LoadPlayerConfig(require("@s/utils/config").LoadConfig)

	if require("@s/core/storage").Slot ~= "" and Config.State.perf_mode ~= "Multi-Instance" then
		Config.Set("perf_mode", "Multi-Instance")
	end

	const Title = require("@s/build_title")
	const Library = require("@s/library")(Title)
	Library:Load(ConfigSchema)
	LibraryConfigActions(Library)
	require("@s/library/features/studio")(Library)
	require("@s/library/features/palette_editor")(Library)
	require("@s/library/features/dashboard")(Library)
	local book=require("@s/library/features/wrapped")(Library)
	require("@s/library/features/cosmetics")(Library,book)
	require("@s/library/features/doctor")(Library)
	return Library
end

local ok, result = xpcall(initialize, function(err)
	return debug.traceback(tostring(err), 2)
end)
_G.loading = nil
if not ok then
	error(result, 0)
end
if not result then
	return
end
local Library = result
if not require("@s/checks/key_session")(Library.Screen) then
	return
end

const ClaimHive = require("@s/checks/hive")
ClaimHive()
if not require("@s/state").Active or _G.atlas ~= Library.Screen then
	return
end

require("@s/listeners/hooks")
require("@s/tasks/setup")
require("@s/features/night")(Library)
require("@s/integrations/storm_sync")(Library.Screen)
require("@s/tasks").Start(require("@s/features/atlas"))
require("@s/integrations/live")(Library.Screen)

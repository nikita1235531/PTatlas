local Config = require("@s/core/config")
local Log = require("@s/core/diagnostics")
local State = require("@s/state")
local Tasks = require("@s/core/tasks")
local Player = require("@s/services").LocalPlayer
local Text = require("@s/library/preferences").Text

return function(screen)
	local gui = game:GetService("GuiService")
	local teleport = game:GetService("TeleportService")
	local alive, pending, attempts = true, false, 0
	local connections = {}
	local function flush()
		local ok, err = Config.SaveConfig(true)
		if not ok then Log.Record("Config", err) end
	end
	screen.Destroying:Once(function()
		alive = false
		for _, c in connections do c:Disconnect() end
		Tasks.Cancel("diagnostics")
		flush()
	end)
	local function retry()
		if not alive or not Config.State.auto_rejoin or pending or attempts >= 3 then return end
		pending = true
		task.delay(3 * 2^attempts, function()
			if not alive or not Config.State.auto_rejoin then pending = false return end
			attempts += 1
			flush()
			local ok, err = pcall(teleport.Teleport, teleport, game.PlaceId, Player)
			if not ok then
				pending = false
				Log.Record("Teleport", err)
				retry()
			end
		end)
	end
	local supported, reason = pcall(function()
		table.insert(connections, teleport.TeleportInitFailed:Connect(function(player, _, message)
			if player == Player and pending and attempts > 0 then
				pending = false
				Log.Record("Teleport", message)
				retry()
			end
		end))
		table.insert(connections, gui.ErrorMessageChanged:Connect(function(message)
			if not Config.State.auto_rejoin or not message or message == "" then return end
			local ok, code = pcall(function() return gui:GetErrorCode().Value end)
			if not ok then Log.Record("Rejoin", code) return end
			if code == 266 or code == 277 or code == 279 then retry() end
		end))
	end)
	if not supported then Log.Record("Rejoin", reason) end
	Config.OnChange("diag_clear", Log.Clear)
	local status = Config.GetUpdateEvent("diag_status")
	local stats = Config.GetUpdateEvent("diag_stats")
	local rows = {}
	for i = 1, 30 do rows[i] = Config.GetUpdateEvent("diag_row_" .. i) end
	Tasks.Add("diagnostics", function()
		while alive do
			if State.SelectedTab and State.SelectedTab.Name == "Diagnostics" then
				local active = State.Task2 or State.Task1
				if status then status(Text("Task") .. " · " .. (if active then active.Name else Text("Idle"))) end
				if stats then stats(string.format("%s %d   ·   Lua %.1f MB", Text("Errors"), Log.Count(), gcinfo()/1024)) end
				for i, update in rows do update(Log.Line(i)) end
			end
			task.wait(1)
		end
	end)
end

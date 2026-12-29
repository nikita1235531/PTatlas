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
	local generation, inFlight = 0, false
	local function reset()
		generation += 1
		pending, inFlight, attempts = false, false, 0
	end
	local unsubscribe = Config.Subscribe("auto_rejoin", reset)
	screen.Destroying:Once(function()
		alive = false
		unsubscribe()
		for _, c in connections do c:Disconnect() end
		Tasks.Cancel("diagnostics")
		Config.SaveConfig(true)
	end)
	local function retry()
		if not alive or not Config.State.auto_rejoin or pending or attempts >= (if State.Night then 8 else 3) then return end
		pending = true
		local ticket = generation
		task.delay(math.min(120,3 * 2^attempts), function()
			if not alive or generation ~= ticket or not Config.State.auto_rejoin then return end
			if State.Night then
				if os.time()>=State.Night.deadline then pending=false return end
				State.Night.retries+=1
				if State.NightNetworkAlert then State.NightNetworkAlert() end
				if State.SaveNight then State.SaveNight() end
			end
			attempts += 1
			Config.SaveConfig(true)
			if not alive or ticket ~= generation then return end
			inFlight = true
			local ok, err = pcall(teleport.Teleport, teleport, game.PlaceId, Player)
			if not ok and ticket == generation and inFlight then
				pending, inFlight = false, false
				Log.Record("Teleport", err)
				retry()
			end
		end)
	end
	local lastAlert=-math.huge
	local function checkNetwork()
		local ok,code=pcall(function() return gui:GetErrorCode().Value end)
		if not ok then Log.Record("Rejoin",code) return end
		if code==266 or code==277 or code==279 then
			if State.DiscordEvent and os.clock()-lastAlert>60 then
				lastAlert=os.clock()
				State.DiscordEvent("network","Roblox · "..code)
			end
			if Config.State.auto_rejoin then retry() end
		end
	end
	State.CheckNightNetwork=checkNetwork
	State.ResetNightNetwork=reset
	local supported, reason = pcall(function()
		table.insert(connections, teleport.TeleportInitFailed:Connect(function(player, _, message)
			if player == Player and inFlight then
				pending, inFlight = false, false
				Log.Record("Teleport", message)
				retry()
			end
		end))
		table.insert(connections, gui.ErrorMessageChanged:Connect(function(message)
			if not message or message == "" then reset() return end
			checkNetwork()
		end))
	end)
	if not supported then Log.Record("Rejoin", reason) end
	Config.OnChange("diag_clear", Log.Clear)
	local status = Config.GetUpdateEvent("diag_status")
	local stats = Config.GetUpdateEvent("diag_stats")
	local rows, previous = {}, {}
	for i = 1, 30 do rows[i] = Config.GetUpdateEvent("diag_row_" .. i) end
	Tasks.Add("diagnostics", function()
		while alive do
			if State.SelectedTab and State.SelectedTab.Name == "Diagnostics" then
				local active = State.Task2 or State.Task1
				if status then status(Text("Task") .. " · " .. (if active then active.Name else Text("Idle"))) end
				if stats then stats(string.format("%s %d   ·   Lua %.1f MB", Text("Errors"), Log.Count(), gcinfo()/1024)) end
				for i, update in rows do
					local line = Log.Line(i)
					if line ~= previous[i] then update(line) previous[i] = line end
				end
			end
			task.wait(1)
		end
	end)
end

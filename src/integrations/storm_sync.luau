local services = require("@s/services")
local state = require("@s/state")
local config = require("@s/core/config")
local cfg = config.State
local digest = require("@s/utils/digest")
local begin = require("@s/movement/storm_shadow")
local prefs = require("@s/library/preferences")

return function(screen)
	local lastStatus
	local function status(en, ru)
		local text = "Storm · " .. (if prefs.English() then en else ru)
		if lastStatus == text then return end
		lastStatus = text
		local update = config.GetUpdateEvent("storm_status")
		if update then update(text) end
	end
	local api = WebSocket or websocket or (syn and syn.websocket)
	if not api or not api.connect or game.JobId == "" then
		status("Unavailable","Недоступно")
		return
	end
	local room = digest("Universe/Storm/v1/" .. game.PlaceId .. "/" .. game.JobId)
	if not room then return end
	local function tag(player)
		return digest("Universe/peer/v1/" .. game.JobId .. "/" .. string.format("%.0f", player.UserId))
	end
	local me = services.LocalPlayer
	local own = tag(me)
	if not own then return end
	local peers, visuals = {}, {}
	local function join(player)
		if player == me then return end
		local id = tag(player)
		if id then peers[id] = { player = player, expires = 0 } end
	end
	local function clear(id)
		local item = visuals[id]
		visuals[id] = nil
		if item then pcall(item.model.Close) end
	end
	local function leave(player)
		for id, peer in peers do
			if peer.player == player then
				clear(id)
				peers[id] = nil
			end
		end
	end
	local players = services.Players
	local added = players.PlayerAdded:Connect(join)
	local removed = players.PlayerRemoving:Connect(leave)
	for _,player in players:GetPlayers() do join(player) end

	local function render(id, peer, dt)
		local char = peer.player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local human = char and char:FindFirstChildOfClass("Humanoid")
		if not cfg.storm_show or not state.Root or not root or not human or human.Health <= 0
			or (root.Position - state.Root.Position).Magnitude > cfg.storm_range then
			clear(id)
			return
		end
		local item = visuals[id]
		if not item or item.char ~= char or item.root ~= root then
			clear(id)
			local model = begin(char, root.Position, root.CFrame.LookVector, {
				flight_model = "Storm Shadow", flight_scale = cfg.flight_scale,
				flight_fx = cfg.flight_fx and not cfg.perf_light,
			}, id)
			if not model then return end
			item = {
				model = model, char = char, root = root,
				pos = root.Position, trail = root.Position, heading = root.CFrame.LookVector,
			}
			visuals[id] = item
		end
		-- Replication can repeat a position, then briefly correct it backwards.
		-- Derive heading from the smoothed path, not the last pair of packets.
		local target = root.Position
		if dt > 0.3 or (target - item.pos).Magnitude > 64 then
			-- Never draw a flight across a teleport or a suspended render loop.
			item.pos, item.trail = target, target
			item.heading = root.CFrame.LookVector
		else
			item.pos = item.pos:Lerp(target, 1 - math.exp(-18 * dt))
			local travel = item.pos - item.trail
			if travel.Magnitude > 0.9 then item.heading = travel.Unit end
			item.trail = item.trail:Lerp(item.pos, 1 - math.exp(-9 * dt))
		end
		item.model.Move(item.pos, dt, item.heading)
	end

	local socket, endpoint, sent
	local deadline, ping = 0, 0
	local connecting = false
	local generation, retry, delay, pulse = 0, 0, 1, 0
	local function reset()
		generation += 1
		local old = socket
		socket, sent, connecting = nil, nil, false
		for id, peer in peers do
			peer.expires = 0
			clear(id)
		end
		if old then pcall(function() old:Close() end) end
	end
	local function failed()
		retry = os.clock() + delay
		delay = math.min(delay * 2, 30)
		reset()
		status("Retrying", "Повтор подключения")
	end
	local function connect(url)
		connecting = true
		deadline = os.clock() + 15
		local version = generation
		task.spawn(function()
			local ok, ws = pcall(api.connect, url .. "/v1/" .. room .. "/" .. own)
			if version ~= generation then
				if ok and ws then pcall(function() ws:Close() end) end
				return
			end
			if not ok or not ws then failed() return end
			socket, connecting = ws, false
			ping, deadline = os.clock() + 25, os.clock() + 40
			local attached = pcall(function()
				ws.OnClose:Connect(function()
					if socket == ws then failed() end
				end)
				ws.OnMessage:Connect(function(message)
					if socket ~= ws then return end
					if message == "p" then deadline = os.clock() + 40 return end
					if type(message) ~= "string" or #message ~= 65 then return end
					local id, flag = message:sub(1,64), message:sub(65)
					local peer = peers[id]
					if not peer then return end
					if flag == "1" then peer.expires = os.clock() + 3
					elseif flag == "0" then peer.expires = 0 clear(id) end
				end)
			end)
			if not attached then failed() return end
			delay = 1
			status("Connected", "Подключено")
		end)
	end
	local nextTick = 0
	local draw = services.RunService.RenderStepped:Connect(function(dt)
		local now = os.clock()
		for id, peer in peers do
			if peer.expires > now then
				if not pcall(render, id, peer, dt) then clear(id) end
			elseif visuals[id] then clear(id) end
		end
		if now < nextTick then return end
		nextTick = now + 0.1
		local url = if cfg.enable_websocket and cfg.storm_sync then (cfg.storm_url or ""):gsub("/+$","") else ""
		if url ~= endpoint then
			endpoint, delay, retry = url, 1, 0
			reset()
		end
		if url == "" then status("Off","Отключено") return end
		if url ~= "ws://127.0.0.1:8788" and not url:match("^wss://[%w%.%-]+$") then
			status("Check WSS URL","Проверь адрес WSS")
			return
		end
		if (connecting or socket) and now >= deadline then failed() return end
		if not socket then
			if not connecting and now >= retry then
				status("Connecting","Подключение")
				connect(url)
			end
			return
		end
		if now >= ping then
			ping = now + 25
			local ws = socket
			if not pcall(function() ws:Send("p") end) then
				if socket == ws then failed() end
				return
			end
			if ws ~= socket then return end
		end
		local flying = state.StormFlight == true
		if flying ~= sent or (flying and now >= pulse) then
			sent, pulse = flying, now + 1
			local ws = socket
			if not pcall(function() ws:Send(if flying then "1" else "0") end) and socket == ws then failed() end
		end
	end)
	screen.Destroying:Once(function()
		draw:Disconnect()
		added:Disconnect()
		removed:Disconnect()
		reset()
	end)
end

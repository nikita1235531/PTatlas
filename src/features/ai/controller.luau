local Services = require("@s/services")
local Player = Services.LocalPlayer
local Http = Services.HttpService
local Storage = require("@s/core/storage")
local Config = require("@s/core/config")
local cfg = Config.State
local Analytics = require("@s/features/ai/analytics")
local Session = require("@s/features/ai/session")
local remotes = require("@s/remotes")
local Buff = remotes.GetBuffInfo
local Text = require("@s/library/preferences").Text
local Format = require("@s/utils/format")
local num = Format.FormatNum
local path = Storage.Folder .. "/_farm_" .. Player.UserId .. ".json"
local nextSave, nextScan, nextReport, nextSelection = 0, 0, 0, 0
local loaded, writable, saved = false, true, false
local selected, suggestion = nil, nil

local function publish(key, value)
	local update = Config.GetUpdateEvent(key)
	if update then update(value) end
end

local function load()
	if loaded or not cfg.smart_memory then return end
	loaded = true
	writable = pcall(function()
		if not isfile(path) then return end
		local data = Http:JSONDecode(readfile(path))
		assert(Analytics.Restore(data, os.time(), Config.Sliders))
		Session.Restore(data.cells, os.clock(), Vector3.new)
		saved = true
	end)
	if not writable then warn("Universe: cannot read farm history, preserving original file") end
end
local function save()
	if not loaded or not writable or not cfg.smart_memory then return end
	saved = pcall(function()
		Analytics.Summary(os.time())
		local data = Analytics.Snapshot()
		data.cells = Session.Snapshot(os.clock())
		if not isfolder(Storage.Folder) then makefolder(Storage.Folder) end
		writefile(path, Http:JSONEncode(data))
	end)
end
local function hiveMode()
	local object = Player:FindFirstChild("Honeycomb")
	local hive = object and object.Value
	local cells = hive and hive:FindFirstChild("Cells")
	local bees = {}
	if cells then
		for _, cell in cells:GetChildren() do
			local kind = cell:FindFirstChild("CellType") or cell:FindFirstChild("BeeType")
			if kind and kind:IsA("StringValue") and kind.Value ~= "Empty" and kind.Value ~= "" then
				table.insert(bees, kind.Value)
			end
		end
	end
	return Analytics.Hive(bees)
end

local function report(now)
	local day, week, ranked, days, hours = Analytics.Summary(now)
	local function line(name, row)
		return name .. "   " .. num(row.honey) .. "  ·  " .. Format.FormatTime(row.seconds) .. "  ·  " .. num(row.picked)
	end
	publish("report_day", line(Text("24h"), day))
	publish("report_week", line(Text("7d"), week))
	local pct = math.round(100 * week.missed / math.max(1, week.picked + week.missed))
	publish("report_misses", Text("Expired · 7d") .. "   " .. num(week.missed) .. "  ·  " .. pct .. "%")
	publish("report_storage", Text(if not cfg.smart_memory then "Session only" elseif not writable then "History read error"
		elseif saved then "History saved" else "History unsaved"))
	local rows = {}
	for i, entry in ranked do
		table.insert(rows, i .. "  " .. Text(entry.name) .. "   " .. num(entry.rate) .. "  ·  " .. Format.FormatTime(entry.data.seconds))
	end
	publish("report_fields", if #rows > 0 then table.concat(rows, "\n") else Text("No field samples"))
	table.clear(rows)
	local step = if cfg.smart_hourly then 1 else 24
	for i, row in (if cfg.smart_hourly then hours else days) do
		table.insert(rows, line((i-1)*step .. "–" .. i*step .. Text("h ago"), row))
	end
	publish("report_daily", table.concat(rows, "\n"))
end

local pingAt = 0
local function tick(now, field, dt, honey, continuous)
	if now >= pingAt and Session.PickupWait then
		pingAt = now + 2
		local perf = Session.Performance
		local ok, ping = pcall(function() return Player:GetNetworkPing() end)
		if ok and type(ping)=="number" and ping>=0 and ping<5 then
			perf.Ping = if perf.Ping then perf.Ping*0.65 + ping*0.35 else ping
		else
			perf.Ping = nil
		end
		publish("pickup_latency", Text("Pickup wait") .. " · " .. math.round(Session.PickupWait(cfg)*1000) .. " ms")
	end
	local stamp = os.time()
	local boosted = field and (Buff(field .. " Boost") or Buff("Pop Star Aura") or Buff("Scorching Star Aura")
		or Buff("Gummy Star Aura") or Buff("Festive Blessing")) ~= nil
	Session.Stats.Boost = if boosted then field else nil
	local blue=cfg.ai_enabled and cfg.blue_strategy and cfg.ai_mode=="Blue Hive"
	local pop=blue and (Buff("Pop Star Aura") or Buff("Tidal Surge"))
	local tile=blue and remotes.GetBuffTile and remotes.GetBuffTile("Bubble Bloat")
	local bg=tile and tile.Obj and tile.Obj:FindFirstChild("BG")
	local bar=bg and bg:FindFirstChild("Bar")
	local amount=bar and bar:IsA("Frame") and math.round(bar.Size.Y.Scale*100)
	Session.Stats.BluePop=not not pop
	Session.Stats.BlueBubbles=blue and (pop~=nil and pop~=false or boosted or not amount or amount<cfg.blue_bloat)
	publish("blue_status",if blue then "Bloat "..(if amount then tostring(amount).."%" else "—")..(if pop then " · Pop Star" elseif boosted then " · Boost" else "") else "")
	if not field or not continuous then suggestion = nil end
	if field and continuous then
		local best = Analytics.Sample(stamp, field, honey, dt, cfg, boosted)
		suggestion = best and best.mode
		if best and cfg.smart_best and now >= nextSelection then
			nextSelection = now + 120
			Config.Set("ai_mode", best.mode)
			for _, k in Analytics.Keys do Config.Set(k, best.values[k]) end
		end
	end
	if cfg.ai_enabled and cfg.smart_hive and now >= nextScan then
		nextScan = now + 30
		selected = hiveMode()
		if selected and selected~=cfg.ai_mode then Config.Set("ai_mode", selected) end
	end
	local stats = Player.CoreStats
	local eta = Analytics.Forecast(if continuous and (cfg.smart_bag or cfg.smart_convert) then field else nil, stats.Pollen.Value, stats.Capacity.Value, dt)
	Session.Stats.ETA = eta
	Session.Stats.ETAField = field
	publish("report_bag", Text("Full in") .. "  " .. (if cfg.smart_bag and eta then Format.FormatTime(eta) else "—"))
	publish("report_minute", Text("Tokens per minute") .. "   " .. Analytics.Minute(stamp))
	publish("smart_status", Text(if cfg.smart_hive and not selected then "Waiting for hive" else cfg.ai_mode)
		.. (if cfg.smart_boost and boosted then "  ·  " .. Text("Boost active") else ""))
	publish("smart_trial", Text("Better preset") .. "  " .. (if suggestion then Text(suggestion) else "—"))
	if now >= nextSave then
		nextSave = now + (if cfg.perf_mode == "Multi-Instance" then 120 else 60)
		if cfg.autofarm then save() end
	end
	if now >= nextReport then
		nextReport = now + (if cfg.perf_slow then 12 else 5)
		report(stamp)
		local lines={}
		if field then
			for i,r in Session.TopRoutes(field,now,cfg) do
				if i>3 then break end
				table.insert(lines,string.format("%d,%d → %d,%d   %s",math.round(r.from.X),math.round(r.from.Z),math.round(r.to.X),math.round(r.to.Z),num(r.rate)))
			end
		end
		publish("route_rates",if #lines>0 then table.concat(lines,"\n") else "—")
	end
end

return {
	Start = function(screen)
		load()
		nextSave = os.clock() + 60
		screen.Destroying:Once(save)
		Config.OnChange("smart_hive", function() nextScan = 0 end)
		Config.OnChange("smart_hourly", function() nextReport = 0 end)
		Config.OnChange("smart_memory", function(value)
			if value then load() end
		end)
		screen.Destroying:Once(Config.Subscribe("autofarm", function(value)
			if not value then save() end
		end))
	end,
	Tick = tick,
}

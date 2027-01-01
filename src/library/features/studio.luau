local C = require("@s/core/config")
local cfg = C.State
local P = require("@s/library/preferences")
local Data = require("@s/library/features/studio_data")
local Hot = require("@s/library/features/shortcuts")
local Session = require("@s/features/ai/session")
local tokens = require("@s/features/ai/analytics").SessionTokens
local Metrics = require("@s/library/features/metrics")
local F = require("@s/utils/format")
local policy = require("@s/checks/key_policy")
local State = require("@s/state")
local player = require("@s/services").LocalPlayer
local T = require("@s/library/features/panel_kit").T
local function show(id, value)
	local update = C.GetUpdateEvent("studio_" .. id)
	if update then
		update(value)
	end
end
local function bind(id, fn)
	C.OnChange("studio_" .. id, fn)
end
local function copy(id, value)
	local ok = pcall(function()
		setclipboard(value)
	end)
	show(
		id,
		if ok
			then T("Скопировано", "Copied")
			else T("Буфер недоступен", "Clipboard unavailable")
	)
end
local colors = { "studio_canvas", "studio_surface", "studio_accent", "studio_text" }
local function code()
	local a = { "UNI1" }
	for _, k in colors do
		table.insert(a, (C.Values[k]:gsub("#", "")))
	end
	return table.concat(a, "-")
end
local function apply(s)
	local parts = Data.palette(s)
	if not parts then
		show("theme", T("Неверный код темы", "Invalid palette"))
		return
	end
	for i, k in colors do
		C.Set(k, parts[i])
	end
	C.Set("theme_field", false)
	C.Set("color", parts[3])
	C.Set("theme", "Custom")
	show("theme", T("Тема применена", "Applied"))
end
return function(ui)
	Hot.Init(ui)
	local user = tostring(player.UserId)
	local slot = "passport_" .. user
	local saved = P.Extra[slot]
	if type(saved) ~= "table" then
		saved = {}
		P.Extra[slot] = saved
	end
	for _, k in { "badges", "sessions", "logins" } do
		if type(saved[k]) ~= "table" then
			saved[k] = {}
		end
	end
	local stamp = os.time()
	local pickedBase, missedBase = 0, 0
	table.insert(saved.logins, 1, os.date("!%d.%m %H:%M", stamp) .. " UTC  ·  " .. (policy.ID or "—"))
	while #saved.logins > 4 do
		table.remove(saved.logins)
	end
	P.Save()
	show(
		"access",
		"UNI-" .. (policy.ID or "—") .. "\n" .. policy.countdown(policy.Expires or 0, policy.now(), not P.English())
	)
	show(
		"logins",
		T("Входы на устройстве", "Local sign-ins") .. "\n" .. table.concat(saved.logins, "\n")
	)
	bind("forget", function()
		local path = "Universe_" .. user .. "_" .. require("@s/core/storage").Slot .. ".key"
		local ok = pcall(function()
			if delfile and isfile(path) then
				delfile(path)
			else
				writefile(path, "")
			end
		end)
		show(
			"account",
			if ok
				then T("Автовход отключён", "Auto-login off")
				else T("Файл недоступен", "File unavailable")
		)
	end)
	local card = player.Name
	local function access()
		show(
			"access",
			"UNI-" .. (policy.ID or "—") .. "\n" .. policy.countdown(policy.Expires or 0, policy.now(), not P.English())
		)
	end
	C.OnChange("passport_copy", function()
		copy("device", card)
	end)
	bind("apply", function()
		apply(code())
	end)
	bind("copy", function()
		copy("theme", code())
	end)
	bind("import", function()
		apply(cfg.studio_code)
	end)
	bind("replay", function()
		C.RunAction("replay_start")
		if Hot.Replay then
			Hot.Replay()
		end
	end)
	local changes, undoing = {}, false
	local function history()
		local lines = {}
		for i = 1, math.min(5, #changes) do
			table.insert(lines, P.Text(Hot.Names[changes[i].id] or changes[i].id))
		end
		show("changes", if #lines == 0 then "—" else table.concat(lines, "\n"))
	end
	C.SetAudit(function(id, old, value)
		if
			undoing
			or old == nil
			or not Hot.Names[id]
			or id == "studio_code"
			or id:find("webhook")
			or id:find("url")
		then
			return
		end
		if changes[1] and changes[1].id == id and os.clock() - changes[1].at < 0.6 then
			changes[1].at = os.clock()
		else
			table.insert(
				changes,
				1,
				{ id = id, old = if type(old) == "table" then table.clone(old) else old, at = os.clock() }
			)
			if #changes > 32 then
				table.remove(changes)
			end
			history()
		end
	end)
	bind("undo", function()
		local change = table.remove(changes, 1)
		if not change then
			return
		end
		undoing = true
		local ok = pcall(C.Set, change.id, change.old)
		undoing = false
		if not ok then
			table.insert(changes, 1, change)
		end
		history()
	end)
	local presets =
		{ perf_mode = "BlueStacks", perf_auto = true, perf_light = true, reduce_motion = true, hud_compact = true }
	local backupKey = "beforeLight_" .. user .. "_" .. tostring(State.ActiveConfig)
	local previous = if type(P.Extra[backupKey]) == "table" then P.Extra[backupKey] else nil
	bind("light", function()
		if not previous then
			previous = { rail = P.Extra.rail, sky = P.Extra.sky }
			for id in C.Defaults do
				if presets[id] ~= nil or id:match("^perf_") then
					previous[id] = C.Values[id]
				end
			end
			P.Extra[backupKey] = previous
		end
		C.Set("perf_mode", "BlueStacks")
		for id, v in presets do
			if id ~= "perf_mode" then
				C.Set(id, v)
			end
		end
		P.Extra.rail, P.Extra.sky = true, false
		C.RunAction("studio_redraw")
		show("device", T("Облегчённый режим включён", "Light mode on"))
	end)
	bind("restore", function()
		if not previous then
			show("device", T("Нет снимка этой сессии", "No session snapshot"))
			return
		end
		if type(previous.perf_mode) == "string" then
			C.Set("perf_mode", previous.perf_mode)
		end
		for id in C.Defaults do
			if (presets[id] ~= nil or id:match("^perf_")) and type(previous[id]) == type(C.Defaults[id]) then
				C.Set(id, previous[id])
			end
		end
		P.Extra.rail, P.Extra.sky = previous.rail, previous.sky
		previous = nil
		P.Extra[backupKey] = nil
		C.RunAction("studio_redraw")
		show("device", T("Восстановлено", "Restored"))
	end)
	require("@s/integrations/studio_cloud")(show, code, apply)
	local gain, age, flush, lastJob, since = 0, 0, 0, nil, 0
	local sincePos
	local last = saved.sessions[1]
	local function comparisons()
		local lines = {}
		for _, row in saved.sessions do
			if
				type(row) == "table"
				and row.stamp ~= stamp
				and type(row.stamp) == "number"
				and type(row.elapsed) == "number"
				and row.elapsed > 0
				and type(row.gain) == "number"
			then
				table.insert(
					lines,
					os.date("!%d.%m %H:%M", row.stamp)
						.. " · "
						.. F.FormatNum(row.gain * 3600 / row.elapsed)
						.. T(" / ч", " / h")
				)
				if #lines >= 5 then
					break
				end
			end
		end
		show("sessions", if #lines == 0 then "—" else table.concat(lines, "\n"))
	end
	comparisons()
	local function checkpoint()
		if age < 60 then
			return
		end
		Data.record(saved.sessions, stamp, age, gain, tokens.missed - missedBase)
		P.Save()
	end
	ui.Screen.Destroying:Once(function()
		C.SetAudit(nil)
		checkpoint()
	end)
	Metrics.Bind(ui.Screen, function(_, _, earned, bag, elapsed, delta)
		access()
		if elapsed < age then
			checkpoint()
			last = saved.sessions[1]
			stamp = os.time()
			comparisons()
			gain, flush = 0, 0
			pickedBase, missedBase = tokens.picked, tokens.missed
		end
		age = elapsed
		gain += math.max(0, delta or 0)

		local misses = tokens.missed - missedBase
		local picked = tokens.picked - pickedBase
		local fps = math.round(Session.Performance.FPS)
		local grade = if fps < 1
			then "…"
			elseif fps < 28 then T("Низкая", "Low")
			elseif fps < 50 then T("Средняя", "Medium")
			else T("Высокая", "High")
		local ping, mem = 0, 0
		pcall(function()
			ping = math.round(player:GetNetworkPing() * 1000)
			mem = math.round(game:GetService("Stats"):GetTotalMemoryUsageMb())
		end)
		local job = State.Task2 or State.Task1
		local name = if job then job.Name else "—"
		local pos = State.Root and State.Root.Position
		if lastJob ~= name or not pos or not sincePos or (pos - sincePos).Magnitude > 2 or not cfg.autofarm then
			lastJob, since, sincePos = name, elapsed, pos
		end
		local stalled = elapsed - since > 20 and (name == "movetofield" or name == "token" or name == "flower")
		show(
			"perf",
			string.format("%d FPS   ·   %d MB   ·   %d ms\n%s", fps, mem, ping, cfg.perf_mode .. "  ·  " .. grade)
		)
		show(
			"job",
			name
				.. "  ·  "
				.. math.floor(elapsed - since)
				.. " s"
				.. (if stalled then T(" · Нет движения", " · No motion") else "")
		)
		local goals =
			{ { "Honey I", gain >= 1e6 }, { "Honey II", gain >= 1e9 }, { "Collector", picked >= 100 }, {
				"Marathon",
				elapsed >= 3600,
			} }
		local badges = {}
		for _, goal in goals do
			if goal[2] then
				saved.badges[goal[1]] = true
			end
			if saved.badges[goal[1]] then
				table.insert(badges, "★ " .. goal[1])
			end
		end
		card = "Universe  ·  "
			.. player.Name
			.. "\n"
			.. earned
			.. "  ·  "
			.. F.FormatTime(elapsed)
			.. "\n"
			.. T("Подборы", "Pickups")
			.. "  "
			.. picked
			.. "   ·   "
			.. T("Промахи", "Misses")
			.. "  "
			.. misses
		show("profile", card)
		show(
			"badges",
			if #badges > 0
				then table.concat(badges, "\n")
				else T("Цель · 100 подборов", "Goal · 100 pickups")
		)
		local goal = tonumber(cfg.studio_goal) or 0
		if not (goal >= 0 and goal < 1e40) then
			goal = 0
		end
		local rate, forecast, eta = Data.forecast(gain, elapsed, player.CoreStats.Honey.Value, goal, cfg.studio_hours)
		local compare = T("Сбор данных · 60 с", "Sampling · 60s")
		if rate then
			compare = F.FormatNum(rate) .. T(" / ч", " / h")
			if
				type(last) == "table"
				and type(last.elapsed) == "number"
				and last.elapsed > 0
				and type(last.gain) == "number"
			then
				local old = last.gain * 3600 / last.elapsed
				compare ..= "\n" .. T("Прошлая", "Previous") .. "  " .. F.FormatNum(old) .. (if old > 0
					then string.format("  %+.1f%%", (rate / old - 1) * 100)
					else "")
			end
		end
		show("compare", compare)
		show(
			"forecast",
			if forecast
				then T("Прогноз +", "Forecast +") .. F.FormatNum(forecast) .. "\n" .. T(
					"До покупки",
					"To goal"
				) .. "  " .. (if eta then (if eta > 1e9 then "> 30y" else F.FormatTime(eta)) else "—")
				else "—"
		)
		show(
			"advice",
			if fps > 0 and fps < 27
				then T("Снизь эффекты интерфейса", "Reduce UI effects")
				elseif picked + misses >= 20 and misses / (picked + misses) > 0.15 then T(
					"Включи адаптацию к пингу",
					"Enable ping adaptation"
				)
				elseif bag > 0.95 then T(
					"Проверь порог конвертации",
					"Check conversion threshold"
				)
				else T("Нет предупреждений", "No warnings")
		)
		if age < 60 and next(saved.badges) and flush == 0 then
			P.Save()
			flush = 1
		end
		if elapsed - flush >= 60 then
			flush = elapsed
			checkpoint()
		end
	end)
end

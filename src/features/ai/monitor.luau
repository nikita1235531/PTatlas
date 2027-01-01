-- Scheduler counters measure active callbacks, not successful kills or rewards.
local rows, notices = {}, {}
local M = { rows = rows }
-- Separate from queue statistics so even short callbacks are represented.
-- Durations include yields. A parent task can overlap its child tasks.
local samples={}
function M.sample(name,elapsed,ok)
	local r=samples[name]
	if not r then
		r={name=name,runs=0,total=0,peak=0,errors=0}
		samples[name]=r
	end
	r.runs+=1
	r.total+=elapsed
	r.peak=math.max(r.peak,elapsed)
	if not ok then r.errors+=1 end
end
function M.snapshot(peak)
	local list={}
	for _,r in samples do table.insert(list,table.clone(r)) end
	local key=if peak then "peak" else "total"
	table.sort(list,function(a,b)
		return if a[key]==b[key] then a.name<b.name else a[key]>b[key]
	end)
	return list
end
function M.reset() table.clear(samples) end
local wasNight, dayStart, dayLength, lastNotice
function M.record(name, elapsed, ok, picked, honey)
	M.sample(name,elapsed,ok)
	if ok and elapsed < 0.003 and picked == 0 and (honey or 0) <= 0 then
		return
	end
	local r = rows[name] or { runs = 0, time = 0, errors = 0, picked = 0 }
	rows[name] = r
	r.runs += 1
	r.time += elapsed
	r.honey = (r.honey or 0) + math.max(0, honey or 0)
	r.picked += picked
	if not ok then
		r.errors += 1
	end
end
function M.skip(name, reason, now, night)
	local key = name .. reason
	if now < (notices[key] or 0) then
		return
	end
	notices[key] = now + 60
	if night then night.skipped=(night.skipped or 0)+1 end
	M.last = { name = name, reason = reason, at = now }
end
function M.night(night, now)
	if wasNight == true and not night then
		dayStart = now
	end
	if wasNight == false and night and dayStart then
		local length = now - dayStart
		if length >= 60 then
			dayLength = length
		end
	end
	wasNight = night
	if not night and dayStart and dayLength and now < dayStart + dayLength then
		return dayStart + dayLength - now
	end
end
function M.update(cfg, state, manager, services, publish, text, format, remotes, number)
	local now = os.clock()
	local night = services.Lighting.ClockTime >= 19 or services.Lighting.ClockTime <= 5
	local eta = M.night(night, now)
	local last = M.last
	if last and last ~= lastNotice and now - last.at < 3 then
		lastNotice = last
		if cfg.skip_notices and state.Notify and now >= (M.nextNotice or 0) then
			M.nextNotice = now + 12
			pcall(state.Notify, last.name, text(last.reason), { Type = "info" })
		end
	end
	if not state.SelectedTab or state.SelectedTab.Name ~= "AI" then
		return
	end
	local active = state.Task1
	local list = {}
	for _, job in manager.Queue do
		if
			manager.EnabledTasks[job.Name]
			and job ~= active
			and job.Name ~= "menus"
			and (job.Name ~= "nightmatch" or night)
			and (not state.Night or require("@s/features/night_policy").allowed(state.Night, job.Name, os.time(), cfg))
		then
			table.insert(list, job.Name)
			if #list >= 6 then
				break
			end
		end
	end
	publish(
		"queue_now",
		(if active and not cfg.reduce_motion and not cfg.perf_light then ({"◴ ","◷ ","◶ ","◵ "})[math.floor(now)%4+1] else "")..text("Now") .. "   " .. (active and active.Name or "—") .. (state.Task2 and " / " .. state.Task2.Name or "")
	)
	publish("queue_next", text("Next checks") .. "\n" .. (cfg.autofarm and table.concat(list, " → ") or "—"))
	publish(
		"queue_skip",
		last and last.name .. " · " .. text(last.reason) .. " · " .. format(math.floor(now - last.at)) or "—"
	)
	publish(
		"queue_night",
		if night
			then text("Night now")
			elseif eta then text("Next night") .. " ≈ " .. format(math.ceil(eta))
			else text("Waiting for cycle")
	)
	local name = "Night Memory Match"
	local toy = workspace.Toys:FindFirstChild(name)
	local cooldown = toy and (toy:FindFirstChild("Cooldown") or toy:FindFirstChild("PlaytimeCooldown"))
	local remaining
	if cooldown then
		local data = remotes.Cache()
		local play = cooldown.Name == "PlaytimeCooldown"
		local stamp = if play then remotes.StatTools.GetTotalPlaytime(data, true) else workspace:GetServerTimeNow()
		local times = if play then data.ToyPlaytimes else data.ToyTimes
		if stamp then
			remaining = math.ceil(cooldown.Value - stamp + ((times and times[name]) or 0))
		end
	end
	publish(
		"queue_match",
		name
			.. " · "
			.. (
				if not remaining
					then "—"
					elseif remaining > 0 then format(remaining)
					elseif state.Bees < 30 then "30 🐝"
					elseif night then text("Ready")
					else text("Next night")
			)
	)
	table.clear(list)
	for key, r in rows do
		table.insert(
			list,
			string.format(
				"%s   %d / %.1f / %d%s",
				key,
				r.runs,
				r.time,
				r.errors,
				if r.time >= 1 and (r.honey > 0 or r.picked > 0)
					then string.format(" · %s / %.1f", number(60 * r.honey / r.time), 60 * r.picked / r.time)
					else ""
			)
		)
	end
	table.sort(list)
	publish("queue_stats", if #list > 0 then table.concat(list, "\n") else "—")
end
return M

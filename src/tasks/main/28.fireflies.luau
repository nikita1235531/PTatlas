local Manager = require("@s/core/manager")
local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Field = require("@s/movement/field")
local available = require("@s/features/quest_fields").IsAvailable
local flight = require("@s/movement/pathfinding/route_tween")
local Walk = require("@s/movement/token_walk")
local records = require("@s/listeners/state").Items.TokensIdMap
local Services = require("@s/services")
local Remotes = require("@s/remotes")
local night = require("@s/features/toys").NightOpen
local retry = setmetatable({}, { __mode = "k" })
-- NPCBees reuses a model across landings. Track the spot, not just the model.
local visited = setmetatable({}, { __mode = "k" })
local tracks = setmetatable({}, { __mode = "k" })
local landings = {}
local missed = setmetatable({}, { __mode = "k" })
local held, dropUntil, nextTrip, nextScan, lingerUntil = nil, 0, 0, 0, 0
local function remember(pos, field, now)
	for _, spot in landings do
		if spot.field == field and (spot.pos - pos).Magnitude < 2 then
			spot.time = now
			return
		end
	end
	table.insert(landings, { pos = pos, field = field, time = now })
	if #landings > 32 then
		table.remove(landings, 1)
	end
end
local function reset()
	State.FireflyWaitUntil = nil
	held, dropUntil, nextTrip, nextScan, lingerUntil = nil, 0, 0, 0, 0
	table.clear(missed)
	table.clear(tracks)
	table.clear(landings)
	table.clear(visited)
	table.clear(retry)
end

local flat = Vector3.new(1, 0, 1)

local function position(obj)
	if not obj or not obj.Parent then
		return nil
	end
	if obj:IsA("BasePart") then
		return obj.Position
	end
	if obj:IsA("Attachment") then
		return obj.WorldPosition
	end
	if obj:IsA("Model") then
		local body = obj:FindFirstChild("Body") or obj.PrimaryPart
		if body and body:IsA("BasePart") then
			return body.Position
		end
		if obj:FindFirstChildWhichIsA("BasePart", true) then
			return obj:GetPivot().Position
		end
	end
end

local function allowed(field)
	return field and not (cfg.fireflies_fields_bl or {})[field] and available(field)
end

-- Only extrapolate after two consistent velocity samples. Never tween to a guess.
local function observe(obj, p, now)
	local prev = tracks[obj]
	if prev and now - prev.time < 0.05 then
		return
	end
	local sample = { pos = p, time = now }
	tracks[obj] = sample
	if not prev then
		return
	end
	local dt = now - prev.time
	if dt > 0.85 then
		return
	end
	local v = (p - prev.pos) / dt
	sample.airborne = math.abs(v.Y) > 6
	local horizontal = v * flat
	local speed = horizontal.Magnitude
	if speed < 3 or speed > 80 or math.abs(v.Y) > 65 then
		return
	end
	sample.velocity = horizontal
	if not prev.velocity or prev.velocity.Unit:Dot(horizontal.Unit) < 0.85 then
		return
	end
	local lead = math.clamp(cfg.fireflies_lead or 650, 150, 1500) / 1000
	if v.Y < -2 and State.FieldPosition then
		lead = math.clamp((p.Y - State.FieldPosition.Y) / -v.Y, 0.08, lead)
	end
	local velocity = horizontal * 0.65 + prev.velocity * 0.35
	return p + velocity * math.min(lead, 24 / velocity.Magnitude), velocity
end

local function choose(origin, now)
	local candidates, flights = {}, {}
	local current = Field.Find(origin)
	local function consider(obj)
		local p = position(obj)
		if not p then
			return
		end
		local aim, velocity = observe(obj, p, now)
		local previous = visited[obj]
		if previous and (p - previous).Magnitude > 10 then
			visited[obj] = nil
		end
		if aim and cfg.fireflies_predict ~= false and now < lingerUntil and current and allowed(current) then
			local goal = Vector3.new(aim.X, origin.Y, aim.Z)
			if Field.Find(goal) == current and (goal - origin).Magnitude <= 42 and math.abs(p.Y - origin.Y) < 35 then
				table.insert(flights, { pos = goal, v = velocity })
			end
		end
		local field = Field.Find(p)
		if not allowed(field) then
			return
		end
		local zone = workspace.FlowerZones:FindFirstChild(field)
		if not zone or math.abs(p.Y - zone.Position.Y) > 12 then
			return
		end
		if tracks[obj].velocity or tracks[obj].airborne then
			return
		end
		local target = Vector3.new(p.X, zone.Position.Y, p.Z)
		if current == field then
			remember(target, field, now)
		end
		local miss = retry[obj]
		if miss and miss.untilTime > now and ((target - miss.pos) * flat).Magnitude < 3 then
			return
		end
		local last = visited[obj]
		if last and ((target - last) * flat).Magnitude < 3 then
			return
		end
		table.insert(candidates, { obj = obj, field = field, pos = target })
	end
	local function scan(folder, group)
		for _, obj in folder:GetChildren() do
			local name = obj.Name:lower()
			if not group and name == "fireflies" then
				scan(obj, true)
			elseif name:match("^firefly") or group and (obj:IsA("Model") or obj:IsA("BasePart")) then
				consider(obj)
			end
		end
	end
	for _, name in { "NPCBees", "FlyingEntities", "Fireflies", "Particles", "Happenings" } do
		local folder = workspace:FindFirstChild(name)
		if folder then
			scan(folder, name == "Fireflies")
		end
	end
	-- Prefer a compact group on the current field over an isolated landing.
	local best, score = nil, math.huge
	for _, c in candidates do
		local cost = (c.pos - origin).Magnitude
		if held == c.field then
			cost -= 35
		end
		local neighbors = 0
		for _, other in candidates do
			if other ~= c and other.field == c.field and (other.pos - c.pos).Magnitude < 14 then
				neighbors += 1
				if neighbors == 3 then
					break
				end
			end
		end
		cost -= neighbors * 5
		if cost < score then
			best, score = c, cost
		end
	end
	if best or #flights == 0 then
		return best
	end
	local goal, count, bestDistance = nil, 0, math.huge
	for _, f in flights do
		local group, n = f.pos, 1
		for _, other in flights do
			if f ~= other and (f.pos - other.pos).Magnitude < 16 and f.v:Dot(other.v) > 0 then
				group += other.pos
				n += 1
			end
		end
		local center = group / n
		local distance = (center - origin).Magnitude
		if n > count or n == count and distance < bestDistance then
			goal, count, bestDistance = center, n, distance
		end
	end
	if goal and Field.Find(goal) == current then
		return nil, goal
	end
end

-- Universe receives collectible IDs from its listener, including hidden tokens.
local function isMoon(t)
	return t.PriorityName == "Moon Charm" or t.Icon == "rbxassetid://2306224708"
end

local function pickup(now, root, hum)
	local field = Field.Find(root.Position)
	if not allowed(field) then
		return
	end
	for i = #landings, 1, -1 do
		local spot = landings[i]
		if now - spot.time > 8 or field ~= spot.field then
			table.remove(landings, i)
		end
	end
	if held ~= field and #landings == 0 then
		return
	end
	local best, score, origin = nil, math.huge, nil
	for id, t in records do
		if t.Collected or not t.Bucket1 or not t.Bucket1[id] then
			continue
		end
		if (t.Field or Field.Find(t.Position)) ~= field then
			continue
		end
		local miss = missed[t]
		if miss and miss.after > now then
			continue
		end
		local moon = isMoon(t)
		local spot = if moon and held == field then t.Position else nil
		if not spot then
			for _, landing in landings do
				if
					(not t.Born or t.Born >= landing.time - 1)
					and (t.Position - landing.pos).Magnitude <= (cfg.fireflies_radius or 17)
				then
					spot = landing.pos
					break
				end
			end
		end
		if not spot then
			continue
		end
		local distance = (t.Position - root.Position).Magnitude
		if not Walk.Reachable(t, distance, hum.WalkSpeed, now) then
			continue
		end
		local cost = distance - (if moon then 300 elseif t.Rare then 55 else 45)
		if cost < score then
			best, score, origin = id, cost, spot
		end
	end
	return best, origin
end

local function collect(ctx, id, spot, running)
	local t = records[id]
	local field = Field.Find(State.Root.Position)
	if not t or not allowed(field) then
		return
	end
	ctx.Loot, ctx.Loot2, ctx.IgnoreField = true, true, true
	ctx.Origin, ctx.DropOrigin, ctx.Range = spot, spot, cfg.fireflies_radius or 17
	if not isMoon(t) then
		Walk.Collect(ctx, t.Position, t.Bucket1, id)
		return
	end
	-- Follow the live token until the collect listener confirms it or it expires.
	local root, hum = State.Root, State.Humanoid
	local deadline = os.clock() + 2
	while
		running()
		and night()
		and allowed(field)
		and Field.Find(root.Position) == field
		and records[id] == t
		and not t.Collected
		and t.Bucket1[id]
		and (not t.End or t.End > os.clock())
	do
		if (t.Field or Field.Find(t.Position)) ~= field then
			break
		end
		if os.clock() >= deadline then
			local second = missed[t] ~= nil
			missed[t] = { after = os.clock() + (if second then 4 else 0.1) }
			break
		end
		local delta = (t.Position - root.Position) * flat
		hum:Move(delta / math.max(delta.Magnitude, hum.WalkSpeed * 0.08, 0.01), false)
		Services.RunService.Heartbeat:Wait()
	end
	if State.Humanoid == hum then
		hum:Move(Vector3.zero, false)
	end
end

Manager.Add("fireflies", function(ctx)
	local now = os.clock()
	if not cfg.fireflies or not cfg.autofarm then
		return true
	end
	if not night() or Remotes.InRoboRound() then
		if nextScan ~= 0 or held or next(tracks) then
			reset()
		end
		return true
	end
	local stats = Services.LocalPlayer.CoreStats
	local function full()
		return cfg.convert_honey
			and stats.Capacity.Value > 0
			and stats.Pollen.Value >= stats.Capacity.Value * (cfg.convert_honey_at or 100) / 100
	end
	if full() then
		return true
	end
	if held and (not allowed(held) or not workspace.FlowerZones:FindFirstChild(held)) then
		reset()
	end
	if held and cfg.fireflies_hold == false and now >= lingerUntil then
		held, lingerUntil, nextScan = nil, 0, 0
		table.clear(landings)
	end
	if now < nextScan then
		return held == nil
	end
	nextScan = now + (if held then 0.2 else 0.4)
	local root, hum = State.Root, State.Humanoid
	local function running()
		return State.Active
			and cfg.autofarm
			and cfg.fireflies
			and State.Root == root
			and State.Humanoid == hum
			and hum.Health > 0
			and not full()
			and not ctx.Cancelled
			and not ctx.Cancelled2
			and not Remotes.InRoboRound()
	end
	if not running() then
		return false
	end
	local fly, goal = choose(root.Position, now)
	local id, spot = pickup(now, root, hum)
	if id then
		collect(ctx, id, spot, running)
		nextScan = os.clock() + 0.1
		return false
	end
	if held and now < dropUntil and fly and fly.field ~= held then
		return false
	end
	if not fly then
		if not held then
			return true
		end
		if Field.Find(root.Position) ~= held then
			if now >= nextTrip then
				local target = held
				nextTrip = now + 2
				local arrived = flight.ToField(workspace.FlowerZones:FindFirstChild(target).Position, function()
					return running() and night() and allowed(target)
				end)
				if not arrived then
					nextTrip = os.clock() + 3
				elseif held == target then
					Field.Set(target)
				end
			end
			return false
		end
		if not goal then
			State.FireflyWaitUntil = now + 0.5
		end
		if goal and hum.WalkSpeed > 0 then
			local delta = (goal - root.Position) * flat
			if delta.Magnitude > 3 then
				local step = math.min(0.16, (delta.Magnitude - 2) / hum.WalkSpeed)
				local point = root.Position + delta.Unit * step * hum.WalkSpeed
				if Field.Find(point) == Field.Find(root.Position) then
					hum:Move(delta.Unit, false)
					task.wait(step)
					if State.Humanoid == hum then
						hum:Move(Vector3.zero, false)
					end
				end
			end
		end
		return false
	end
	if State.Console then
		State.Console.Status(true, "Fireflies", fly.field)
	end
	if Field.Find(root.Position) ~= fly.field then
		if now < nextTrip then
			return false
		end
		nextTrip = now + 2
		local arrived = flight.ToField(fly.pos, function()
			return running() and night() and allowed(fly.field)
		end)
		if not running() or not night() or not allowed(fly.field) then
			return false
		end
		if not arrived and Field.Find(root.Position) ~= fly.field then
			nextTrip = os.clock() + 3
			retry[fly.obj] = { pos = fly.pos, untilTime = nextTrip }
			return false
		end
		dropUntil = os.clock() + 1
	end
	Field.Set(fly.field)
	local start = os.clock()
	held = fly.field
	lingerUntil = if cfg.fireflies_hold == false then start + (cfg.fireflies_wait or 12) else math.huge
	remember(fly.pos, held, start)
	nextScan = 0
	local close = false
	local best, progress, sideUntil = math.huge, start, 0
	while running() and night() and os.clock() - start < 3 do
		local p = position(fly.obj)
		if not p or math.abs(p.Y - fly.pos.Y) > 12 or (p - fly.pos).Magnitude > 14 or not allowed(fly.field) then
			break
		end
		local delta = (p - root.Position) * flat
		local d = delta.Magnitude
		if d <= 1.35 and math.abs(p.Y - root.Position.Y) < 8 then
			fly.pos = Vector3.new(p.X, fly.pos.Y, p.Z)
			close = true
			break
		end
		if hum.WalkSpeed <= 0 or d > 150 then
			break
		end
		local tickNow = os.clock()
		if d < best - 0.3 then
			best, progress = d, tickNow
		end
		if tickNow - progress > 0.65 then
			if sideUntil > 0 or d < 1 then
				break
			end
			sideUntil, progress = tickNow + 0.18, tickNow
		end
		local direction = delta / math.max(d, hum.WalkSpeed * 0.08)
		if tickNow < sideUntil then
			local side = Vector3.new(-direction.Z, 0, direction.X)
			if Field.Find(root.Position + side * 4) == fly.field then
				direction = side
			end
		end
		hum:Move(direction, false)
		Services.RunService.Heartbeat:Wait()
	end
	if State.Humanoid == hum then
		hum:Move(Vector3.zero, false)
	end
	if close then
		visited[fly.obj] = fly.pos
	else
		retry[fly.obj] = { pos = fly.pos, untilTime = os.clock() + 1.5 }
	end
	if not running() then
		return false
	end

	-- A landing can vanish on the same frame as contact. Wait for delayed drops.
	local contact = os.clock()
	if not close and ((root.Position - fly.pos) * flat).Magnitude > 2 then
		return false
	end
	dropUntil = contact + 1
	remember(fly.pos, fly.field, contact)
	-- Sample the departure during the drop delay so a flying swarm is not lost.
	local quiet = contact + 0.48
	local sampleAt = contact + 0.16
	while running() and night() and os.clock() - contact < 4 do
		local t = os.clock()
		local id, spot = pickup(t, root, hum)
		if id then
			collect(ctx, id, spot, running)
			quiet = os.clock() + 0.24
		elseif t >= quiet then
			break
		elseif t >= sampleAt then
			local other = choose(root.Position, t)
			if other then
				break
			end
			sampleAt = t + 0.16
		end
		task.wait(0.08)
	end
	nextScan = 0
	return false
end, false, { "Passive" })

local function refresh()
	reset()
	Manager.EnabledTasks.fireflies = cfg.fireflies
	if State.Task1 and State.Task1.Name == "fireflies" then
		State.Context.Cancelled = true
		State.Context.Cancelled2 = true
	end
end
Config.Subscribe("fireflies", refresh)
Config.Subscribe("fireflies_fields_bl", refresh)
Config.Subscribe("fireflies_hold", refresh)
Config.Subscribe("autofarm", refresh)
refresh()
return nil

local Manager = require("@s/core/manager")
local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Field = require("@s/movement/field")
local available = require("@s/features/quest_fields").IsAvailable
local Movement = require("@s/movement")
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
local function reset()
	table.clear(tracks)
	table.clear(landings)
	table.clear(visited)
	table.clear(retry)
end
local nextScan, lingerUntil = 0, 0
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
		if not zone or math.abs(p.Y - zone.Position.Y) > 10 then
			return
		end
		if tracks[obj].velocity or tracks[obj].airborne then
			return
		end
		local target = Vector3.new(p.X, zone.Position.Y, p.Z)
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
	for _, name in { "NPCBees", "Fireflies", "Particles", "Happenings" } do
		local folder = workspace:FindFirstChild(name)
		if folder then
			scan(folder, name == "Fireflies")
		end
	end
	-- Prefer a compact group on the current field over an isolated landing.
	local best, score = nil, math.huge
	for _, c in candidates do
		local cost = (c.pos - origin).Magnitude
		if current and current ~= c.field then
			cost += 18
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

local function pickup(now, root, hum, urgentOnly)
	while landings[1] and now - landings[1].time > 6 do
		table.remove(landings, 1)
	end
	if #landings == 0 then
		return
	end
	local best, cost, spot = nil, math.huge, nil
	for id, t in records do
		if not t.Born or t.Born < landings[1].time - 1 or t.Collected or not t.Bucket1 or not t.Bucket1[id] then
			continue
		end
		local source
		for _, landing in landings do
			local delta = t.Position - landing.pos
			if
				landing.field == State.FieldName
				and t.Born >= landing.time - 1
				and math.abs(delta.Y) <= 9
				and (delta * flat).Magnitude <= (cfg.fireflies_radius or 24)
			then
				source = landing
				break
			end
		end
		if not source then
			continue
		end
		local distance = (t.Position - root.Position).Magnitude
		if distance > 40 or not Walk.Reachable(t, distance, hum.WalkSpeed, now) then
			continue
		end
		local moon = t.PriorityName == "Moon Charm" or t.Icon == "rbxassetid://2306224708"
		if urgentOnly and not moon and not t.Rare and distance > 8 then
			continue
		end
		local weight = distance - (if moon then 60 elseif t.Rare then 35 else 0)
		if t.End and t.End - now - distance / math.max(1, hum.WalkSpeed) < 1 then
			weight -= 12
		end
		if weight < cost then
			best, cost, spot = id, weight, source.pos
		end
	end
	return best, spot
end

local function collect(ctx, id, spot)
	local token = records[id]
	ctx.Loot, ctx.Loot2, ctx.IgnoreField = true, true, true
	ctx.Origin, ctx.DropOrigin, ctx.Range = spot, spot, cfg.fireflies_radius or 24
	return Walk.Collect(ctx, token.Position, token.Bucket1, id)
end

Manager.Add("fireflies", function(ctx)
	local now = os.clock()
	if not cfg.fireflies or not cfg.autofarm then
		return true
	end
	if not night() or Remotes.InRoboRound() then
		if lingerUntil ~= 0 or next(tracks) then
			reset()
		end
		lingerUntil = 0
		return true
	end
	if now < nextScan and (lingerUntil == 0 or now < lingerUntil) then
		return lingerUntil == 0
	end
	nextScan = now + (if now < lingerUntil then 0.2 else 0.6)
	local stats = Services.LocalPlayer.CoreStats
	if cfg.convert_honey and stats.Capacity.Value > 0 and stats.Pollen.Value >= stats.Capacity.Value then
		return true
	end
	local root, hum = State.Root, State.Humanoid
	local function running()
		return State.Active
			and cfg.autofarm
			and cfg.fireflies
			and State.Root == root
			and State.Humanoid == hum
			and hum.Health > 0
			and not ctx.Cancelled
			and not ctx.Cancelled2
			and not Remotes.InRoboRound()
	end
	if not running() then
		return false
	end
	local fly, goal = choose(root.Position, now)
	if now < lingerUntil then
		local id, spot = pickup(now, root, hum, fly ~= nil or goal ~= nil)
		if id then
			collect(ctx, id, spot)
			nextScan = 0
			return false
		end
	end
	if not fly then
		if now >= lingerUntil then
			lingerUntil = 0
			return true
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
	Field.Set(fly.field)
	if Field.Find(root.Position) ~= fly.field or (root.Position - fly.pos).Magnitude > 36 then
		local arrived = Movement.Move(fly.pos, fly.field)
		if not running() then
			return false
		end
		if not arrived and (root.Position - fly.pos).Magnitude > 36 then
			retry[fly.obj] = { pos = fly.pos, untilTime = os.clock() + 6 }
			nextScan = 0
			return false
		end
	end
	-- Keep ordinary field farming suspended while the swarm relocates.
	local start = os.clock()
	if lingerUntil == 0 then
		lingerUntil = start + (cfg.fireflies_wait or 12)
	end
	nextScan = 0
	local close = false
	local best, progress, sideUntil = math.huge, start, 0
	while running() and night() and os.clock() - start < 3 do
		local p = position(fly.obj)
		if not p or math.abs(p.Y - fly.pos.Y) > 10 or (p - fly.pos).Magnitude > 14 or not allowed(fly.field) then
			break
		end
		local delta = (p - root.Position) * flat
		local d = delta.Magnitude
		if d <= 1.35 and math.abs(p.Y - root.Position.Y) < 8 then
			fly.pos = Vector3.new(p.X, fly.pos.Y, p.Z)
			close = true
			break
		end
		if hum.WalkSpeed <= 0 or d > 45 then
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
	lingerUntil = contact + (cfg.fireflies_wait or 12)
	table.insert(landings, { pos = fly.pos, field = fly.field, time = contact })
	if #landings > 6 then
		table.remove(landings, 1)
	end
	-- Sample the departure during the drop delay so a flying swarm is not lost.
	local quiet = contact + 0.48
	local sampleAt = contact + 0.16
	while running() and night() and os.clock() - contact < 4 do
		local t = os.clock()
		local id, spot = pickup(t, root, hum)
		if id then
			collect(ctx, id, spot)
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
	nextScan, lingerUntil = 0, 0
	reset()
	Manager.EnabledTasks.fireflies = cfg.fireflies
	if State.Task1 and State.Task1.Name == "fireflies" then
		State.Context.Cancelled = true
		State.Context.Cancelled2 = true
	end
end
Config.Subscribe("fireflies", refresh)
Config.Subscribe("fireflies_fields_bl", refresh)
refresh()
return nil

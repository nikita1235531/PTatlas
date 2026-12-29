const Types = require("@s/types")
const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State

const State = require("@s/state")
const Context = State.Context
const Remotes = require("@s/remotes")
const Services = require("@s/services")
const Player = Services.LocalPlayer
const PreRender = Services.RunService.PreRender

const Farm = require("@s/tasks").Farm
const Field = require("@s/movement/field")
const Walk = require("@s/movement/walk")
const Loot = require("@s/features/loot")
const Fight = require("@s/features/fight")
const Runes = require("@s/features/runes")
const Steer = require("@s/features/steer")
const Climb = require("@s/features/climb")
const Own = require("@s/features/anomaly_state")

const MAX_SECONDS = 420
const LOOT_SECONDS = 25
const LOOT_QUIET = 2.5
const MICRO_COOLDOWN = 5

--how far from a shoot or bramble the flowers still count for it
const PLANT_RANGE = 14
const ROSE_RANGE = 22
const THORN_RADIUS = 11
const WAVE_RADIUS = 7
const BEAM_RADIUS = 12

const SPRING_RISE = 34
const CLIMB_TRIES = 6
const CLIMB_WAIT = 4

type Hazard = Steer.Hazard
type Game = (folder: Instance, info: Own.Info) -> boolean

const function log(...: unknown)
	assert(State.Console).Log(...)
end

const function number(instance: Instance, name: string): number?
	const value = instance:GetAttribute(name)
	return if type(value) == "number" then value else nil
end

const function server_time(): number
	return workspace:GetServerTimeNow()
end

const function bag_full(): boolean
	const stats = Player.CoreStats
	return stats.Pollen.Value >= stats.Capacity.Value * 0.98
end

--- Nothing counts with a full bag. False when it has to go home for it.
const function empty_bag(): boolean
	if not StateConfig.convert_honey or not bag_full() then
		return true
	end

	const data = Remotes.Cache()
	const times = data.PlayerActiveTimes
	const now = server_time()
	const last = times["Micro-Converter"]

	if last and now - last < MICRO_COOLDOWN then
		return true
	end

	if
		StateConfig.convert_instant
		and StateConfig.convert_allowed_instants and StateConfig.convert_allowed_instants["Micro Converter"]
		and (data.Eggs["Micro-Converter"] or 0) > 0
	then
		Remotes.Event.PlayerActivesCommand({ Name = "Micro-Converter" })
		times["Micro-Converter"] = now
		return true
	end
	return false
end

const function still_in(field: string): boolean
	return Field.Find(State.Root.Position) == field
end

--- Everything that is not the minigame itself: getting there, converting, sprinklers.
const function prepare(field: string, origin: Vector3): boolean
	if not still_in(field) or not empty_bag() then
		Farm({ Origin = origin, Range = PLANT_RANGE, IgnoreFlower = true })
		return false
	end
	return true
end

--sunflower beams ---------------------------------------------------------------------------------

type Path = { Start: number, Points: { { number } } }

const paths: { [Instance]: { Text: string, Path: Path? } } = {}

--- "start;x,z,seconds;x,z,seconds": the way a beam goes while it is enraged.
const function read_path(beam: Instance): Path?
	const text = beam:GetAttribute("RagePath")
	if type(text) ~= "string" or text == "" then
		return nil
	end

	const cached = paths[beam]
	if cached and cached.Text == text then
		return cached.Path
	end

	const parts = string.split(text, ";")
	const start = tonumber(parts[1])
	const points: { { number } } = {}
	for i = 2, #parts do
		const values = string.split(parts[i], ",")
		const x, z, t = tonumber(values[1]), tonumber(values[2]), tonumber(values[3])
		if x and z and t then
			table.insert(points, { x, z, t })
		end
	end

	const path: Path? = if start and #points >= 2 then { Start = start, Points = points } else nil
	paths[beam] = { Text = text, Path = path }
	return path
end

const function path_spot(path: Path, elapsed: number, y: number): Vector3
	const points = path.Points
	for i = 2, #points do
		const a, b = points[i - 1], points[i]
		if elapsed <= b[3] then
			const span = b[3] - a[3]
			const k = if span > 0 then math.clamp((elapsed - a[3]) / span, 0, 1) else 1
			return Vector3.new(a[1] + (b[1] - a[1]) * k, y, a[2] + (b[2] - a[2]) * k)
		end
	end
	const last = points[#points]
	return Vector3.new(last[1], y, last[2])
end

const function beam_at(beam: Instance): ((t: number) -> Vector3)?
	const pos = beam:GetAttribute("Pos")
	if typeof(pos) ~= "Vector3" then
		return nil
	end

	const now = server_time()
	const vel_value = beam:GetAttribute("Vel")
	const vel = if typeof(vel_value) == "Vector3" then vel_value else Vector3.zero
	const age = math.clamp(now - (number(beam, "At") or now), 0, 0.3)
	const path = read_path(beam)
	const rage = number(beam, "Rage") or 0

	if path then
		const elapsed = now - path.Start
		const last = path.Points[#path.Points][3]
		if elapsed >= 0 and (elapsed <= last or rage == 2) then
			return function(t)
				return path_spot(path, elapsed + t, pos.Y)
			end
		end
	end
	return function(t)
		return pos + vel * (age + t)
	end
end

const function play_beams(folder: Instance, info: Own.Info): boolean
	const field = info.Field
	const size, center = assert(State.FieldSize), assert(State.FieldPosition)

	while folder.Parent and server_time() <= info.End + 10 do
		if not Fight.Running() then
			return false
		end

		const good = number(folder, "Good") or 1
		const good_beam = folder:FindFirstChild(`Beam{good}`)
		const good_at = if good_beam then beam_at(good_beam) else nil
		if not good_beam or not good_at then
			PreRender:Wait()
			continue
		end
		if not prepare(field, good_at(0)) then
			PreRender:Wait()
			continue
		end

		const hazards: { Hazard } = {}
		for _, beam in folder:GetChildren() do
			if beam == good_beam or string.sub(beam.Name, 1, 4) ~= "Beam" or beam:GetAttribute("On") ~= true then
				continue
			end

			const at = beam_at(beam)
			--a dark one is off, but it comes back at the same place with its next shot
			const pulse = number(beam, "PulseAt") or 0
			const until_pulse = pulse - server_time()
			if at and (beam:GetAttribute("Dark") ~= true or until_pulse > 0 and until_pulse < 1.5) then
				table.insert(hazards, { At = at, Radius = number(beam, "Radius") or BEAM_RADIUS })
			end
		end

		--aims at where the beam is in a moment, because walking there takes a moment
		Steer.Step(good_at(0.25), number(good_beam, "Radius") or BEAM_RADIUS, hazards, size / 2, center)
	end
	return true
end

--rose brambles -----------------------------------------------------------------------------------

const function plant_position(model: Instance): Vector3?
	for _, name in { "Top", "Platform", "Stalk" } do
		const part = model:FindFirstChild(name)
		if part and part:IsA("BasePart") then
			return part.Position
		end
	end
	const part = model:FindFirstChildWhichIsA("BasePart", true)
	return if part then part.Position else nil
end

const function pick_bramble(folder: Instance, rose: Vector3, current: Instance?): (Instance?, Vector3?)
	const pos = State.Root.Position
	local best: Instance?, best_pos: Vector3?
	local best_score = -math.huge

	for _, bramble in folder:GetChildren() do
		const at = if bramble:GetAttribute("State") == "Up" then plant_position(bramble) else nil
		if not at then
			continue
		end

		const done = (number(bramble, "Meter") or 0) / math.max(number(bramble, "Need") or 1, 1)
		--the ones close to the rosebud are the most dangerous for it
		local score = -Fight.FlatDistance(at, rose) - Fight.FlatDistance(at, pos) * 0.4 + done * 30
		if bramble:GetAttribute("Tenacious") == true then
			--it heals all others
			score += 45
		end
		if bramble:GetAttribute("Writhing") == true then
			score += 25
		end
		if bramble == current then
			score += 15
		end

		if score > best_score then
			best, best_pos, best_score = bramble, at, score
		end
	end
	return best, best_pos
end

const function play_brambles(folder: Instance, info: Own.Info): boolean
	const field = info.Field
	const size, center = assert(State.FieldSize), assert(State.FieldPosition)
	const rose = info.Centre or center
	local target: Instance?

	while folder.Parent and server_time() <= info.End + 10 do
		if not Fight.Running() then
			return false
		end

		const bramble, at = pick_bramble(folder, rose, target)
		target = bramble
		const goal = at or rose
		if not prepare(field, goal) then
			PreRender:Wait()
			continue
		end

		const hazards: { Hazard } = {}
		const now = server_time()

		for id, pulse in info.Pulses do
			if now > pulse.End then
				info.Pulses[id] = nil
				continue
			end
			const source = folder:FindFirstChild(`Bramble{id}`)
			const spot = if source then plant_position(source) else nil
			if spot then
				table.insert(hazards, {
					At = function()
						return spot
					end,
					Radius = THORN_RADIUS,
					From = pulse.Start - now,
					Until = pulse.End - now,
				})
			end
		end

		for id, wave in info.Waves do
			if now > wave.Start + wave.Dist / wave.Speed then
				info.Waves[id] = nil
				continue
			end
			table.insert(hazards, {
				At = function(t: number)
					return wave.From + wave.Dir * math.max(0, now + t - wave.Start) * wave.Speed
				end,
				Radius = WAVE_RADIUS,
				From = wave.Start - now,
				Until = wave.Start + wave.Dist / wave.Speed - now,
			})
		end

		Steer.Step(goal, if bramble then PLANT_RANGE else ROSE_RANGE, hazards, size / 2, center)
	end
	return true
end

--bamboo shoots -----------------------------------------------------------------------------------

const function read_platform(shoot: Instance): Climb.Platform?
	const part = shoot:FindFirstChild("Platform")
	if shoot:GetAttribute("Solid") ~= true or not part or not part:IsA("BasePart") then
		return nil
	end
	--a cylinder that stands on its side: X is the height of it
	return {
		Center = part.Position,
		Top = part.Position.Y + part.Size.X / 2,
		Radius = part.Size.Y / 2,
	}
end

const function read_platforms(folder: Instance): { Climb.Platform }
	const list: { Climb.Platform } = {}
	for _, shoot in folder:GetChildren() do
		const platform = read_platform(shoot)
		if platform then
			table.insert(list, platform)
		end
	end
	table.sort(list, function(a: Climb.Platform, b: Climb.Platform)
		return a.Top < b.Top
	end)
	return list
end

const function jump_height(): number
	const humanoid = State.Humanoid
	return if humanoid.UseJumpPower
		then humanoid.JumpPower * humanoid.JumpPower / (2 * workspace.Gravity)
		else humanoid.JumpHeight
end

--- The next one is always the lowest that is higher, or the highest that can be reached when `skip` is set.
const function next_platform(list: { Climb.Platform }, top: number, rise: number, skip: boolean): Climb.Platform?
	local found: Climb.Platform?
	for _, platform in list do
		if platform.Top > top + 0.75 and platform.Top - top <= rise then
			found = platform
			if not skip then
				break
			end
		end
	end
	return found
end

const function climb(folder: Instance, info: Own.Info, skip: boolean): boolean
	const function running(): boolean
		return Fight.Running() and server_time() <= info.End + 10 and folder.Parent ~= nil and info.Status ~= "Claimed"
	end

	local top = Climb.Feet()
	local rise = jump_height() - 0.1
	local from_ground = true

	while running() do
		const platform = next_platform(read_platforms(folder), top, rise, skip)
		if not platform then
			break
		end
		if not Climb.Hop(platform, from_ground, running) then
			return info.Status == "Claimed"
		end
		top, rise, from_ground = platform.Top, SPRING_RISE, false
	end

	--on the highest one now, the reward floats above it
	const reward = info.TokenPos
	const start = os.clock()
	while reward and not from_ground and running() and os.clock() - start < 3 do
		const pos = State.Root.Position
		const offset = Vector3.new(reward.X - pos.X, 0, reward.Z - pos.Z)
		if Climb.Grounded() and reward.Y - pos.Y > 3 then
			Walk.Jump()
		end
		State.Humanoid:Move(if offset.Magnitude > 0.5 then offset.Unit else Vector3.zero, false)
		PreRender:Wait()
	end
	return info.Status == "Claimed"
end

--- The shoot to grow next: the one that is the closest to being done.
const function pick_shoot(folder: Instance, current: Instance?): (Instance?, Vector3?)
	const pos = State.Root.Position
	local best: Instance?, best_pos: Vector3?
	local best_score = -math.huge

	for _, shoot in folder:GetChildren() do
		const need = number(shoot, "Need") or 0
		const at = if shoot:GetAttribute("Locked") ~= true and need > 0 then plant_position(shoot) else nil
		if not at then
			continue
		end

		local score = (number(shoot, "Meter") or 0) / need * 60 - Fight.FlatDistance(at, pos)
		if shoot == current then
			score += 20
		end
		if score > best_score then
			best, best_pos, best_score = shoot, at, score
		end
	end
	return best, best_pos
end

const function play_shoots(folder: Instance, info: Own.Info): boolean
	const field = info.Field
	const size, center = assert(State.FieldSize), assert(State.FieldPosition)
	local target: Instance?
	local tries, retry_at = 0, 0

	while folder.Parent and server_time() <= info.End + 10 do
		if not Fight.Running() then
			return false
		end

		const shoot, at = pick_shoot(folder, target)
		target = shoot

		const time_left = info.End - server_time()
		const open = info.Status == "Unlocked" or not shoot or time_left < 20
		if
			open
			and info.Status ~= "Claimed"
			and info.TokenUp
			and tries < CLIMB_TRIES
			and os.clock() > retry_at
			and #read_platforms(folder) > 0
			and still_in(field)
		then
			tries += 1
			if climb(folder, info, tries > 3) then
				log("Got the reward on top of the Bamboo Shoots")
			end
			retry_at = os.clock() + CLIMB_WAIT
			continue
		end

		const goal = at or center
		if prepare(field, goal) then
			Steer.Step(goal, if shoot then PLANT_RANGE else ROSE_RANGE, {}, size / 2, center)
		else
			PreRender:Wait()
		end
	end
	return true
end

----------------------------------------------------------------------------------------------------

const games: { [string]: { Id: string, Name: string, Play: Game } } = {
	["Sunflower Field"] = { Id = "anomaly_beams", Name = "Sunflower Beams", Play = play_beams },
	["Rose Field"] = { Id = "anomaly_brambles", Name = "Rose Brambles", Play = play_brambles },
	["Bamboo Field"] = { Id = "anomaly_shoots", Name = "Bamboo Shoots", Play = play_shoots },
}

const done: { [Instance]: boolean? } = setmetatable({}, { __mode = "k" }) :: any

Manager.Add("anomalies", function()
	if Fight.InRobo() then
		return true
	end

	for field, entry in games do
		const folder = Runes.GetAnomaly(field)
		if
			not folder
			or done[folder]
			or not Config.Values[entry.Id]
			or not Field.FieldNames[field]
			or not StateConfig.anomalies_others and not Own.IsMine(field)
		then
			continue
		end

		assert(State.Console).Status(nil, "Playing", entry.Name)
		Field.Set(field, true)
		const info = Own.Get(field)
		const start = os.clock()

		if not still_in(field) then
			--walks there and places the sprinklers
			Farm({ IgnoreFlower = true } :: Types.Context)
			return false
		end

		if not entry.Play(folder, info) then
			return false
		end
		table.clear(paths)
		done[folder] = true

		if Fight.Running() and os.clock() - start < MAX_SECONDS then
			Loot(field, LOOT_SECONDS, LOOT_QUIET)
		end
		return false
	end
	return not Context.Cancelled
end, nil, { "Passive" })

const function refresh()
	const enabled = StateConfig.anomaly_beams or StateConfig.anomaly_brambles or StateConfig.anomaly_shoots
	if enabled then
		Own.Start()
	end
	Manager.Cancel("anomalies", enabled, State.Task1, "Cancelled", true)
end

refresh()
for _, id in { "anomaly_beams", "anomaly_brambles", "anomaly_shoots", "anomalies_others" } do
	Config.OnChange(id, refresh)
end
return nil

const Config = require("@s/core/config").State
const Types = require("@s/types")
const Items = require("@s/listeners/state").Items

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const RunService = Services.RunService
const Player = Services.LocalPlayer
const WaitWhile = Services.WaitWhile

const Remotes = require("@s/remotes")
const Shops = require("@s/movement/shops")

const Pathfind = require("@s/movement/pathfinding").Pathfind
const Walk = require("@s/movement/walk")
const Stopped = Walk.Stopped

const MenuTask = require("@s/tasks/main/2.menus")
const DoDialog = MenuTask.DoDialog
const Dialog = MenuTask.Dialog

const CAVE_RANGE = 500
const JUMP_POS = Vector3.new(-2, 0, 8)

const params = RaycastParams.new()
params.FilterDescendantsInstances = { workspace.Cave }
params.FilterType = Enum.RaycastFilterType.Include

local GummyLeave: () -> boolean
local MoveToGlueDispenser: (Vector3) -> boolean

--todo pathfinding to glue dispenser > use cannon
--todo if glider is active, disable it
--todo use glider for movement

const function Move(waypoint: Vector3, name: string?, waypoints: { Types.Waypoint }?, skip_cave_exit: boolean?): boolean
	if name == "Glue Dispenser" or name == "Gummy Mask" or name == "Gummyballer" then
		return MoveToGlueDispenser(waypoint)
	end

	const outside = (waypoint - Shops.GummyBearShop).Magnitude >= CAVE_RANGE
	if outside and (not skip_cave_exit or Config.route_tween) and not GummyLeave() then
		return false
	end

	const root = State.Root
	if Config.route_tween then
		-- Never fly across the portal boundary, even for an unnamed target.
		if outside ~= ((root.Position - Shops.GummyBearShop).Magnitude >= CAVE_RANGE) then return false end
		return Pathfind(waypoint, name)
	end
	if (root.Position - waypoint).Magnitude > 9 then
		if not Pathfind(waypoint, name, waypoints) then
			return false
		end

		WaitWhile(function()
			return root.AssemblyLinearVelocity.Magnitude > 0.1
		end, 2)

		if (root.Position - waypoint).Magnitude > 9 then
			return false
		end
	end
	return true
end

-- The lair is a separate map above the playfield. Enter via Gummy Bee.
MoveToGlueDispenser = function(waypoint: Vector3): boolean
	const character = State.Character
	const humanoid = State.Humanoid
	const root = State.Root

	if (root.Position - waypoint).Magnitude > CAVE_RANGE then
		const claimer = workspace.Toys:FindFirstChild("Gummy Bee Claimer")
		const platform = if claimer then claimer:FindFirstChild("Platform") else nil

		if
			not platform
			or not platform:IsA("BasePart")
			or not Move(platform.Position + JUMP_POS, "Gummy Bee Claimer", nil, true)
		then
			return false
		end

		const now = workspace:GetServerTimeNow()
		const last = Remotes.Cache().PlayerActiveTimes.Gumdrops
		local cooldown = if type(last) == "number" then math.clamp(2 - (now - last), 0, 2) else 0

		while cooldown > 0 and not Stopped(humanoid) do
			cooldown -= RunService.Heartbeat:Wait()
		end

		if not Walk.WaitUntilLanded(character, humanoid) then
			return false
		end

		Walk.Jump()
		const end_time = os.clock() + 4

		while not Items.GummyBee and os.clock() < end_time and RunService.Heartbeat:Wait() do
			if Stopped(humanoid) then
				return false
			end
		end

		if not Items.GummyBee or Stopped(humanoid) or Context.Cancelled or State.Root ~= root
			or (root.Position - platform.Position).Magnitude > 20 then return false end
		const drops = Remotes.Cache().Eggs.Gumdrops or 0
		if drops < 1 or require("@s/features/economy").Protected(Config,"Gumdrops",drops) then return false end
		Remotes.Event.PlayerActivesCommand({
			Name = "Gumdrops",
		})

		if
			not WaitWhile(function()
				return not Stopped(humanoid) and (root.Position - waypoint).Magnitude > CAVE_RANGE
			end, 4) or Stopped(humanoid)
		then
			return false
		end

		if not Walk.WaitUntilLanded(character, humanoid) then
			return false
		end
	end

	if Context.Cancelled or State.Root ~= root or (root.Position - waypoint).Magnitude > CAVE_RANGE then return false end
	return Walk.WalkTo(humanoid, root, waypoint, 8, true)
end

GummyLeave = function(): boolean
	if (State.Root.Position - Shops.GummyBearShop).Magnitude >= CAVE_RANGE then
		return true
	end

	if table.find(Remotes.Cache().Accessories, "Gummy Mask") then
		const npc = workspace.NPCs["Gummy Bear"]
		if not Move(npc.Platform.Position, "Gummy Bear", nil, true) then
			return false
		end

		-- stylua: ignore start
		Remotes.Button("NPCs", nil, Player, npc)
		const visible = WaitWhile(function() return not Dialog.Visible end, 4)
		-- stylua: ignore end

		if not visible then
			return false
		end

		const root = State.Root
		const ok = DoDialog()

		if not ok then
			return false
		end

		if
			not WaitWhile(function()
				return (root.Position - npc.Platform.Position).Magnitude < CAVE_RANGE
			end, 4)
		then
			return false
		end
	else
		State.Humanoid.Health = 0
		if not State.WaitForRespawn() then return false end
		task.wait(1)
	end

	return not Context.Cancelled
end

const CLOUD_BOOSTS = {
	"Cloud Boost",
	"Cloud Boost+",
}

const function FarmParticle<K, V>(
	target: Vector3 | BasePart,
	range: number,
	bucket: ({ [K]: V? } | Types.TokenBucket)?,
	id: K?,
	remove: boolean?,
	collect: boolean?,
	moving: boolean?,
	cloud: boolean?
): boolean
	const root = State.Root
	const humanoid = State.Humanoid

	const range_sq = range * range
	const start = os.clock()

	local last, walking = root.Position, nil
	local stuck = 0
	const sweeping = State.Task2 and State.Task2.Name == "flower" and not Context.Avoid
	local frameTime = 1/60
	local cloudWait: number? = nil
	const initial = if bucket and id then bucket[id] else nil
	local function finish(success: boolean)
		if State.Humanoid == humanoid then humanoid:Move(Vector3.zero, false) end
		return success
	end
	local bestGap, progress = math.huge, start

	while true do
		if State.Root ~= root or State.Humanoid ~= humanoid or humanoid.Health <= 0 or os.clock()-start > 20 then return finish(false) end
		if Context.Cancelled or Context.Cancelled2 or bucket and id and (not initial or bucket[id] ~= initial) then
			return finish(false)
		end

		const player_pos = root.Position
		const pos = if moving then target.Position else target

		if Context.BalloonFarm and not require("@s/features/ai/under")(pos) then return finish(false) end
		if moving and State.FarmArea and not require("@s/features/atlas/inside")(Context, State, pos) then return finish(false) end
		const dx = pos.X - player_pos.X
		const dz = pos.Z - player_pos.Z
		const distance = dx * dx + dz * dz

		if distance < range_sq then
			if cloud then
				const now = workspace:GetServerTimeNow()
				for _, v in CLOUD_BOOSTS do
					const started = Remotes.GetBuffInfo(v)
					if started and now - started < 1 then
						cloud = nil
						break
					end
				end

				if not (walking and distance > 9) then
					walking = nil
					humanoid:Move(Vector3.zero, false)
					cloudWait = cloudWait or os.clock()
					if os.clock() - cloudWait > 3 then return finish(false) end
					RunService.Heartbeat:Wait()
					continue
				end
			else
				if collect and id then
					Items.PreciseCollected[id] = true
				elseif remove and bucket and id then
					bucket[id] = nil
				end

				return finish(true)
			end
		end

		walking = true
		local heading = Vector3.new(dx,0,dz).Unit
		const gap = math.sqrt(distance)
		if Config.ai_enabled and Config.smooth_run and not Context.Avoid and not Context.BalloonFarm
			and not State.FarmArea and gap > math.max(3, humanoid.WalkSpeed * math.max(frameTime * 1.5, Config.turn_ms / 2000)) then
			heading = require("@s/movement/steer")(humanoid.MoveDirection, heading, frameTime, Config.turn_ms)
		end
		if sweeping or not moving then
			if gap < bestGap - 0.2 then
				bestGap, progress = gap, os.clock()
			elseif os.clock() - progress > 0.55 then
				return finish(false)
			end
		end
		-- Slow down on short approaches, including non-flower pickups.
		heading *= math.min(1, gap / math.max(1, humanoid.WalkSpeed * frameTime))
		humanoid:Move(heading,false)
		const dt = RunService.PreRender:Wait()
		frameTime = math.clamp(dt, 1/240, 0.25)

		if os.clock() - start > 0.2 and (root.Position - last).Magnitude < 0.1 then
			stuck += math.min(dt, 0.1)
			if stuck > 0.25 then
				return finish(false)
			end
		else
			last = root.Position
			stuck = 0
		end
	end
end

return {
	Move = Move,
	GummyLeave = GummyLeave,
	FarmParticle = FarmParticle,
}

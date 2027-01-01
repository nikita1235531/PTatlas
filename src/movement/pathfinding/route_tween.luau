-- A single destination, even when a caller has cached a multi-stop path.
const Types = require("@s/types")
const State = require("@s/state")
const Config = require("@s/core/config").State
const Step = require("@s/services").RunService.PreSimulation
const Stopped = require("@s/movement/walk").Stopped

local restore: ((boolean) -> ())?

const function run(character: Model, humanoid: Humanoid, root: BasePart, path: Types.Path, _first: number, last: number, flightValid: (() -> boolean)?, redirect: ((Vector3) -> Vector3?)?): boolean
	local finished = false
	local visual = nil
	local landing: Vector3?
	local airborne=false
	const function valid()
		return not finished and State.Active and State.Character == character and State.Root == root and State.Humanoid == humanoid
			and character.Parent ~= nil and root.Parent == character and humanoid.Parent == character
			and not root.Anchored and not Stopped(humanoid)
			and (if flightValid then flightValid() else Config.route_tween)
	end
	if restore or not valid() then return false end

	const original: { [BasePart]: boolean } = {}
	const rotate = humanoid.AutoRotate
	local clearFrame = root.CFrame
	local added: RBXScriptConnection?
	const function remember(part: Instance)
		if visual then visual.Hide(part) end
		if part:IsA("BasePart") and original[part] == nil then
			original[part] = part.CanCollide
		end
	end
	const function place(frame: CFrame)
		root.AssemblyAngularVelocity = Vector3.zero
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = frame
	end

	const overlap = OverlapParams.new()
	overlap.FilterDescendantsInstances = { character }
	overlap.RespectCanCollide = true
	overlap.CollisionGroup = root.CollisionGroup
	overlap.MaxParts = 1

	const function clear()
		if #workspace:GetPartsInPart(root, overlap) ~= 0 then return false end
		for part, enabled in original do
			if enabled and part ~= root and part.Parent == character
				and #workspace:GetPartsInPart(part, overlap) ~= 0 then return false end
		end
		return true
	end

	const function travel()
		const floor = RaycastParams.new()
		floor.FilterDescendantsInstances = { character }
		floor.RespectCanCollide = true
		floor.CollisionGroup = root.CollisionGroup
		const leg = character:FindFirstChild("Left Leg")
		const height = humanoid.HipHeight + root.Size.Y / 2
			+ (if leg and leg:IsA("BasePart") and humanoid.RigType == Enum.HumanoidRigType.R6 then leg.Size.Y else 0)

		humanoid:Move(Vector3.zero, false)
		humanoid.AutoRotate = false
		for _, part in character:GetDescendants() do remember(part) end
		added = character.DescendantAdded:Connect(remember)

		local position = root.Position
		local forward = root.CFrame.LookVector * Vector3.new(1, 0, 1)
		forward = if forward.Magnitude > 0.001 then forward.Unit else -Vector3.zAxis
		clearFrame = CFrame.lookAt(position, position + forward)
		do
			local target = path[last].Position
			-- A destination may be specified on the floor instead of at hip height.
			local hit = workspace:Raycast(target + Vector3.yAxis, -Vector3.yAxis * (height + 1), floor)
			if hit and hit.Normal.Y > 0.6 then
				target = Vector3.new(target.X, math.max(target.Y, hit.Position.Y + height), target.Z)
			end
			const delta = target - position
			local distance = delta.Magnitude
			const horizontal = delta * Vector3.new(1, 0, 1)
			local facing = if horizontal.Magnitude > 0.001 then horizontal.Unit else forward
			const storm = Config.flight_model == "Storm Shadow"
			if Config.tween_storm then
				const ok, model = pcall(require("@s/movement/storm_shadow"), character, position, delta, Config)
				if ok then visual = model else warn("Storm Shadow", model) end
				State.StormFlight = storm and visual ~= nil
			end
			local travelled,flown = 0,0
			while travelled < distance do
				const dt = Step:Wait()
				if not valid() then return false end
				for part, enabled in original do
					if not part:IsDescendantOf(character) then
						part.CanCollide = enabled
						original[part] = nil
					elseif part.CanCollide then
						part.CanCollide = false
					end
				end
				if redirect then
					local nextPoint = redirect(target)
					if nextPoint then
						position = root.CFrame.Position
						target = nextPoint
						hit = workspace:Raycast(target + Vector3.yAxis, -Vector3.yAxis * (height + 1), floor)
						if hit and hit.Normal.Y > 0.6 then
							target = Vector3.new(target.X, math.max(target.Y, hit.Position.Y + height), target.Z)
						end
						local legDelta = target - position
						distance, travelled = legDelta.Magnitude, 0
						if distance < 0.01 then break end
						local flat = legDelta * Vector3.new(1,0,1)
						if flat.Magnitude > 0.001 then facing = flat.Unit end
					end
				end
				const previous = travelled
				travelled = math.min(distance, travelled + dt * math.clamp(Config.route_tween_speed or 24, 8, 100))
				flown += travelled-previous
				const here = position:Lerp(target, travelled / distance)
				forward = if Config.smooth_run then require("@s/movement/steer")(forward, facing, dt, Config.turn_ms) else facing
				place(CFrame.lookAt(here, here + forward))
				if visual then
					if not Config.tween_storm or not pcall(visual.Move, here, dt) then
						State.StormFlight = false
						visual.Close()
						visual = nil
					end
				end
			end
			if not clear() then
				return false
			end
			if visual and storm and Config.flight_model == "Storm Shadow" and Config.flight_fx
				and not Config.reduce_motion and flown >= 4 then
				-- The takeoff ray may have missed streamed terrain. Sample again at
				-- arrival and keep an airborne flash when there is no nearby floor.
				const endpoint = root.CFrame.Position
				landing = endpoint
				airborne = true
				const ground = workspace:Raycast(endpoint + Vector3.yAxis * 2, -Vector3.yAxis * (height + 9), floor)
				if ground and ground.Normal.Y > 0.6 and ground.Position.Y <= endpoint.Y then
					landing = ground.Position
					airborne = false
				end
			end
		end
		return true
	end

	-- Unload cancels the farm thread, so cleanup must also work while it is suspended.
	const function finish(reached: boolean)
		if finished then return end
		finished = true
		restore = nil
		State.StormFlight = false
		if added then added:Disconnect() end
		if visual then visual.Close() end
		if not reached and State.Root == root and root.Parent == character and character.Parent
			and humanoid.Health > 0 and not root.Anchored then
			const ok, free = pcall(clear)
			if not ok or not free then place(clearFrame) end
		end
		for part, enabled in original do
			part.CanCollide = enabled
		end
		humanoid.AutoRotate = rotate
	end
	restore = finish
	const ok, reached = pcall(travel)
	finish(ok and reached == true)
	if ok and reached and landing then
		const point = landing
		const shown, err = pcall(function()
			require("@s/movement/landing_fx")(point, Config.perf_light or Config.perf_mode=="Ultra Low", airborne)
		end)
		if not shown then warn("Landing effect", err) end
	end
	if not ok then warn("Route Tween", reached) end
	return ok and reached == true
end

return {
	Run = run,
	ToBoss = function(point: Vector3, valid: () -> boolean, redirect: ((Vector3) -> Vector3?)?)
		return run(State.Character, State.Humanoid, State.Root, {{Position=point, Label=""}}, 1, 1, function()
			return Config.boss_rush and valid()
		end, redirect)
	end,
	ToField = function(point: Vector3, valid: () -> boolean)
		return run(State.Character, State.Humanoid, State.Root, {{Position=point, Label=""}}, 1, 1, valid)
	end,
	Cancel = function()
		if restore then restore(false) end
	end,
}

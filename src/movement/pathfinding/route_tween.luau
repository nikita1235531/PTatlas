-- A single destination, even when a caller has cached a multi-stop path.
const Types = require("@s/types")
const State = require("@s/state")
const Config = require("@s/core/config").State
const Step = require("@s/services").RunService.PreSimulation
const Stopped = require("@s/movement/walk").Stopped

local restore: ((boolean) -> ())?

const function run(character: Model, humanoid: Humanoid, root: BasePart, path: Types.Path, _first: number, last: number, cancelled: (() -> boolean)?): boolean
	local finished = false
	local visual = nil
	const function valid()
		return not finished and not (cancelled and cancelled()) and State.Active and State.Character == character and State.Root == root and State.Humanoid == humanoid
			and character.Parent ~= nil and root.Parent == character and humanoid.Parent == character
			and not root.Anchored and not Stopped(humanoid) and Config.route_tween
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
			const hit = workspace:Raycast(target + Vector3.yAxis, -Vector3.yAxis * (height + 1), floor)
			if hit and hit.Normal.Y > 0.6 then
				target = Vector3.new(target.X, math.max(target.Y, hit.Position.Y + height), target.Z)
			end
			const delta = target - position
			const distance = delta.Magnitude
			const horizontal = delta * Vector3.new(1, 0, 1)
			if horizontal.Magnitude > 0.001 then forward = horizontal.Unit end
			if Config.tween_storm then
				const ok, model = pcall(require("@s/movement/storm_shadow"), character, position, delta)
				if ok then visual = model else warn("Storm Shadow", model) end
			end
			local travelled = 0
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
				travelled = math.min(distance, travelled + dt * math.clamp(Config.route_tween_speed or 24, 8, 100))
				const here = position:Lerp(target, travelled / distance)
				place(CFrame.lookAt(here, here + forward))
				if visual then
					if not Config.tween_storm or not pcall(visual.Move, here, dt) then
						visual.Close()
						visual = nil
					end
				end
			end
			if not clear() then
				return false
			end
		end
		return true
	end

	-- Unload cancels the farm thread, so cleanup must also work while it is suspended.
	const function finish(reached: boolean)
		if finished then return end
		finished = true
		restore = nil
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
	if not ok then warn("Route Tween", reached) end
	return ok and reached == true
end


const function direct(target: Vector3, cancelled: () -> boolean): boolean
	return run(State.Character, State.Humanoid, State.Root, { { Position = target, Label = "" } }, 1, 1, cancelled)
end

return {
	Direct = direct,
	Run = run,
	Cancel = function()
		if restore then restore(false) end
	end,
}

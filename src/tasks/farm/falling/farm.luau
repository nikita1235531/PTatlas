const Types = require("@s/types")
const State = require("@s/state")
const RunService = require("@s/services").RunService

return function<V>(
	context: Types.Context,
	bucket: { read [Vector3]: V? },
	target: Vector3,
	range_sq: number,
	disable_movement: boolean?
): boolean
	const root, humanoid = State.Root, State.Humanoid
	local last = root.Position

	const start = os.clock()
	local stuck, frame = 0, 1/60
	const entry = bucket[target]
	const deadline = math.min(start + 6, if type(entry) == "table" and entry.End then entry.End + 0.3 else math.huge)
	local function active()
		return not context.Cancelled and not context.Cancelled2 and State.Root == root and State.Humanoid == humanoid
			and humanoid.Health > 0 and os.clock() < deadline
	end
	local function stop()
		if State.Humanoid == humanoid then humanoid:Move(Vector3.zero, false) end
	end

	while true do
		if not active() or not entry or bucket[target] ~= entry then
			stop()
			return false
		end

		const position = root.Position
		const dx = target.X - position.X
		const dz = target.Z - position.Z
		const distance = dx * dx + dz * dz

		if distance < range_sq then
			break
		end

		humanoid:Move(Vector3.new(dx, 0, dz) / math.max(math.sqrt(distance), humanoid.WalkSpeed * frame, 0.01), false)
		const dt = RunService.PreRender:Wait()
		frame = math.clamp(dt, 1/240, 0.25)

		const current = root.Position
		const step = current - last

		if os.clock() - start > 0.2 and step:Dot(step) < 0.01 then
			stuck += dt
			if stuck > 0.25 then
				stop()
				return false
			end
		else
			last = current
			stuck = 0
		end
	end

	stop()
	while active() and bucket[target] == entry do
		if disable_movement then
			humanoid:Move(Vector3.zero, false)
			RunService.PreRender:Wait()
		else
			RunService.Heartbeat:Wait()
		end
	end

	return not context.Cancelled and not context.Cancelled2 and bucket[target] ~= entry
end

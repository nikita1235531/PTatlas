const Types = require("@s/types")
const State = require("@s/state")
const Step = require("@s/services").RunService.PreRender
const Records = require("@s/listeners/state").Items.TokensIdMap
const Hit = require("@s/utils/hit")

-- A retry belongs to one spawn, not to the numeric ID reused by a later spawn.
const retry: { [Types.Token]: number } = setmetatable({}, { __mode = "k" })
const ARRIVAL = 1.1
const CONFIRM = 0.18

const function reachable(token: Types.Token?, distance: number, speed: number, now: number): boolean
	if not token or speed <= 0 or (retry[token] or 0) > now then
		return false
	end
	return token.End - now > math.max(0, distance - ARRIVAL) / speed + 0.12
end

-- Keep the target until Collect, expiry, cancellation, or a bounded failed
-- attempt. Only the event listener and expiry cleanup may erase the token.
const function collect(context: Types.Context, target: Vector3, bucket: Types.TokenBucket, id: number): boolean
	const token = Records[id]
	if not token then
		return false
	end
	const root, humanoid = State.Root, State.Humanoid
	const field = State.FieldName
	local best = math.huge
	local progress = os.clock()
	local arrived: number? = nil
	local dt = 1 / 60

	while true do
		const now = os.clock()
		if
			context.Cancelled
			or context.Cancelled2
			or State.Root ~= root
			or State.Humanoid ~= humanoid
			or humanoid.Health <= 0
			or (not context.IgnoreField and State.FieldName ~= field)
		then
			return false
		end
		if Records[id] ~= token or not bucket[id] or now >= token.End then
			humanoid:Move(Vector3.zero, false)
			const collected = not Records[id] and now < token.End
			-- Let the next farm pass select another pickup before idle walking.
			if collected then
				context.IgnoreFlower = true
			end
			return collected
		end

		const pos = root.Position
		const dx, dz = target.X - pos.X, target.Z - pos.Z
		const distance = math.sqrt(dx * dx + dz * dz)
		const speed = humanoid.WalkSpeed
		if
			speed <= 0
			or (not context.IgnoreHeight and math.abs(pos.Y - target.Y) > 6)
			or (context.Avoid and Hit(context.Avoid, pos, target))
		then
			break
		end

		if distance <= ARRIVAL then
			humanoid:Move(Vector3.zero, false)
			arrived = arrived or now
			if now - arrived >= CONFIRM then
				break
			end
		elseif now - progress > 0.55 then
			break
		else
			arrived = nil
			if distance < best - 0.2 then
				best = distance
				progress = now
			end
			-- Limit the final stride at high speed or low frame rate.
			const stride = math.max(distance, speed * math.clamp(dt * 1.5, 0.07, 0.24))
			humanoid:Move(Vector3.new(dx / stride, 0, dz / stride), false)
		end
		dt = Step:Wait()
	end

	humanoid:Move(Vector3.zero, false)
	retry[token] = os.clock() + 0.65
	return false
end

return { Reachable = reachable, Collect = collect }

const State = require("@s/state")
const Services = require("@s/services")
const PreRender = Services.RunService.PreRender
const TokensIdMap = require("@s/listeners/state").Items.TokensIdMap
const TokenState = require("@s/features/token_state")

export type Hazard = {
	--- Where it is in `t` seconds.
	read At: (t: number) -> Vector3,
	read Radius: number,
	--- Seconds from now in which it hurts. Always when nil.
	read From: number?,
	read Until: number?,
}

const DIRECTIONS = 16
--close together, so that nothing small is stepped over at a high speed
const LOOK_AHEAD = { 0.05, 0.1, 0.17, 0.25, 0.35, 0.5, 0.75, 1.1 }
--how far it goes into a direction before it would stop there
const SIDESTEPS = { 9, 20 }
const MARGIN = 3
const REACHED = 3

local spot_x, spot_z = 0, 0
local spot_until = 0

--- Flowers run empty, so it keeps moving to other ones inside of the goal.
const function pick_spot(range: number)
	const angle = math.random() * 2 * math.pi
	const distance = math.sqrt(math.random()) * range * 0.75
	spot_x, spot_z = math.cos(angle) * distance, math.sin(angle) * distance
	spot_until = os.clock() + 2
end

const function nearest_token(pos: Vector3, goal: Vector3, range: number): Vector3?
	const now, speed = os.clock(), State.Humanoid.WalkSpeed
	local best: Vector3?
	local best_distance = math.huge

	for _, token in TokensIdMap do
		const at = token.Position
		const gx, gz = at.X - goal.X, at.Z - goal.Z
		const dx, dz = at.X - pos.X, at.Z - pos.Z
		const distance = dx * dx + dz * dz
		if
			distance < best_distance
			and distance > 1
			and gx * gx + gz * gz < range * range
			and math.abs(at.Y - pos.Y) < 8
			and TokenState.CanCollect(token, distance, speed, now)
		then
			best, best_distance = at, distance
		end
	end
	return best
end

type Circle = { read X: number, read Z: number, read Radius: number }

--- Where everything that hurts is at each of the times it looks ahead to.
const function predict(hazards: { Hazard }): { { Circle } }
	const circles: { { Circle } } = {}
	for i, t in LOOK_AHEAD do
		const list: { Circle } = {}
		for _, hazard in hazards do
			if t >= (hazard.From or 0) - 0.15 and (not hazard.Until or t <= hazard.Until + 0.15) then
				const at = hazard.At(t)
				table.insert(list, { X = at.X, Z = at.Z, Radius = hazard.Radius + MARGIN })
			end
		end
		circles[i] = list
	end
	return circles
end

--- How deep a point is inside of them.
const function danger(circles: { Circle }, x: number, z: number): number
	local total = 0
	for _, circle in circles do
		const dx, dz = circle.X - x, circle.Z - z
		const distance = dx * dx + dz * dz
		if distance < circle.Radius * circle.Radius then
			total += circle.Radius - math.sqrt(distance)
		end
	end
	return total
end

--- One frame of walking around inside a circle, that may move, while staying out of everything that hurts.
const function Step(goal: Vector3, range: number, hazards: { Hazard }, half: Vector3?, center: Vector3?): number
	const humanoid, pos = State.Humanoid, State.Root.Position
	const speed = math.max(humanoid.WalkSpeed, 1)

	const token = nearest_token(pos, goal, range)
	local target = token or Vector3.new(goal.X + spot_x, 0, goal.Z + spot_z)
	const tx, tz = target.X - pos.X, target.Z - pos.Z
	if not token and (tx * tx + tz * tz < REACHED * REACHED or os.clock() > spot_until) then
		pick_spot(range)
		target = Vector3.new(goal.X + spot_x, 0, goal.Z + spot_z)
	end

	local best = Vector3.zero
	local best_score = -math.huge

	const circles = predict(hazards)
	const px, pz = pos.X, pos.Z

	const function try(direction: Vector3, reach: number)
		local score = 0
		for i, t in LOOK_AHEAD do
			const walked = math.min(speed * t, reach)
			--what comes first matters the most, later there is still time to turn around
			score -= danger(circles[i], px + direction.X * walked, pz + direction.Z * walked) * 6 / (0.4 + t)
		end

		const step = math.min(speed * 0.12, reach)
		const x, z = px + direction.X * step, pz + direction.Z * step
		const dx, dz = target.X - x, target.Z - z
		score -= math.sqrt(dx * dx + dz * dz)

		if half and center then
			const over_x = math.max(0, math.abs(x - center.X) - half.X)
			const over_z = math.max(0, math.abs(z - center.Z) - half.Z)
			score -= (over_x + over_z) * 20
		end

		if score > best_score then
			best, best_score = direction, score
		end
	end

	try(Vector3.zero, 0)
	const to = Vector3.new(target.X - pos.X, 0, target.Z - pos.Z)
	if to.Magnitude > 0.5 then
		try(to.Unit, to.Magnitude)
	end
	if #hazards > 0 or half then
		for i = 1, DIRECTIONS do
			const angle = i / DIRECTIONS * 2 * math.pi
			const direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
			for _, reach in SIDESTEPS do
				try(direction, reach)
			end
		end
	end

	humanoid:Move(best, false)
	return PreRender:Wait()
end

return {
	Step = Step,
}

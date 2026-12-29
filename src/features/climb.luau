const State = require("@s/state")
const PreRender = require("@s/services").RunService.PreRender
const Walk = require("@s/movement/walk")

--- A round thing to stand on.
export type Platform = {
	read Center: Vector3,
	--- Height of the surface.
	read Top: number,
	read Radius: number,
}

const HOP_SECONDS = 5
const FEET = 3

const function feet(): number
	const humanoid, root = State.Humanoid, State.Root
	const height = if humanoid.RigType == Enum.HumanoidRigType.R6 then FEET else humanoid.HipHeight + root.Size.Y / 2
	return root.Position.Y - height
end

const function flat(to: Vector3): (Vector3, number)
	const pos = State.Root.Position
	const offset = Vector3.new(to.X - pos.X, 0, to.Z - pos.Z)
	return offset, offset.Magnitude
end

const function grounded(): boolean
	const humanoid = State.Humanoid
	const state = humanoid:GetState()
	return humanoid.FloorMaterial ~= Enum.Material.Air
		and state ~= Enum.HumanoidStateType.Jumping
		and state ~= Enum.HumanoidStateType.Freefall
end

const function IsOn(platform: Platform): boolean
	const _, distance = flat(platform.Center)
	return grounded() and distance <= platform.Radius + 1.5 and math.abs(feet() - platform.Top) < 2.5
end

--- Jumps onto a platform and steers in the air. Pushing against the side is fine, the jump carries it over the edge.
const function Hop(platform: Platform, from_ground: boolean, running: () -> boolean): boolean
	const humanoid = State.Humanoid
	const edge = platform.Radius + 1.5
	const start = os.clock()
	local jumped: number?

	while os.clock() - start < HOP_SECONDS do
		if not running() then
			return false
		end

		const offset, distance = flat(platform.Center)
		const above = feet() > platform.Top

		if jumped then
			if os.clock() - jumped > 0.3 and grounded() then
				return IsOn(platform)
			end
		elseif not from_ground or distance <= edge + humanoid.WalkSpeed * 0.08 then
			jumped = os.clock()
			Walk.Jump()
		end

		--slow down in time, there are only a few studs to land on
		const brake = math.max(humanoid.WalkSpeed * 0.12, 1)
		local move = Vector3.zero
		if above then
			move = if distance > 0.5 then offset.Unit * math.min(distance / brake, 1) else Vector3.zero
		elseif distance > 0.1 then
			move = offset.Unit
		end
		humanoid:Move(move, false)
		PreRender:Wait()
	end
	return false
end

return {
	Hop = Hop,
	IsOn = IsOn,
	Grounded = grounded,
	Feet = feet,
}

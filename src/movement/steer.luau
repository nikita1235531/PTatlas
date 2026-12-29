-- Rotate in the horizontal plane. Linear interpolation stalls at a 180 degree turn.
return function(from: Vector3, target: Vector3, dt: number, milliseconds: number): Vector3
	local length = target.Magnitude
	if from.Magnitude < 0.001 or length < 0.001 then return target end
	local angle = math.atan2(from.Z, from.X)
	local delta = (math.atan2(target.Z, target.X) - angle + math.pi) % (2 * math.pi) - math.pi
	local limit = math.pi * math.clamp(dt, 0, 1/15) * 1000 / math.clamp(milliseconds, 30, 250)
	if math.abs(delta) <= limit then return target end
	angle += math.clamp(delta, -limit, limit)
	return Vector3.new(math.cos(angle)*length, 0, math.sin(angle)*length)
end

-- No character, remotes or saved settings are touched by a drill.
return function(battle, key, radius, speed)
	local profile = battle.Orbits[key]
	local zone = { Position = Vector3.zero, Size = Vector3.new(170, 8, 170) }
	local items = { Avoid = {}, CrabCoconut = {}, Snowballs = {} }
	local passed, minimum = 0, math.huge
	for i = 0, 7 do
		local angle = i * math.pi / 4
		local direction = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local start = direction * (profile.min + 5)
		local velocity = direction * 8
		local goal = battle.Dodge(start, Vector3.zero, velocity, zone, key, items, 0, speed, 1, radius)
		if goal then
			local step = start:Lerp(goal, math.min(1, speed * 0.1 / math.max(0.01, (goal - start).Magnitude)))
			local gap = battle.Distance(step, velocity * 0.1)
			minimum = math.min(minimum, gap)
			if gap >= profile.min then
				passed += 1
			end
		end
	end
	return passed, minimum
end

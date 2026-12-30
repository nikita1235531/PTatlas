local Field = require("@s/movement/field")

-- WaitingThorn marks a dormant bee. Attack spikes must never be approached.
return function(field, enemy)
	local particles = workspace:FindFirstChild("Particles")
	local folder = particles and particles:FindFirstChild("WTs")
	if not folder or not field then return nil end
	local nearest, best = nil, math.huge
	for _, part in folder:GetChildren() do
		if part.Name ~= "WaitingThorn" or not part:IsA("BasePart") then continue end
		local p = part.Position
		if Field.Find(p) ~= field then continue end
		local cost = (p.X-enemy.X)^2 + (p.Z-enemy.Z)^2
		if cost < best then nearest, best = part, cost end
	end
	return nearest
end

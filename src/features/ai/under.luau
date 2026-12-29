-- Balloon registry contains only verified local owners. Check live XZ on
-- every approach, because a balloon may move or disappear mid-pickup.
local balloons = require("@s/listeners/state").Items.Balloon
return function(position)
	for _, data in balloons do
		local p = data.Body.Position
		if (p.X - position.X) ^ 2 + (p.Z - position.Z) ^ 2 <= 100.001 then
			return true
		end
	end
	return false
end

-- Use the same action as the game's touch button. Only ripe pots bypass
-- the early-harvest question. The caller still waits for server completion.
local function enabled(cfg, services)
	local input = services.UserInputService
	return cfg.perf_mode == "BlueStacks" or (input and input.TouchEnabled == true)
end

local function request(remotes, pot, position)
	if not remotes.PromptCollect or not pot.IsMine or pot.Active == false
		or not pot.GrowthPercent or pot.GrowthPercent < 1 or pot.Collected or pot.Collecting
		or not pot.Pos or (position - pot.Pos).Magnitude > 12 then return false end
	if remotes.LocalPlanters then
		local nearby = remotes.LocalPlanters(position)
		if not nearby or nearby.ActorID ~= pot.ActorID then return false end
	end
	local ok, result = pcall(remotes.PromptCollect, pot.ActorID)
	-- A local Collected flag alone is not proof of server completion.
	if pot.Collecting or pot.Active == false then return true end
	if not ok or result == false then
		if pot.Collected then pot.Collected = nil end
		return false
	end
	return pot.Collected == true or result == true
end

return { Enabled = enabled, Request = request }

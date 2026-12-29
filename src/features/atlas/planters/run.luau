-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only
-- Atlas 3830876, tasks/main/17.planters. Keep one owner for retries,
-- cancellation, cycle selection and quest protection across both engines.
local cfg = require("@s/core/config").State
local remotes = require("@s/remotes")
local quest = require("@s/features/atlas/planters/quests")
local methods = {
	Manual = require("@s/features/atlas/planters/manual"),
	Nectar = require("@s/features/atlas/planters/nectar"),
	Cycles = require("@s/features/atlas/planters/cycles"),
}

return function(context, quests, status)
	local method = if cfg.planters_enabled then methods[cfg.planters_method] else nil
	local err = method and method.Check()
	if err then
		status(err, 5)
		return true
	end
	if cfg.quest_enabled and cfg.quest_planters and not next(cfg.quest_allowed_planters) then
		status("Choose allowed quest planters", 5)
		return true
	end
	if quest.Harvest(quests) or context.Cancelled then
		return false
	end
	if method then
		local own = {}
		for _, pot in remotes.GetPlanters() do
			if not quest.IsForQuests(pot, quests) then
				table.insert(own, pot)
			end
		end
		if method.Harvest(own) or context.Cancelled then
			return false
		end
	end
	if not quest.Plant(quests) or context.Cancelled then
		return false
	end
	if method and not method.Plant() then
		return false
	end
	return not context.Cancelled
end

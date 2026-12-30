local config=require("@s/core/config")
local battle=require("@s/features/battle")
local drill=require("@s/features/boss_drill")
for key,profile in battle.Orbits do
	config.OnChange("drill_"..key,function()
		local passed,minimum=drill(battle,key,config.State["radius_"..key] or profile.default,config.State.boss_speed or 24)
		local send=config.GetUpdateEvent("drill_result")
		if send then send(string.format("%s · %d/8 · min %.1f / %d",key,passed,minimum,profile.min)) end
	end)
end
return true

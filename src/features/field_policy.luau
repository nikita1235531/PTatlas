local function boost(fields,get,now,allowed)
	local best,stamp=nil,-math.huge
	for name in fields do
		local b=get(name.." Boost")
		if b and b.TimerStart and b.TimerDur and b.TimerStart+b.TimerDur>now and b.TimerStart<=now
			and (b.TimerStart>stamp or b.TimerStart==stamp and name<best)
			and (not allowed or allowed(name)) then
			best,stamp=name,b.TimerStart
		end
	end
	return best
end
local function theme(cfg,field,groups)
	if cfg.theme_field then
		local name=if cfg.autofarm then field or cfg.field else cfg.field
		if table.find(groups.ListRed(),name) then return "Red" end
		if table.find(groups.ListWhite(),name) then return "Gummy" end
		if table.find(groups.ListBlue(),name) then return "Blue" end
	end
	return cfg.theme
end
return {Boost=boost,Theme=theme}

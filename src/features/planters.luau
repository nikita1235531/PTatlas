-- Match the planter itself, not the changing order of the three UI rows.
local function normalize(value)
	local key=tostring(value or ""):lower():gsub("[^a-z]",""):gsub("planter$","")
	return if key=="theplanterofplenty" then "plenty" else key
end
local function matches(cfg, prefix, name, field)
	if cfg[prefix.."harvest"] ~= true or normalize(cfg[prefix.."planter"]) ~= name then return false end
	for j=1,4 do
		if cfg[prefix.."field"..j] == field then return true end
	end
	return false
end
local function rule(cfg, pot)
	local name = normalize(pot.name)
	if cfg.planters_method == "Nectar" then
		local allowed = cfg.planters_nectar_allowed_planters
		if cfg.planters_nectar_fields_bl[pot.field] then return nil end
		if not next(allowed) then return "planters_nectar_" end
		for item in allowed do if normalize(item)==name then return "planters_nectar_" end end
	elseif cfg.planters_method == "Cycles" then
		for offset=0,4 do
			local i=((pot.cycle or 1)-1+offset)%5+1
			local key = "planters_cycles_cycle"..i.."_"
			for j=1,3 do
				if cfg[key.."field"..j] == pot.field and normalize(cfg[key.."planter"..j]) == name then return key end
			end
		end
	else
		for i=1,3 do
			local key = "planters_manual_planter"..i.."_"
			if matches(cfg,key,name,pot.field) then return key end
		end
	end
	return nil
end
local function ready(cfg, pot)
	if not cfg.planters_enabled or not pot.mine or not pot.id or not pot.field then return false end
	local key = rule(cfg,pot)
	if pot.smoking and (not key or cfg[key.."ignore_smoking"]) then return false end
	if cfg.planters_full and pot.percent >= 100 then return true end
	if not key then return false end
	local byPercent = cfg[key.."harvest_at_percentage"] or cfg[key.."harvest_atpercentage"]
	local byTime = cfg[key.."harvest_after_time"]
	return (byPercent and pot.percent >= cfg[key.."harvest_at"])
		or (byTime and pot.age >= cfg[key.."time_to_harvest"]*3600)
		or (not byPercent and not byTime and pot.percent >= 100)
end
local function eta(cfg,pot,rate,fullOnly)
	local prefix=not fullOnly and rule(cfg,pot)
	local byPercent=prefix and (cfg[prefix.."harvest_at_percentage"] or cfg[prefix.."harvest_atpercentage"])
	local timedOnly=prefix and cfg[prefix.."harvest_after_time"] and not byPercent and not cfg.planters_full
	local target=if byPercent then cfg[prefix.."harvest_at"] or 100 else 100
	local left=if timedOnly then nil elseif pot.percent>=target then 0 elseif rate and rate>0 then (target-pot.percent)/rate else nil
	if prefix and cfg[prefix.."harvest_after_time"] then
		left=math.min(left or math.huge,math.max(0,cfg[prefix.."time_to_harvest"]*3600-pot.age))
	end
	return left
end
return { Ready=ready, ETA=eta, Rule=rule }

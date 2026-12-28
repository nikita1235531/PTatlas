-- Match the planter itself, not the changing order of the three UI rows.
local function normalize(value)
	return (tostring(value or ""):lower():gsub("[^a-z]",""):gsub("planter$",""))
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
		for i=1,5 do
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
return { Ready=ready }

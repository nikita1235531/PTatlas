-- Only repeat reusable pots automatically. Manual slots may explicitly name consumables.
local pots = {"Plastic Planter", "Candy Planter", "Tacky Planter", "Blue Clay Planter", "Red Clay Planter", "Pesticide Planter", "Petal Planter", "Heat-Treated Planter", "Hydroponic Planter", "The Planter Of Plenty"}
local fields = {
	Comforting={"Dandelion Field","Bamboo Field","Pine Tree Forest"},
	Motivating={"Mushroom Field","Spider Field","Rose Field","Stump Field"},
	Satisfying={"Sunflower Field","Pineapple Patch","Pumpkin Patch"},
	Refreshing={"Blue Flower Field","Strawberry Field","Coconut Field"},
	Invigorating={"Clover Field","Cactus Field","Mountain Top Field","Pepper Patch"},
}
local function normalize(name)
	local key=string.lower(tostring(name)):gsub("[^a-z]",""):gsub("planter$","")
	return if key=="theplanterofplenty" then "plenty" else key
end
return function(cfg,list,eggs,accessible,remaining,cursor,now,bonus)
	local used, occupied, count = {},{},0
	for _,p in list do
		count+=1
		used[normalize(p.name)]=true
		if p.field then occupied[p.field]=true end
	end
	if count>=3 then return end
	local function available(name,field)
		if not name or name=="None" or not accessible[field] or occupied[field] or used[normalize(name)] then return false end
		for key,n in eggs do
			if type(n)=="number" and n>0 and normalize(key)==normalize(name) then return true end
		end
		return false
	end
	if cfg.planters_method=="Manual" then
		for i=1,3 do
			local key="planters_manual_planter"..i.."_"
			local name=cfg[key.."planter"]
			if cfg[key.."plant"] or cfg.pot_repeat and cfg[key.."harvest"] and name and table.find(pots,name) then
				for j=0,3 do
					local index=((cursor[i] or 1)+j-1)%4+1
					local field=cfg[key.."field"..index]
					if available(name,field) then return name,field,i,index%4+1 end
				end
			end
		end
		if cfg.pot_repeat then
			for kind,zone in cursor.replant or {} do
				for _,pot in pots do
					if normalize(pot)==kind and available(pot,zone) then
						return pot,zone
					end
				end
			end
		end
	elseif cfg.planters_method=="Cycles" and cfg.pot_repeat then
		-- Finish all eligible slots in the current cycle before advancing.
		for j=0,4 do
			local index=((cursor.cycle or 1)+j-1)%5+1
			local key="planters_cycles_cycle"..index.."_"
			for slot=1,3 do
				local name,field=cfg[key.."planter"..slot],cfg[key.."field"..slot]
				if available(name,field) then
					local more=false
					for other=slot+1,3 do
						local otherName,otherField=cfg[key.."planter"..other],cfg[key.."field"..other]
						if otherField~=field and normalize(otherName)~=normalize(name) and available(otherName,otherField) then
							more=true break
						end
					end
					return name,field,"cycle",if more then index else index%5+1,index
				end
			end
		end
	elseif cfg.planters_method=="Nectar" and (cfg.pot_all or cfg.pot_repeat) then
		local best,choice,where,bestBonus = -math.huge,nil,nil,-math.huge
		local allowed=cfg.planters_nectar_allowed_planters or {}
		for nectar,zones in fields do
			local key="planters_nectar_"..nectar:lower()
			if not cfg.pot_all and not cfg[key] then continue end
			local target = if cfg.pot_targets then (cfg[key.."_target"] or 67)*0.24 else cfg[key.."_min"] or 16
			local deficit=target-remaining(nectar)/3600
			if cfg.pot_targets and deficit<=0 then continue end
			local score=deficit-(cfg[key.."_p"] or 5)*0.05
			for _,zone in zones do if occupied[zone] then score-=48 end end
			if score<best then continue end
			for _,zone in zones do
				if cfg.planters_nectar_fields_bl[zone] then continue end
				local last = cursor.harvested and cursor.harvested[zone]
				if not cfg.planters_nectar_ignore_field_degradation and last and now and now-last<(cfg.pot_rest or 60)*60 then continue end
				for _,name in pots do
					if (not next(allowed) or allowed[name]) and available(name,zone) then
						local value=if bonus then bonus(name,zone,nectar) else 1
						if score>best or value>bestBonus then
							best,choice,where,bestBonus=score,name,zone,value
						end
					end
				end
			end
		end
		return choice,where
	end
end

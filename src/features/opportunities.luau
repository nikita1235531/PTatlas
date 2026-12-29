local ranks={common=1,rare=2,epic=3,legendary=4,mythic=5}
local function puff(description)
	local s=description:lower():gsub("<.->","")
	local lvl=tonumber(s:match("lv[l]?%.?%s*(%d+)") or s:match("level%s*(%d+)"))
	local minutes,seconds=s:match("(%d+):(%d%d)")
	local left=if minutes then tonumber(minutes)*60+tonumber(seconds) else tonumber(s:match("(%d+)%s*s%f[%A]"))
	local rarity=1
	for key,n in ranks do if s:find(key,1,true) then rarity=math.max(rarity,n) end end
	return lvl,left,rarity
end

local function score(cfg,field,description,engaged)
	if cfg.puffs_fields_bl[field] then return end
	local lvl,left,rarity=puff(description)
	if not lvl or lvl<cfg.puffs_min_lvl or lvl>cfg.puffs_max_lvl or not left or left<=0 or (not engaged and left<cfg.puffs_min_time) then return end
	if rarity<(ranks[cfg.puffs_min_rarity:lower()] or 1) then return end
	return (if cfg.puffs_priority_fields[field] then 10000 else 0)
		+(if cfg.puffs_high_lvl_priority then lvl*10+rarity else rarity*100+lvl)
end

local function quests(list,resolve,favorite,combine)
	local groups,order={},{}
	for _,q in list do
		local field=resolve(q)
		if not field then continue end
		if not groups[field] then
			groups[field]={field=field,rows={},priority=0}
			table.insert(order,groups[field])
		end
		local group=groups[field]
		if favorite and q.NPC==favorite then group.priority=1 end
		table.insert(group.rows,q)
	end
	local best
	for _,group in order do
		if not best or group.priority>best.priority or group.priority==best.priority and combine and #group.rows>#best.rows then best=group end
	end
	return best
end

local function boost(cfg,fields,get,now)
	local winner,power,remaining=nil,0,0
	for field in fields do
		if cfg.boosters_fields_bl[field] then continue end
		local tile=get(field.." Boost")
		if not tile then continue end
		local left=tile.TimerStart+tile.TimerDur-now
		local level=tile.Combo or 1
		if left>0 and (level>power or level==power and left>remaining) then
			winner,power,remaining=field,level,left
		end
	end
	return winner,power,remaining
end
local function item(cfg,data,used,field,level,left,here,now)
	if used>=cfg.boost_limit or not field and cfg.boosters_required then return end
	local function available(name,cooldown)
		local last=data.PlayerActiveTimes[name]
		return cfg.boosters_allowed[name] and not (cfg.locked_materials and cfg.locked_materials[name])
			and (data.Eggs[(name:gsub(" ",""))] or 0)>math.max(cfg.boost_reserve,cfg.supply_reserve or 0)
			and (not last or now-last>=cooldown)
	end
	if field and field==here and left<=60 and level>=cfg.boosters_min and available("Glitter",900) then return "Glitter" end
	if field and (level>=cfg.boosters_wanted or left<cfg.boosters_dice_time) then return end
	for _,name in {"Field Dice","Smooth Dice","Loaded Dice"} do
		if available(name,5) then return name end
	end
end
return {Score=score,Quests=quests,Boost=boost,Item=item}

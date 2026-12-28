local targets={caustic="CausticWax",swirled="SwirledWax"}
local function key(s)
	return (tostring(s):lower():gsub("[^a-z]",""):gsub("planter$",""))
end
local function matches(cfg,name,field)
	for id in targets do
		local prefix="planters_rewards_"..id
		if cfg[prefix] and cfg[prefix.."_fields"][field] then
			for pot in cfg[prefix.."_p"] do
				if key(name)==key(pot) then return id end
			end
		end
	end
end
local function choose(cfg,ledger,list,eggs,accessible,now)
	local count,busy,taken,owned=0,{},{},{}
	for _,p in list do
		count+=1
		if matches(cfg,p.name,p.field) then return end
		if p.field then busy[p.field]=true end
		taken[key(p.name)]=true
	end
	if count>=3 then return end
	for k,n in eggs do if type(n)=="number" and n>0 then owned[key(k)]=true end end
	local candidates={}
	for id in targets do
		local prefix="planters_rewards_"..id
		if not cfg[prefix] or (ledger[id] or 0)>now then continue end
		for field in cfg[prefix.."_fields"] do
			if not accessible[field] or busy[field] then continue end
			for name in cfg[prefix.."_p"] do
				local stamp=ledger[name.."@"..field] or 0
				if owned[key(name)] and not taken[key(name)] and now-stamp>=cfg.pot_rest*60 then
					table.insert(candidates,{stamp=stamp,name=name,field=field})
				end
			end
		end
	end
	table.sort(candidates,function(a,b)
		if a.stamp~=b.stamp then return a.stamp<b.stamp end
		if a.name~=b.name then return a.name<b.name end
		return a.field<b.field
	end)
	if candidates[1] then return candidates[1].name,candidates[1].field end
end
local function record(cfg,ledger,name,field,before,after,now)
	local drops={}
	for id,item in targets do
		local prefix="planters_rewards_"..id
		if not cfg[prefix] or not cfg[prefix.."_fields"][field] then continue end
		for pot in cfg[prefix.."_p"] do
			if key(name)~=key(pot) then continue end
			ledger[pot.."@"..field]=now
			if (after[item] or 0)>(before[item] or 0) then
				ledger[id]=now+cfg.wax_interval*86400
				table.insert(drops,item)
			end
		end
	end
	return table.concat(drops,", ")
end
return {Choose=choose,Matches=matches,Record=record}

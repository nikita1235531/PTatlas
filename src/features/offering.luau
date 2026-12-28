local function donation(cfg,eggs,spent)
	local name=cfg.windshrine_item:match("^%s*(.-)%s*$")
	local count=tonumber(cfg.windshrine_amount)
	if not count or count<=0 or math.floor(count)~=count or spent+count>cfg.shrine_cap then return end
	local id=name:gsub("%s","")
	if id=="" or not id:match("^%a+$") or (eggs[id] or 0)-count<math.max(cfg.supply_reserve,cfg.shrine_reserve) then return end
	for locked in cfg.locked_materials do if locked:gsub(" ","")==id then return end end
	return name,count,id
end
local function nectar(cfg,get,now)
	local best,maximum=nil,0
	for name in cfg.condenser_nectars do
		local tile=get(name.." Nectar")
		local left=tile and tile.TimerStart+tile.TimerDur-now or 0
		if left>=cfg.condense_hours*3600 and left>maximum then best,maximum=name,left end
	end
	return best,maximum
end
return {Donation=donation,Nectar=nectar}

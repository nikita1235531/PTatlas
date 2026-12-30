local bears=require("@s/utils/constants/bear_morph")
local tile=require("@s/remotes").GetBuffTile
local function expiry(name)
	local buff=tile(name)
	return if buff and buff.TimerStart and buff.TimerDur then buff.TimerStart+buff.TimerDur else 0
end
local function bearDue(arrival,lead)
	if expiry("Bear Morph")>arrival+lead then return false end
	for name in bears do
		if expiry(name)>arrival+lead then return false end
	end
	return true
end
-- Count only pickups expected to survive until this particular Link is reached.
local function linkDue(records,links,field,arrival,expires,minimum,selected)
	if expires<=arrival then return false end
	if expires-arrival<=2 then return true end
	local count=0
	for id,record in records do
		if record.Field~=field or links[id] or record.End<=arrival then continue end
		if record.Collected then continue end
		count+=1
		if count>=minimum or ((record.Rare or selected and selected[record.PriorityName]) and record.End-arrival<=1.5) then return true end
	end
	return false
end
return {BearDue=bearDue,LinkDue=linkDue}

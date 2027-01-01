-- Suggestions only. Protect rare, equipped, unknown and gifted cells.
local replaceable={}
for name in ("Basic Brave Bomber Bumble Cool Hasty Looker Rad Rascal Stubborn Bubble Bucko Demo Exhausted Fire Frosty Honey Rage Riley Shocked"):gmatch("%S+") do
	replaceable[name]=true
end
local targets={
	["Mixed Hive"]={"Music","Baby","Carpenter","Rage"},
	["Blue Hive"]={"Music","Tadpole","Buoyant","Bubble"},
	["Red Hive"]={"Music","Riley","Precise","Spicy"},
	["White Hive"]={"Music","Carpenter","Vector","Fuzzy"},
}
local function normalize(key)
	return (key:gsub("Gifted",""):gsub("Bee$",""):gsub("%s",""))
end
return function(cells,analytics,goal)
	local names,counts,colors={}, {}, {Blue=0,Red=0,White=0,Other=0}
	local byName,low,high={},nil,nil
	for color,list in analytics.HiveColors do
		for word in list:gmatch("%S+") do byName[word]=color end
	end
	for _,c in cells do
		local name=normalize(c.key)
		table.insert(names,name)
		counts[name]=(counts[name] or 0)+1
		local color=byName[name] or "Other"
		colors[color]+=1
		if c.level then
			if not low or c.level<low.level then low=c end
			high=math.max(high or 0,c.level)
		end
	end
	local mode=analytics.Hive(names)
	local chosen=if targets[goal] then goal else mode or "Mixed Hive"
	local missing,candidate
	for _,name in targets[chosen] do
		if not counts[name] then missing=name break end
	end
	local rank=-math.huge
	for _,c in cells do
		local name=normalize(c.key)
		if counts[name]<2 or not replaceable[name] or c.equipped or c.gifted~=false or c.key:find("Gifted")
			or not c.level or c.mutation~="" or not missing or table.find(targets[chosen],name) then continue end
		local score=counts[name]*100-(c.level or 100)
		if score>rank then rank,candidate=score,c end
	end
	return {mode=mode,goal=chosen,counts=colors,missing=missing,candidate=candidate,
		train=if low and high-low.level>=2 then low else nil}
end

local function clean(s)
	return (s:gsub("<.->",""):gsub("^%s+",""):gsub("%s+$",""):gsub("%s+"," "):lower())
end
local function number(s)
	local n,suffix=clean(s):gsub(",",""):match("^([%d%.]+)%s*([kmbt]?)$")
	local scale=({k=1e3,m=1e6,b=1e9,t=1e12,[""]=1})[suffix]
	if n and tonumber(n) and scale then return tonumber(n)*scale end
end
local function badge(text)
	local have,need=text:match("([%d,%.]+%s*[KkMmBbTt]?)%s*/%s*([%d,%.]+%s*[KkMmBbTt]?)")
	if not have or not number(have) or not number(need) then return end
	return math.max(0,number(need)-number(have)),number(need)
end
local function compare(old,new)
	-- Only compare the same named bonuses in the same units.
	local function parse(rows)
		local values={}
		for _,row in rows do
			local amount,unit,label=clean(row):match("^%+?([%d%.]+)([%%x]?)%s+(.+)$")
			if not amount or not tonumber(amount) or values[label] then return end
			values[label]={unit=unit,value=tonumber(amount)}
		end
		return values
	end
	local a,b=parse(old),parse(new)
	if not a or not b or not next(a) then return end
	local improved,worse=false,false
	for key,prop in a do
		local candidate=b[key]
		if not candidate or prop.unit~=candidate.unit then return end
		if candidate.value>prop.value then improved=true end
		if candidate.value<prop.value then worse=true end
	end
	for key in b do if not a[key] then return end end
	if improved and worse then return end
	return if improved then "replace" else "keep"
end
local bees={
	Blue={"buoyant bee","tadpole bee","diamond bee","bubble bee","frosty bee","bucko bee"},
	Red={"precise bee","spicy bee","vector bee","fire bee","riley bee"},
	White={"vector bee","gummy bee","precise bee","carpenter bee"},
}
local function rank(label,preset,preferences,priority)
	local name=clean(label):gsub("^gifted ","")
	local order=0
	for entry in (priority or ""):gmatch("[^,]+") do
		order+=1
		if clean(entry)==name then return 150-order end
	end
	if name=="digital bee" then return 100 end
	for i,bee in bees[preset] or {} do if bee==name then return 90-i end end
	local i=0
	for entry in preferences:gmatch("[^,]+") do
		i+=1
		if clean(entry)==name then return 80-i end
	end
	if name:match("^[%a ]+ bee$") then return 1 end
end
local function safeSpot(center,size,root,hazards)
	local best,score
	for _,x in {-0.33,0,0.33} do
		for _,z in {-0.32,0,0.32} do
			local pos=Vector3.new(center.X+x*size.X,root.Y,center.Z+z*size.Z)
			local safety=30
			for _,danger in hazards do safety=math.min(safety,(danger-pos).Magnitude) end
			local value=safety-0.18*(pos-root).Magnitude
			if not best or value>score then best,score=pos,value end
		end
	end
	return best
end
return {Clean=clean,Badge=badge,Compare=compare,Rank=rank,SafeSpot=safeSpot}

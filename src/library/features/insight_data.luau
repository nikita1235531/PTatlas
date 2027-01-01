-- Only immutable display rows leave this module, never the player's stat tables.
local function pretty(key)
	return (key:gsub("(%l)(%u)","%1 %2"):gsub("_"," "))
end

local function inventory(data, quantity)
	local list = {}
	for key,n in (data and data.Eggs or {}) do
		if type(key)=="string" and type(n)=="number" and n>0 then
			table.insert(list,{key=key,name=pretty(key),amount=n})
		end
	end
	table.sort(list,function(a,b)
		if quantity and a.amount~=b.amount then return a.amount>b.amount end
		return a.name<b.name
	end)
	return list
end

local function gifted(bee)
	if type(bee.Gifted)=="boolean" then return bee.Gifted end
	if type(bee.IsGifted)=="boolean" then return bee.IsGifted end
	if bee.Gifted==1 or bee.Type:match("^Gifted") or bee.Traits=="Gifted" then return true end
	if type(bee.Traits)~="table" then return nil end
	return bee.Traits.Gifted==true or table.find(bee.Traits,"Gifted")~=nil
end

local function mutations(bee)
	local source=bee.Mutas or bee.Mutations or bee.Mutation
	if type(source)=="string" then return source end
	if type(source)~="table" then return "" end
	local names={}
	for k,v in source do
		if v==false then continue end
		local label=if type(k)=="string" then pretty(k) else ""
		if type(v)=="table" then
			label=tostring(v.Type or v.Name or label)
			v=v.Value or v.Amount or v.Val
		end
		if type(v)=="number" or type(v)=="string" then label=label..(if label=="" then "" else " ")..tostring(v) end
		if label~="" then table.insert(names,label) end
	end
	table.sort(names)
	return table.concat(names,", ")
end

local function hive(data, byType, liveGift)
	local cells,counts,types={}, {}, {}
	local total={gifted=0,unknown=0,mutated=0,sum=0,levels=0}
	for x,col in data and data.Honeycomb or {} do
		if type(col)~="table" then continue end
		for y,bee in col do
			local cx,cy=tonumber(tostring(x):match("%d+")),tonumber(tostring(y):match("%d+"))
			if not cx or not cy or type(bee)~="table" or type(bee.Type)~="string" or bee.Type=="" then continue end
			local name=bee.Type
			local cell={key=name,name=pretty(name),x=cx,y=cy,gifted=gifted(bee),
				equipped=type(bee.Equips)=="table" and next(bee.Equips)~=nil,
				level=tonumber(bee.Lvl or bee.Level),mutation=mutations(bee)}
			if cell.gifted==nil and liveGift then cell.gifted=liveGift(name,cx,cy) end
			if cell.gifted then total.gifted+=1 elseif cell.gifted==nil then total.unknown+=1 end
			if cell.mutation~="" then total.mutated+=1 end
			if cell.level then total.sum+=cell.level total.levels+=1 end
			if not counts[name] then table.insert(types,name) counts[name]=0 end
			counts[name]+=1
			table.insert(cells,cell)
		end
	end
	table.sort(cells,function(a,b)
		if byType and a.name~=b.name then return a.name<b.name end
		return if a.y==b.y then a.x<b.x else a.y>b.y
	end)
	table.sort(types,function(a,b) return if counts[a]==counts[b] then a<b else counts[a]>counts[b] end)
	total.types=types
	total.counts=counts
	return cells,total
end

local function projection(point,w,h,fov)
	local depth=-point.Z
	if depth<=0.01 or w<=0 or h<=0 then return end
	local k=h/(2*math.tan(math.rad(fov)*0.5)*depth)
	local x,y=w*0.5+point.X*k,h*0.5-point.Y*k
	if x>=0 and y>=0 and x<=w and y<=h then return x,y end
end

local function timedBoost(names,get,now)
	local pick,expires,combo
	for _,name in names do
		local tile=get(name)
		if not tile or type(tile.TimerStart)~="number" or type(tile.TimerDur)~="number" then continue end
		local finish=tile.TimerStart+tile.TimerDur
		if tile.TimerStart<=now and finish>now and (not expires or finish<expires) then
			pick,expires,combo=name,finish,tile.Combo
		end
	end
	if pick then return pick,math.ceil(expires-now),combo end
	return nil
end
return {Inventory=inventory,Hive=hive,Project=projection,TimedBoost=timedBoost}
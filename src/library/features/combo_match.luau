-- Columns alternate by half a cell. Translate the pattern in double-height coordinates.
local function height(x,y)
	return 2*y+(1-x%2)
end
local groups={ConvRate="Convert Rate",Gather="Gather Amount"}
local function prepare(c)
	local mutations={}
	for name in (c.mutation or ""):gmatch("[^,]+") do
		local key=name:gsub("[%d%s%%+%.%-]",""):gsub("Mul$",""):gsub("Add$","")
		mutations[(groups[key] or key):gsub(" ","")]=true
	end
	return {bee=c,mutations=mutations}
end
local function matches(cell,s,level,mutation)
	return cell~=nil and cell.bee.key==s[3] and (not s.Gifted or cell.bee.gifted==true)
		and (cell.bee.level or 1)>=level and (not mutation or cell.mutations[mutation]==true)
end

return function(catalog,list,active,known)
	local cells,results={},{}
	for _,c in list do cells[c.x*100+c.y]=prepare(c) end
	for index,def in catalog do
		local slots=def.Slots
		local first=slots[1]
		local mutation=def.Mutation and def.Mutation:gsub(" ","")
		local live=active[index]
		local best,score=nil,-math.huge
		for x=1,5 do
			if live and live.X and x~=live.X then continue end
			local offsets,low,high={},1,10
			for i,s in slots do
				local col=x+s[1]-first[1]
				if col<1 or col>5 then high=0 break end
				local dy=(height(s[1],s[2])-height(first[1],first[2])+height(x,0)-height(col,0))/2
				low,high=math.max(low,1-dy),math.min(high,10-dy)
				offsets[i]=100*col+dy
			end
			for y=low,high do
				if live and live.Y and y~=live.Y then continue end
				local value,count=0,0
				for i,key in offsets do
					local cell=cells[key+y]
					if matches(cell,slots[i],def.Level,mutation) then count+=1 value+=100
					elseif cell and cell.bee.key==slots[i][3] then value+=10
					elseif cell then value+=1 end
				end
				if value>score then
					score=value
					best={index=index,def=def,active=live~=nil,known=known[index] or live~=nil,
						count=count,missing=#slots-count,offsets=offsets,y=y,marks={}}
				end
			end
		end
		if best then
			for i,key in best.offsets do
				local id=key+best.y
				local pos=math.floor(id/100)..":"..(id%100)
				best.marks[pos]=matches(cells[id],slots[i],def.Level,mutation)
				best.offsets[i]=pos
			end
			table.insert(results,best)
		end
	end
	table.sort(results,function(a,b)
		if a.active~=b.active then return a.active end
		if a.missing~=b.missing then return a.missing<b.missing end
		if a.count~=b.count then return a.count>b.count end
		return a.index<b.index
	end)
	return results
end

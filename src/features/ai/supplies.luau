-- Compare the same field inside/outside each buff. Concurrent buffs can confound the rates.
local items={"Oil","Glue","Enzymes","Blue Extract","Red Extract","Tropical Drink","Super Smoothie"}
local samples={}
local function add(field,dt,gain,buff)
	if not field or dt<=0 or dt>3 then return end
	local rows=samples[field] or {}
	samples[field]=rows
	for _,name in items do
		local data=rows[name] or {{t=0,h=0},{t=0,h=0}}
		rows[name]=data
		local row=data[if buff(name) then 1 else 2]
		row.t+=dt
		row.h+=gain
	end
end
local function report(field)
	local lines={}
	for _,name in items do
		local pair=samples[field] and samples[field][name]
		if not pair then continue end
		local on,off=pair[1],pair[2]
		if math.min(on.t,off.t)<60 or off.h<=0 then continue end
		table.insert(lines,string.format("%s   %+.1f%%",name,100*(on.h/on.t*off.t/off.h-1)))
	end
	return table.concat(lines,"\n")
end
return {Add=add,Report=report,Reset=function() table.clear(samples) end}

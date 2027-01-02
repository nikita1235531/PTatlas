local D={}
D.themes={"Standard","Iris","Lagoon","Blue","Red","Gummy","Ultra Black"}
D.colors={"1C2031","231937","102B35","082449","301019","F4EAF5","0E0E0E"}
D.ink={"EDF2FF","FAF3FF","F0FFFD","EFFAFF","FFF4F4","281B38","FFFFFF"}
function D.code(c)
	local index=table.find(D.themes,c.theme)
	if not index then return end
	return string.format("U2-%d-%d-%d-%d-%d",index,c.ui_scale,c.hud_scale,c.hud_opacity,if c.reduce_motion then 1 else 0)
end
function D.parse(text)
	local t,a,b,c,d=text:match("^U2%-(%d)%-(%d%d%d?)%-(%d%d%d?)%-(%d%d?)%-([01])$")
	if not t or not D.themes[tonumber(t)] then return end
	a,b,c=tonumber(a),tonumber(b),tonumber(c)
	if a<60 or a>160 or b<70 or b>160 or c>85 then return end
	return {theme=D.themes[tonumber(t)],ui_scale=a,hud_scale=b,hud_opacity=c,reduce_motion=d=="1",theme_field=false}
end
function D.record(store,now,gain,seconds)
	local day=math.floor(now/86400)
	local id=tostring(day)
	local row=store[id] or {gain=0,time=0}
	row.gain+=math.max(0,gain)
	row.time+=math.max(0,seconds)
	store[id]=row
	for k in store do
		if tonumber(k)<day-6 then store[k]=nil end
	end
	return row
end
function D.week(store,now)
	local total,duration,best,date=0,0,-1,"—"
	for i=0,6 do
		local day=math.floor(now/86400)-i
		local v=store[tostring(day)]
		if v then
			total+=v.gain
			duration+=v.time
			if v.gain>best then
				best,date=v.gain,os.date("!%d.%m",day*86400)
			end
		end
	end
	return total,duration,date
end
function D.plan(text)
	local need={}
	for line in text:gmatch("[^,]+") do
		local name,n=line:match("^%s*([%w_ ]-)%s*=%s*(%d+)%s*$")
		if not name or name=="" or tonumber(n)<=0 or tonumber(n)>9e15 then return end
		name=name:gsub(" ","")
		need[name]=(need[name] or 0)+tonumber(n)
	end
	return if next(need) then need else nil
end
function D.changes(history,old,current,now)
	local keys={}
	for key in old do keys[key]=true end
	for key in current do keys[key]=true end
	for key in keys do
		local delta=(tonumber(current[key]) or 0)-(tonumber(old[key]) or 0)
		if delta~=0 then
			table.insert(history,1,{time=now,name=key,delta=delta})
			history[101]=nil
		end
	end
end
return D
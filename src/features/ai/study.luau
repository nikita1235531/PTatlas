-- Session data only. Replay holds positions, never character or world instances.
local Study = {}
local frames,head,count = {},0,0
local capacity = 1201
local clip,cursor,playing
function Study.Record(now,field,pos)
	head=head%capacity+1
	count=math.min(count+1,capacity)
	frames[head]={time=now,field=field,pos=pos}
end
function Study.Play(now)
	clip={}
	for i=count-1,0,-1 do
		local row=frames[(head-i-1)%capacity+1]
		if now-row.time<=300 then table.insert(clip,row) end
	end
	if #clip==0 then clip=nil return false end
	local low,high=clip[1].pos,clip[1].pos
	for _,row in clip do
		low,high=low:Min(row.pos),high:Max(row.pos)
	end
	Study.Center,Study.Size=(low+high)/2,high-low
	cursor,playing=clip[1].time,true
	return true
end
function Study.Stop() clip=nil end
function Study.Pause()
	if clip then playing=not playing end
end
function Study.Replay(dt)
	if not clip then return end
	local last=clip[#clip].time
	if playing then cursor=math.min(last,cursor+dt) end
	if cursor>=last then playing=false end
	local lo,hi=1,#clip
	while lo<hi do
		local mid=math.ceil((lo+hi)/2)
		if clip[mid].time>cursor then hi=mid-1 else lo=mid end
	end
	local row=clip[lo]
	local path={}
	for i=lo-1,math.max(1,lo-7),-1 do
		if clip[i].field~=row.field or clip[i+1].time-clip[i].time>1 then break end
		table.insert(path,clip[i].pos)
	end
	return row,path,math.floor(cursor-clip[1].time),math.ceil(last-clip[1].time),playing
end
function Study.Seek(dt)
	if clip then cursor=math.clamp(cursor+dt,clip[1].time,clip[#clip].time) end
end

-- Require stable observations to avoid learning fields crossed mid-flight.
local transitions,spawns={},{}
local windy,candidate,since,lastSeen
function Study.Windy(field,now)
	if lastSeen and now-lastSeen>30 then windy,candidate=nil,nil end
	if not field then candidate=nil return end
	lastSeen=now
	if candidate~=field then candidate,since=field,now return end
	if now-since<1 then return end
	if not windy then
		spawns[field]=(spawns[field] or 0)+1
	elseif windy~=field then
		local row=transitions[windy] or {}
		transitions[windy]=row
		row[field]=(row[field] or 0)+1
	end
	windy=field
end
function Study.Forecast()
	local best,n,total=nil,0,0
	for name,hits in (if windy then transitions[windy] or {} else spawns) do
		total+=hits
		if hits>n or hits==n and name<best then best,n=name,hits end
	end
	return windy,if total>=3 then best else nil,n,total
end

-- Each field and boost state gets its own paired trials. Recheck the loser
-- after five minutes, and never write an experimental mode into the profile.
local trials={}
local function lane(field,boost)
	local key=field..(if boost then ":boost" else ":base")
	local pair=trials[key]
	if not pair then
		pair={Universe={time=0,gain=0},Atlas={time=0,gain=0},mode="Universe",phase="first",elapsed=0}
		trials[key]=pair
	end
	return pair
end
local function rate(row) return if row.time>0 then row.gain*60/row.time else 0 end
function Study.UseAI(field,boost)
	return lane(field,boost).mode=="Universe"
end
function Study.Compare(field,boost,seconds,gain)
	local pair=lane(field,boost)
	local sample=pair[pair.mode]
	sample.time+=seconds
	sample.gain+=gain
	pair.elapsed+=seconds
	if pair.elapsed>=(if pair.phase=="winner" then 300 else 90) then
		pair.elapsed=0
		if pair.phase=="first" then
			pair.mode,pair.phase="Atlas","second"
		elseif pair.phase=="winner" then
			pair.mode=if pair.mode=="Universe" then "Atlas" else "Universe"
			pair.phase="second"
		else
			local a,u=rate(pair.Atlas),rate(pair.Universe)
			pair.mode=if a>u*1.05 then "Atlas" elseif u>a*1.05 then "Universe" else pair.winner or "Universe"
			pair.winner,pair.phase=pair.mode,"winner"
			for _,row in {pair.Universe,pair.Atlas} do
				if row.time>180 then row.gain*=180/row.time row.time=180 end
			end
		end
	end
	return pair.mode,rate(pair.Universe),rate(pair.Atlas),pair.phase=="winner",pair.elapsed
end
function Study.ClearFrames()
	table.clear(frames)
	clip=nil
	head,count=0,0
end
function Study.Reset()
	table.clear(trials)
	table.clear(transitions)
	table.clear(spawns)
	windy,candidate,lastSeen=nil,nil,nil
	Study.ClearFrames()
end
return Study

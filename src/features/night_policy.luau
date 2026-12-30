-- Wall-clock times survive server changes. Never extend the original deadline.
local Night = {}
function Night.new(now,profile,field,cfg)
	return {
		version=1, profile=profile, field=field, started=now, deadline=now+3600*math.clamp(cfg.night_hours,1,12),
		running=true, updated=now, progress=now, stage=0, idle=0, honey=0, tokens=0, kills=0,
		pots=0, resumes=0, retries=0, interventions=0, spent=0, blocked=0,
		limit=math.clamp(cfg.night_limit,0,500), planters=cfg.night_planters, mobs=cfg.night_mobs,
		recover=cfg.night_recover, resume=cfg.night_resume, reconnect=cfg.night_rejoin, low=cfg.night_low,
		fps=cfg.night_fps, alerts=cfg.night_alerts, rest={}, schedule={},
	}
end

function Night.valid(s)
	if type(s)~="table" or s.version~=1 or type(s.profile)~="string" or type(s.field)~="string" then return false end
	for _,key in {"started","deadline","updated","progress","stage","idle","honey","tokens","kills","pots",
		"resumes","retries","interventions","spent","blocked","limit","fps"} do
		local x=s[key]
		if type(x)~="number" or not (x>=0 and x<math.huge) then return false end
	end
	if type(s.running)~="boolean" or s.updated<s.started or s.updated>s.deadline or s.spent>s.limit then return false end
	for _,key in {"returnUntil","waitSince","still","peak","taskErrors","skipped"} do
		if s[key]~=nil and type(s[key])~="number" then return false end
	end
	if type(s.schedule)~="table" then return false end
	for _,pot in s.schedule do
		if type(pot)~="table" or type(pot.name)~="string" or type(pot.field)~="string"
			or type(pot.at)~="number" or pot.at<0 or pot.at>1e11 then return false end
	end
	return s.deadline>s.started and s.deadline-s.started<=43200 and s.limit<=500 and s.fps>=20 and s.fps<=60
		and type(s.rest)=="table" and type(s.schedule)=="table"
end

function Night.allowed(s,name,now,cfg)
	if not s then return true end
	if name=="menus" or name=="setfield" then return true end
	if now<(s.returnUntil or 0) then return false end
	if name=="fireflies" then return cfg~=nil and cfg.fireflies==true end
	if name=="toys" or name=="nightmatch" then return cfg~=nil and cfg.toys_enabled==true and cfg.memorymatch_night==true end
	return (name=="planters" and s.planters) or (name=="monsters" and s.mobs) or false
end

-- Limit attempts, including failed requests. Only reusable planters and sprinklers are free.
local free = {["Sprinkler Builder"]=true}
for _,name in {"Plastic","Candy","Red Clay","Blue Clay","Tacky","Pesticide","Petal","Heat-Treated","Hydroponic"} do
	free[name.." Planter"]=true
end
free["The Planter Of Plenty"]=true
function Night.spend(s,item)
	if not s then return true end
	if type(item)~="table" or type(item.Name)~="string" then return false end
	if free[item.Name] then return true end
	local n=math.max(1,math.ceil(tonumber(item.Amount or item.Count) or 1))
	if item.Name:find("Planter",1,true) or s.spent+n>s.limit then
		s.blocked+=1
		return false
	end
	s.spent+=n
	return true
end

function Night.step(s,now,x)
	local dt=math.max(0,math.min(now,s.deadline)-s.updated)
	s.updated=math.min(now,s.deadline)
	if now>=s.deadline then return "stop" end
	if dt>5 then s.idle+=dt end
	if x.gain>0 then s.honey+=x.gain end
	-- Passive pollen and honey gains do not prove a blocked walk is moving.
	if s.recover and x.moving and not x.moved and not x.waiting and not x.converting then
		s.still = (s.still or 0) + math.min(dt, 2)
	else
		s.still = 0
	end
	if (x.pollen and s.still == 0) or x.harvest or x.kill or x.picked or (x.gain>0 and not x.moving and not x.converting) then
		s.progress,s.stage=now,0
		s.still=0
		return
	end
	if x.waiting then
		s.progress,s.stage,s.still=now,0,0
		return
	end
	local age=now-s.progress
	if age>=30 and dt<=5 then s.idle+=dt end
	if not s.recover then return end
	local action
	if age>=600 and s.stage<5 then
		s.stage=5
		action="connection"
	elseif age>=300 and s.stage<4 then
		s.stage=4
		action="hive"
	elseif age>=120 and s.stage<3 then
		s.stage=3
		s.returnUntil=now+90
		action="field"
	elseif age>=30 and s.stage<2 then
		s.stage=2
		action="retry"
	elseif s.still>=10 and s.stage<1 then
		s.stage=1
		action="route"
	end
	if action then s.interventions+=1 end
	return action
end
return Night

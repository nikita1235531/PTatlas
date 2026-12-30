local fs=require("@lune/fs")
local r=require("@lune/roblox")
local V=r.Vector3
local script=assert(loadstring(fs.readFile("src/features/battle.luau")))
setfenv(script,setmetatable({Vector3=V},{__index=getfenv()}))
local battle=script()
local zone={Position=V.zero,Size=V.new(110,1,100)}
local field="Coconut Field"
local wall=86400*100+1000
local now,run,ticks,pickups=100,nil,0,0
local items={CrabCoconut={},Avoid={},LastKill={},WindyMob={},TokensIdMap={}}
local start=V.new(30,0,0)
local target=battle.Dodge(start,V.zero,V.zero,zone,"crab",items,now,42,1)
assert(target.Z>0 and target.Magnitude>26)
items.CrabCoconut[target]={End=now+0.65}
local escape=battle.Dodge(start,V.zero,V.zero,zone,"crab",items,now,42,1)
assert((escape-target).Magnitude>22 and escape.Magnitude>26)
items.CrabCoconut[target]=nil
local cfg={crab=true,autofarm=true,boss_tween=true,boss_speed=42,boss_loot_time=12,windy_min=1,windy_max=25}
local root={Position=start,CFrame=r.CFrame.new(start),Parent=true}
local state={Root=root,Active=true,Humanoid={Health=100,WalkSpeed=24,Move=function() end}}
local body={Position=V.zero,AssemblyLinearVelocity=V.zero}
local model={Name="Coconut Crab (Lvl 12)",Parent=true,PrimaryPart=body,FindFirstChild=function() end,FindFirstChildOfClass=function() end}
items.CocoCrab=model
local function spawn(id,age)
	local pos=V.new(-30,0,0)
	items.TokensIdMap[id]={Position=pos,Field=field,Born=now-age,End=now+20,Bucket1={[id]=pos}}
end
local onWait,heartbeat,rush
state.Context={}
local thorns={}
local spawners={}
local folder={FindFirstChild=function(_,name) return spawners[name] end}
local mods={
	["@s/features/boss_timer"]=require("../../src/features/boss_timer"),
	["@s/core/listeners"]={Add=function() end},
	["@s/core/manager"]={Add=function(name,fn,_,_,priority)
		if name=="boss_spawn" then assert(priority==5) rush=fn else run=fn end
	end,EnabledTasks={},Priorities={challenges=4}},
	["@s/core/config"]={State=cfg,GetUpdateEvent=function() end},["@s/state"]=state,
	["@s/library/preferences"]={Text=function(v) return v end},
	["@s/features/battle"]=battle,["@s/listeners/state"]={Items=items},
	["@s/movement/field"]={Set=function() end,FieldNames={[field]=true},Find=function() return field end},
	["@s/remotes"]={InRoboRound=function() return false end,IsMobReady=function() return false end},
	["@s/movement"]={Move=function() return true end},["@s/services"]={TweenService={Create=function(_,_,_,goals)
		return {Play=function() ticks+=1 root.CFrame=goals.CFrame root.Position=root.CFrame.Position end,Cancel=function() end}
	end}},
	["@s/movement/token_walk"]={Reachable=function() return true end,Collect=function(ctx,pos,b,id)
		assert(ctx.Loot and id~=3)
		items.TokensIdMap[id]=nil
		pickups+=1
		return true
	end},
}
mods["@s/services"].RunService={PreSimulation={Wait=function()
	root.Position=root.CFrame.Position
	ticks+=1
	now+=0.05
	onWait()
	return 0.05
end},Heartbeat={Connect=function(_,fn) heartbeat=fn end}}
local function load(path)
	local fn=assert(loadstring(fs.readFile("src/"..path..".luau")))
	setfenv(fn,setmetatable({Vector3=V,Enum=r.Enum,TweenInfo={new=function() end},
		workspace={FindFirstChild=function(_,key)
			if key=="Particles" then return {FindFirstChild=function(_,k)
				assert(k=="WTs")
				return {GetChildren=function() return thorns end}
			end} end
			return folder
		end,FlowerZones={FindFirstChild=function() return zone end}},
		require=function(key) return assert(mods[key],key) end,os={clock=function() return now end,time=function() return wall end},
		task={wait=function(dt) now+=dt assert(now<1025) onWait() end}},{__index=getfenv()}))
	return fn()
end
mods["@s/features/vicious_thorn"]=load("features/vicious_thorn")
mods["@s/features/rewards"]=load("features/rewards")
load("tasks/main/21.bosses")
local late=false
onWait=function()
	if ticks==2 and not items.LastKill.CoconutCrab then
		items.LastKill.CoconutCrab=now
		spawn(1,0) spawn(3,10)
	elseif now>103 and not late then late=true spawn(2,0) end
end
assert(run({})==false and pickups==2 and ticks==2 and late)
cfg.field="Rose Field"
mods["@s/movement/field"].FieldNames[cfg.field]=true
cfg.crab=false cfg.windy=true
items.WindyMob[model]=true
model.Name="Windy Bee (Lvl 12)"
now=170
onWait=function() if not items.LastKill["Windy Bee"] then items.LastKill["Windy Bee"]=now spawn(4,0) end end
assert(run({})==false and pickups==3)
local escaped=table.clone(model)
items.WindyMob={[escaped]=true}
onWait=function() escaped.Parent=nil spawn(5,0) end
assert(run({})==false and pickups==3)
print("Crab hazard dodge, Windy Tween, delayed drops, stale tokens and despawn without kill passed")
items.WindyMob={}
now=175
items.LastKill["Windy Bee"]=now
items.TokensIdMap[5]=nil
spawn(6,0)
onWait=function() end
assert(run({})==false and pickups==4)
assert(run({})==true and pickups==4)
print("Late kill delivery triggers a single pickup pass")
cfg.windy=false cfg.field=nil
for index,row in {{"snail","StumpSnail"},{"king_beetle","KingBeetle"},{"tunnel_bear","TunnelBear"},{"commando","Commando"},{"stick_bug","StickBug"},{"snowbear","Snowbear"}} do
	local boss=table.clone(model)
	local hp={Health=100}
	boss.FindFirstChildOfClass=function() return hp end
	items[row[2]]=if index<4 then boss else {[boss]=true}
	cfg[row[1]]=true
	now+=2
	local before=pickups
	onWait=function()
		if hp.Health==0 then return end
		hp.Health=0
		spawn(100+index,0)
		items.TokensIdMap[100+index].Field="None"
		if row[1]=="tunnel_bear" then
			items.TunnelBear=nil -- Target clears on the same frame as the kill.
			items.TokensIdMap[100+index].Position=V.new(58,0,0)
		end
	end
	assert(run({})==false,row[1])
	assert(pickups==before+1,row[1].." missed reward")
	if row[1]=="king_beetle" then
		items.KingBeetle=nil
		now+=1
		items.LastKill["King Beetle Cave"]=now
		local after=now
		local count=pickups
		spawn(99,0)
		items.TokensIdMap[99].Position=root.Position
		assert(run({})==true and now==after and pickups==count,"Duplicate rewards after HP-only kill")
		items.TokensIdMap[99]=nil
	end
	cfg[row[1]]=false
end
print("Six additional live boss targets and HP completion passed")

-- Exercise the entire path, not just the destination. Old profiles allowed 6.
local checks=0
for key,profile in battle.Orbits do
	for _,speed in {24,75} do
		for _,side in {-1,1} do
			for _,enemy in {V.zero,V.new(40,0,35),V.new(-39,0,-12)} do
				local pos=V.new(0,0,0)
				local function nextGoal()
					return battle.Dodge(pos,enemy,V.zero,zone,key,items,now,speed,side,6)
				end
				for i=1,36 do
					local goal=assert(nextGoal(),key)
					local gap=battle.Distance(pos,enemy)
					local travel=math.min(speed*0.1,battle.Distance(pos,goal))
					local after=pos:Lerp(goal,travel/math.max(0.001,battle.Distance(pos,goal)))
					assert(math.abs(goal.X)<=50 and math.abs(goal.Z)<=45,key)
					for sample=1,8 do
						local d=battle.Distance(pos:Lerp(goal,sample/8),enemy)
						assert(d+0.011>=math.min(gap,profile.min),key)
					end
					if gap<profile.min then assert(battle.Distance(after,enemy)>gap,key) end
					pos=after
					checks+=1
				end
				assert(battle.Distance(pos,enemy)>=profile.min,key)
			end
			local entry=battle.Dodge(V.new(100,0,0),V.zero,V.zero,zone,key,items,now,speed,side,6,true)
			assert(entry.X>=profile.min and entry.X<=50,key)
		end
	end
end
print("Boss clearance steps",checks)

-- Run the real hunt loop from outside the field with legacy radii.
local fields=mods["@s/movement/field"]
fields.Find=function(pos) return if math.abs(pos.X)<=55 then field else nil end
cfg.vicious_min,cfg.vicious_max,cfg.mondo_time=1,25,60
cfg.vicious_loot=true
for _,key in {"mondo","vicious"} do
	field=if key=="mondo" then "Mountain Top Field" else "Rose Field"
	fields.FieldNames[field]=true
	cfg[key]=true
	cfg["radius_"..key]=15
	for _,mode in {"Walk","Tween"} do
		local hp={Health=100}
		local boss=table.clone(model)
		boss.FindFirstChildOfClass=function() return hp end
		if key=="mondo" then items.Mondo=boss else items.Vicious={Instance=boss,Field=field,Lvl=5} end
		cfg["tactic_"..key]=mode
		local limit=battle.Orbits[key].min
		local entered,steps=false,0
		root.Position=V.new(100,0,0)
		mods["@s/movement"].Move=function(target,name)
			assert(name==field and target.X>=limit and not entered)
			entered=true
			root.Position=target
			root.CFrame=r.CFrame.new(target)
			return true
		end
		local direction=V.zero
		state.Humanoid.Move=function(_,v) direction=v end
		onWait=function()
			if hp.Health<=0 then return end
			assert(entered)
			if mode=="Walk" then root.Position+=direction*0.09*state.Humanoid.WalkSpeed end
			assert(root.Position.Magnitude>=limit-0.01,key.." "..mode)
			steps+=1
			if steps==12 then hp.Health=0 spawn(75,0) items.TokensIdMap[75].Position=V.zero end
		end
		now+=2
		local before=pickups
		assert(run({})==false and entered and steps==12,key.." "..mode)
		assert(pickups==before+1,key.." missed reward")
	end
	cfg[key]=false
end
cfg.vicious_loot=false
print("Mondo and Vicious field entry and combat passed in Walk and Tween")
do
	local routeName="@s/movement/pathfinding/route_tween"
	local oldMove,oldRoute=mods["@s/movement"].Move,mods[routeName]
	cfg.vicious,cfg.tactic_vicious=true,"Walk"
	field="Rose Field"
	local function spike(x,name)
		return {Name=name or "WaitingThorn",Position=V.new(x,2,0),Parent=true,IsA=function(_,t) return t=="BasePart" end}
	end
	for _,kind in {"walk","flight","rush","same","late","timeout","cancel"} do
		now+=2
		cfg.route_tween,cfg.boss_rush=kind=="flight",kind=="rush"
		local bee=table.clone(model)
		bee.PrimaryPart={Position=V.new(6,0,0),AssemblyLinearVelocity=V.zero}
		items.Vicious={Instance=bee,Field=field,Lvl=5}
		local thorn=spike(6)
		thorns={spike(6,"AttackSpike"),spike(100)}
		if kind~="late" then table.insert(thorns,thorn) end
		root.Position=V.xAxis*(if kind=="same" then 12 else 100)
		local ctx,dir,landed,triggered,combat={},V.zero,false,false,false
		local function land(point,valid)
			if valid then assert(valid()) end
			if kind=="late" and not landed then
				table.insert(thorns,thorn)
			else
				assert(point.X==6 and point.Z==0,kind)
			end
			landed=true
			root.Position=point+V.xAxis*3
			return true
		end
		mods[routeName]={ToBoss=land,ToField=land}
		mods["@s/movement"].Move=function(point) return land(point) end
		state.Humanoid.Move=function(_,v) dir=v end
		onWait=function()
			if kind=="cancel" then ctx.Cancelled=true return end
			if triggered then
				combat=true
				ctx.Cancelled=true
				return
			end
			root.Position+=dir*state.Humanoid.WalkSpeed*0.04
			if math.abs(root.Position.X-6)<=0.55 and kind~="timeout" then
				triggered=true
				thorn.Parent=nil
				table.clear(thorns)
			end
		end
		local since=now
		if cfg.boss_rush then items.BossRevision=now rush(ctx) else run(ctx) end
		assert(landed or kind=="same",kind)
		if kind=="timeout" then
			assert(now-since>=4 and now-since<4.2 and not combat)
		elseif kind=="cancel" then
			assert(now-since<0.2 and not combat)
		else
			assert(triggered and combat,kind)
		end
		assert(dir==V.zero)
	end
	thorns={}
	cfg.vicious,cfg.route_tween,cfg.boss_rush=false,false,false
	items.Vicious=nil
	mods["@s/movement"].Move,mods[routeName]=oldMove,oldRoute
	print("Vicious waiting thorn, same-field approach, Walk, Tween, rush, streaming, timeout and cancellation passed")
end
do
	field="Mountain Top Field"
	cfg.mondo,cfg.mondo_farm,cfg.mondo_farm_seconds=true,true,2
	cfg.tactic_mondo="Default"
	local hp={Health=100}
	items.Mondo=table.clone(model)
	items.Mondo.FindFirstChildOfClass=function() return hp end
	local walks,farms=0,0
	root.Position=V.new(45,0,0)
	state.Humanoid.Move=function(_,v) if v.Magnitude>0 then walks+=1 end end
	mods["@s/tasks"]={Farm=function(options)
		assert(hp.Health==0 and options.IgnoreConvert)
		farms+=1
	end}
	onWait=function() if walks>=2 then hp.Health=0 end end
	now+=2
	run({})
	assert(walks>=2 and farms>=39 and farms<=41)
	cfg.mondo,cfg.mondo_farm=false,false
	print("Mondo walks during combat and farms the mountain after victory")
end
for key,profile in battle.Orbits do
	local pos=V.new(profile.min+2,0,0)
	local velocity=V.new(16,0,0)
	local goal=battle.Dodge(pos,V.zero,velocity,zone,key,items,now,24,1,6)
	local step=pos:Lerp(goal,math.min(1,2.4/(goal-pos).Magnitude))
	assert(battle.Distance(step,velocity*0.1)>=profile.min,key)
	assert(step.X>pos.X,key)
end
print("Early retreat from closing bosses passed")

-- An urgent boss waits for the active sprout task to finish.
cfg.boss_rush,cfg.route_tween,cfg.baby_love=true,false,true
field="Mountain Top Field"
state.Task1={Name="sprouts"}
local hp={Health=100}
local mondo=table.clone(model)
mondo.FindFirstChildOfClass=function() return hp end
items.Mondo=mondo
items.BossRevision=1
heartbeat()
assert(not state.Context.Cancelled) -- disabled target
cfg.mondo=true
items.BossRevision+=1
mods["@s/remotes"].InRoboRound=function() return true end
heartbeat()
assert(not state.Context.Cancelled)
mods["@s/remotes"].InRoboRound=function() return false end
items.BossRevision+=1
heartbeat()
assert(not state.Context.Cancelled and not state.Context.Cancelled2)
table.clear(state.Context)
state.Task1={Name="boss_spawn"}
local flights=0
root.Position=V.new(100,0,0)
mods["@s/movement/pathfinding/route_tween"]={ToBoss=function(point,valid)
	assert(valid() and point.X>=battle.Orbits.mondo.min)
	flights+=1
	root.Position=point
	root.CFrame=r.CFrame.new(point)
	heartbeat()
	assert(valid())
	return true
end}
onWait=function() hp.Health=0 end
assert(rush(state.Context)==false and flights==1 and not cfg.route_tween)
assert(rush(state.Context)==true and flights==1)
items.Mondo=table.clone(mondo)
hp.Health=100
items.BossRevision+=1
heartbeat()
items.Mondo=nil
assert(rush(state.Context)==true and flights==1)
print("Urgent live boss dispatch, toggles, cancellation, safe arrival and despawn passed")
-- A fresh spawn waits until combat and loot have finished.
now+=10
field="Coconut Field"
cfg.crab=true
local crab=table.clone(model)
mondo=table.clone(mondo)
items.CocoCrab,items.NewBoss=crab,crab
items.BossRevision+=1
root.Position=start
root.CFrame=r.CFrame.new(start)
local queued=false
onWait=function()
	if not queued then
		items.Mondo,items.NewBoss=mondo,mondo
		items.BossRevision+=1
		queued=true
		items.LastKill.CoconutCrab=now
	end
	heartbeat()
	assert(not state.Context.Cancelled and not state.Context.Cancelled2,"active fight interrupted")
end
cfg.field="Rose Field"
mods["@s/movement/pathfinding/route_tween"].ToField=function() error("unnecessary field detour") end
assert(rush(state.Context)==false and queued and not state.Context.Cancelled)
cfg.field=nil
table.clear(state.Context)
field="Mountain Top Field"
root.Position=V.new(100,0,0)
onWait=function()
	heartbeat()
	assert(not state.Context.Cancelled)
	hp.Health=0
end
assert(rush(state.Context)==false and flights==2)
print("Boss queue finishes combat and loot without a field detour")

-- A ready crab appears during the lower airborne pass. Stay locked for >5s.
now+=65
field="Coconut Field"
cfg.boss_rush,cfg.mondo,cfg.baby_love=false,false,false
cfg.field="Rose Field"
items.CocoCrab=nil
mods["@s/remotes"].IsMobReady=function(name) return name=="CoconutCrab" end
local arrival,held,returned,defeated=nil,nil,false,false
local jumped,stayed,replaced=false,false,false
local route=mods["@s/movement/pathfinding/route_tween"]
route.ToField=function(point,valid)
	assert(valid())
	if not arrival then
		assert(point==V.new(0,8,-10))
		arrival=now
	else
		assert(held and now-held>6 and point==zone.Position)
		returned=true
		field=cfg.field
	end
	root.CFrame=r.CFrame.new(point)
	root.Position=point
	return true
end
local selected
fields.Set=function(name,farm) if farm then selected=name end end
onWait=function()
	assert(now-arrival<18)
	if not items.CocoCrab then
		if now-arrival<1.9 then assert(root.Position.Y==8) end
		if root.Position.Y==5 then
			assert(now-arrival>=2)
			items.CocoCrab=table.clone(crab)
		end
	elseif not held and root.Position.Y==14 and battle.Distance(root.Position,body.Position)>=31 then
		held=now
		cfg.crab_height=40 -- profile from before the clearance fix
		body.Position=V.new(3,1,0)
	elseif held and now-held>1 and now-held<1.25 then
		body.Position+=V.new(0,4,0)
		body.AssemblyLinearVelocity=V.new(0,80,0)
		if body.Position.Y>=13 then
			assert(root.Position.Y==14 and battle.Distance(root.Position,body.Position)>31)
			jumped=true
		end
	elseif held and now-held>=1.25 and now-held<1.6 then
		body.Position=V.new(3,1,0)
		body.AssemblyLinearVelocity=V.zero
		assert(root.Position.Y==14 and battle.Distance(root.Position,body.Position)>31)
		stayed=true
	elseif held and now-held>2 and not replaced then
		items.CocoCrab.Parent=nil
		items.CocoCrab=table.clone(crab)
		replaced=true
	elseif held and now-held>6 and not defeated then
		assert(jumped and stayed and replaced)
		assert(root.Position.Y==14 and battle.Distance(root.Position,body.Position)>=28)
		defeated=true
		items.LastKill.CoconutCrab=now
	end
end
assert(run({})=="farm" and returned and selected==cfg.field)
now+=2
cfg.crab=false cfg.mondo_loot=true
items.LastKill["Mondo Chick"]=now
onWait=function() end
selected=nil
assert(run({})=="farm" and selected==cfg.field)
now+=2
items.LastKill["Mondo Chick"]=now
local ctx={}
onWait=function() ctx.Cancelled=true end
assert(run(ctx)==false)
print("Airborne spawn, moving crab, stationary hold, field return and cancellation passed")

-- The UI countdown, not only an already replicated monster, can interrupt field travel.
cfg.boss_rush,cfg.baby_love,cfg.mondo_loot=true,true,false
cfg.field=nil
local label={Visible=true,Text="Timer: 00:01",IsA=function(_,kind) return kind=="TextLabel" end}
local gui={FindFirstChild=function() return label end}
local point=V.new(12,0,9)
local node={FindFirstChild=function(_,name) if name=="TimerGui" then return gui end end,
	IsA=function(_,kind) return kind=="BasePart" end,GetPivot=function() return r.CFrame.new(point) end}
mods["@s/remotes"].IsMobReady=function() return false end
items.CocoCrab=nil
items.TunnelBear,items.KingBeetle,items.Commando,items.StumpSnail=nil,nil,{},nil
local trips=0
for _,pair in {{"tunnel_bear","TunnelBear"},{"king_beetle","King Beetle Cave"},{"commando","Commando Chick"},
	{"snail","StumpSnail","Stump Field"},{"crab","CoconutCrab","Coconut Field"}} do
	now+=65
	field=pair[3] or "Rose Field"
	fields.FieldNames[field]=true
	cfg[pair[1]]=true
	spawners[pair[2]]=node
	state.Task1={Name="setfield"}
	table.clear(state.Context)
	label.Visible=true
	heartbeat()
	assert(not state.Context.Cancelled)
	now+=0.2
	label.Visible=false
	heartbeat()
	assert(state.Context.Cancelled and state.Context.Cancelled2,pair[1])
	table.clear(state.Context)
	state.Task1={Name="boss_spawn"}
	route.ToBoss=function(target,valid)
		assert(valid() and target==(if pair[1]=="crab" then point+V.new(0,8,0) else point))
		trips+=1
		state.Context.Cancelled=true
		return false
	end
	assert(rush(state.Context)==false)
	cfg[pair[1]]=false
end
assert(trips==5)
print("Ready timers interrupt field travel before all five models spawn")

-- Ordinary field drops must never start a loot pass after Vicious Bee.
cfg.vicious,cfg.boss_rush,cfg.baby_love,cfg.mondo_loot=true,false,false,false
cfg.field="Mountain Top Field"
table.clear(state.Context)
local returns,before,death=0,pickups,0
route.ToField=function(target,valid)
	assert(valid() and now==death and target==zone.Position)
	returns+=1
	field=cfg.field
	root.Position=target
	root.CFrame=r.CFrame.new(target)
	return true
end
for _,kind in {"Vicious Bee","Gifted Vicious Bee"} do
	now+=10
	field="Rose Field"
	root.Position=start
	root.CFrame=r.CFrame.new(start)
	local bee=table.clone(model)
	local health={Health=100}
	bee.FindFirstChildOfClass=function() return health end
	items.Vicious={Instance=bee,Field=field,Lvl=5,Gifted=kind=="Gifted Vicious Bee"}
	onWait=function()
		assert(health.Health>0,"unexpected reward wait")
		health.Health=0
		death=now
		spawn(90,0)
	end
	assert(run({})=="farm" and now==death and field==cfg.field)
	assert(pickups==before and items.TokensIdMap[90])
	if kind=="Vicious Bee" then
		cfg.vicious_daily,cfg.boss_rush=true,true
		state.Task1={Name="setfield"}
		table.clear(state.Context)
		items.Vicious={Instance=table.clone(model),Field=field,Lvl=5,Gifted=true}
		now+=1
		heartbeat()
		assert(not state.Context.Cancelled,"HP-only victory did not count")
		cfg.vicious_daily,cfg.boss_rush=false,false
	end
	items.Vicious=nil
	now+=1
	items.LastKill[kind]=now
	assert(run({})==true,"duplicate kill was handled twice")
end
assert(returns==2)
now+=10
items.LastKill["Gifted Vicious Bee"]=now
assert(run({})=="farm" and returns==2 and pickups==before)
print("Vicious and Gifted Vicious return immediately, including same-field and delayed kills")

-- Continuous Ready without a replicated target must never cause a shuttle loop.
cfg.vicious,cfg.boss_rush,cfg.tunnel_bear,cfg.king_beetle=false,true,true,true
cfg.baby_love=true
items.KingBeetle,items.TunnelBear=nil,nil
now+=80
state.Task1={Name="boss_spawn"}
table.clear(state.Context)
local arrivals=0
route.ToBoss=function(target,valid)
	assert(valid() and target==point)
	arrivals+=1
	root.Position=point
	return true
end
onWait=function() heartbeat() end
local succeed=route.ToBoss
local failures=0
cfg.king_beetle=false
route.ToBoss=function(_,valid) assert(valid()) failures+=1 return false end
root.Position=V.new(100,0,0)
now+=1
assert(rush(state.Context)==false and failures==1)
now+=3
assert(rush(state.Context)==true and failures==1)
now+=4
route.ToBoss=succeed
assert(rush(state.Context)==false and arrivals==1)
root.Position=V.new(100,0,0)
label.Visible=true
now+=1
heartbeat()
label.Visible=false
now+=2
assert(rush(state.Context)==true and arrivals==1)
now+=15
assert(rush(state.Context)==false and arrivals==2,"Countdown lost during backoff")
cfg.king_beetle=true
root.Position=V.new(100,0,0)
now+=1
assert(rush(state.Context)==false and arrivals==3)
for i=1,5 do
	root.Position=V.new(100,0,0)
	now+=20
	state.Task1={Name="setfield"}
	heartbeat()
	assert(not state.Context.Cancelled)
	state.Task1={Name="boss_spawn"}
	assert(rush(state.Context)==true and run(state.Context)==true)
end
assert(arrivals==3)
label.Visible=true
now+=1
heartbeat()
label.Visible=false
now+=1
assert(rush(state.Context)==false and arrivals==4)
print("Two Ready timers are consumed once and rearmed by a real countdown")

cfg.king_beetle,cfg.tunnel_bear,cfg.baby_love=false,false,false
cfg.vicious,cfg.vicious_daily,cfg.vicious_ignore=true,true,false
state.Task1={Name="setfield"}
field="Rose Field"
local function wakes()
	table.clear(state.Context)
	now+=1
	heartbeat()
	return state.Context.Cancelled==true
end
wall=86400*102-10
items.LastKill["Vicious Bee"]=nil
items.LastKill["Gifted Vicious Bee"]=now
items.Vicious={Instance=table.clone(model),Field=field,Lvl=5,Gifted=false}
assert(not wakes(),"Gifted kill must count toward daily reward")
local other=table.clone(model)
items.ViciousTargets={[other]={Instance=other,Field=field,Lvl=8,Gifted=true}}
cfg.vicious_ignore,cfg.vicious_gifted=true,true
assert(wakes(),"A second eligible Gifted must be considered when the current target is normal")
items.ViciousTargets={}
cfg.vicious_ignore,cfg.vicious_gifted=false,false
items.Vicious.Gifted=true
for _,first in {true,false} do
	cfg.gifted_first=first
	cfg.vicious_ignore=false
	assert(not wakes())
	cfg.vicious_ignore=true
	assert(wakes())
end
cfg.vicious_ignore=false
now+=11
wall+=11
assert(wakes(),"Daily reward must reset at UTC midnight")
items.LastKill["Vicious Bee"]=now
wall+=2
assert(not wakes())
cfg.vicious=false
cfg.snowbear=true
local group={[table.clone(model)]=true,[table.clone(model)]=true}
items.Snowbear=group
local first=next(group)
first.PrimaryPart=nil
assert(wakes(),"Incomplete first model hides a live boss")
first.PrimaryPart=body
first.FindFirstChildOfClass=function() return {Health=0} end
assert(wakes(),"Defeated first model hides a live boss")
print("Daily Vicious limits and simultaneous models passed")

cfg.boss_rush,cfg.snowbear=false,false
cfg.field="Rose Field"
label.Visible=true
onWait=function() end
route.ToField=function(target,valid)
	assert(valid() and target==zone.Position)
	root.Position=target
	field=cfg.field
	return true
end
for key,arena in {king_beetle="King Beetle Cave",tunnel_bear="TunnelBear",commando="Commando Chick"} do
	cfg[key]=true
	now+=2
	root.Position=V.new(100,0,0)
	assert(not fields.Find(root.Position))
	items.LastKill[arena]=now
	local old=pickups
	spawn(91,0)
	items.TokensIdMap[91].Position=root.Position
	items.TokensIdMap[91].Field="None"
	assert(run({})=="farm" and pickups==old+1,"Missed delayed arena kill: "..arena)
	cfg[key]=false
end
print("Delayed arena kills collect local rewards and return to field")
do
	local here=V.new(45,0,0)
	local spike=V.new(45,0,10)
	local drops={CrabCoconut={},Avoid={},TokensIdMap={
		[1]={Position=spike,PriorityName="Impale",Field="M",End=25,Bucket1={[1]=spike}},
		[2]={Position=here+V.zAxis,Field="M",End=25,Bucket1={[2]=true}},
	}}
	local function check(enemy,velocity,enabled,farm)
		return battle.Pickup(here,enemy,velocity,zone,"mondo",drops,10,20,nil,nil,"M",enabled,farm,false,{})
	end
	assert(check(V.zero,V.zero,true,true)==spike)
	assert(check(V.zero,V.zero,false,true)==here+V.zAxis)
	assert(not check(V.new(5,0,0),V.zero,true,true))
	assert(not check(V.zero,V.new(20,0,0),true,false))
	drops.Avoid[here+V.zAxis*5]=1
	assert(not check(V.zero,V.zero,true,false))
	drops.Avoid={}
	drops.CrabCoconut[spike]={End=12}
	assert(not check(V.zero,V.zero,true,false))
	print("Impale and Mondo pickup priorities, hazards and predicted approach passed")
end

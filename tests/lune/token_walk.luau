local fs = require("@lune/fs")
local r = require("@lune/roblox")
local V = r.Vector3
local field =
	{ Token = {}, BuffToken = {}, PriorityToken = {}, PriorityTokenLoot = {}, TreatToken = {}, TokenLink = {} }
local records, tasks = {}, {}
local root = { Position = V.zero, AssemblyLinearVelocity = V.zero }
local movement = V.zero
local humanoid = { Health = 100, WalkSpeed = 24 }
function humanoid:Move(direction)
	assert(direction.Magnitude <= 1.001)
	movement = direction
	self.MoveDirection=direction
end
local state =
	{ Root = root, Humanoid = humanoid, FieldName = "Test", FieldPosition = V.zero, FieldSize = V.new(48, 0, 48) }
local now, dt = 0, 1 / 60
local step = {}
local cfg = {
	ai_enabled = true,
	ai_radius = 1.1,
	ai_brake = 70,
	ai_wait = 180,
	ai_retry = 650,
	ai_stuck = 550,
	ai_window = 120,
	ai_urgency = 3,
	ai_turn = 1,
	ai_depth = 5,
	ai_spacing = 11,
	perf_candidates = 14,
	ai_correct = true,
	ai_detour = true,
	ai_side = 5,
}
local hasZone=true
local modules = {
	["@s/features/ai/strategy"]=require("../../src/features/ai/strategy"),
	["@s/features/atlas/inside"]=require("../../src/features/atlas/inside"),
	["@s/features/ai/route"] = require("../../src/features/ai/route"),
	["@s/features/ai/session"] = require("../../src/features/ai/session"),
	["@s/features/ai/zones"] = function()
		return 0
	end,
	["@s/remotes"] = {},
	["@s/types"] = {},
	["@s/state"] = state,
	["@s/services"] = { RunService = { PreRender = step } },
	["@s/listeners/state"] = { Items = { Field = { Test = field }, TokensIdMap = records } },
	["@s/core/manager"] = {
		EnabledTasks = {},
		Add = function(name, fn)
			tasks[name] = fn
		end,
	},
	["@s/core/config"] = { State = cfg },
	["@s/tasks/farm/check_range"] = require("../../src/tasks/farm/check_range"),
	["@s/tasks/farm/avoid/32.overlap"] = function()
		return hasZone
	end,
	["@s/utils/hit"] = function(avoid, _, pos)
		return avoid[pos.X]
	end,
}
local function loadModule(path)
	local run = assert(loadstring(fs.readFile("src/" .. path .. ".luau")))
	setfenv(
		run,
		setmetatable({
			require = function(name)
				return assert(modules[name], name)
			end,
			Vector3 = V,
			workspace = { GetServerTimeNow = function() return now end },
			os = {
				clock = function()
					return now
				end,
			},
		}, { __index = getfenv() })
	)
	return run()
end
modules["@s/movement/steer"]=loadModule("movement/steer")
local walk = loadModule("movement/token_walk")
local context = {}
local function trial(mode, fps, speed, distance)
	now, dt = 0, 1 / fps
	root.Position, humanoid.WalkSpeed = V.zero, speed
	local pos = V.new(distance, 0, 0)
	local rec = { End = 10 }
	field.Token[1], records[1] = pos, rec
	context.Cancelled2 = false
	context.IgnoreFlower = false
	function step:Wait()
		now += dt
		assert(now < 2)
		if mode == "cancel" then
			context.Cancelled2 = true
		end
		if mode ~= "stuck" then
			root.Position += movement * (speed * dt)
		end
		if mode == "pickup" and (root.Position - pos).Magnitude <= 1.1 then
			rec.Collected=true
			field.Token[1], records[1] = nil, nil
		end
		return dt
	end
	local collected = walk.Collect(context, pos, field.Token, 1)
	assert(collected == (mode == "pickup") and context.IgnoreFlower == collected, mode)
	if mode ~= "pickup" then
		assert(records[1] == rec and field.Token[1] == pos)
		if mode ~= "cancel" then
			assert(not walk.Reachable(rec, 1, speed, now) and walk.Reachable(rec, 1, speed, now + 0.7))
			assert(walk.Reachable({ End = 10 }, 1, speed, now))
		end
	end
end
for _, fps in { 10, 15, 30, 60, 120 } do
	for _, speed in { 16, 40, 100 } do
		for _, distance in { 2, 4, 17 } do
			trial("pickup", fps, speed, distance)
		end
	end
end
cfg.smooth_run,cfg.turn_ms=true,150
for _,fps in {10,15,30,60,120} do
	for _,speed in {16,40,100} do
		for _,distance in {2,4,17} do
			humanoid.MoveDirection=-V.xAxis
			trial("pickup",fps,speed,distance)
		end
	end
end
cfg.smooth_run=false
print("45 smooth reversal pickups passed")
cfg.smart_recovery = true
trial("stuck", 30, 24, 8)
assert(humanoid.Jump)
assert(modules["@s/features/ai/session"].Stats.Detours == 2)
trial("unconfirmed", 30, 24, 3)
trial("cancel", 30, 24, 8)
assert(movement==V.zero)
state.FarmArea={field="Test",center=V.zero,size=V.new(20,0,8)}
trial("stuck",30,24,8)
assert(modules["@s/features/ai/session"].Stats.Detours==2)
state.FarmArea=nil
cfg.route_tween, cfg.route_tween_speed = true, 55
trial("pickup", 60, 16, 15)
assert(now > 0.8 and root.Position.X >= 13.9)
assert(not walk.Reachable({ End = now + 0.5 }, 15, 16, now))
local chosen
modules["@s/movement/token_walk"] = {
	Reachable = walk.Reachable,
	Collect = function(_, _, source, id)
		assert(source[id])
		chosen = id
	end,
}
loadModule("tasks/farm/tokens/33.token")
root.Position, humanoid.WalkSpeed, now = V.zero, 20, 0
local function spawn(id, x, deadline)
	field.Token[id], records[id] = V.new(x, 0, 0), { End = deadline or 10 }
end
local function expect(id, options)
	chosen = nil
	tasks.token(options or {})
	assert(chosen == id, `expected {id}, got {chosen}`)
end
spawn(1, -15, 0.5)
expect(nil) -- Only reachable at Tween speed, but field pickups are on foot.
spawn(1, -5)
spawn(2, 6)
spawn(3, 7)
expect(2) -- two close pickups ahead instead of an isolated pickup
expect(1, { Range = 5, Origin = V.zero })
expect(1, { Avoid = { [6] = true, [7] = true } })
spawn(2, 6, 0.1)
spawn(3, 7, 0.1)
expect(1)
spawn(1, -5, 0.1)
expect(nil)
spawn(1, -5)
spawn(2, 6, 0.65)
expect(2)
spawn(2, 6)
root.AssemblyLinearVelocity = V.new(20, 0, 0)
expect(2)
-- A pickup underfoot never confirms. Switch to a live pickup in the same pass.
root.AssemblyLinearVelocity=V.zero
spawn(1,0)
spawn(2,8)
cfg.smart_combo=false
modules["@s/movement/token_walk"].Collect=walk.Collect
function step:Wait()
	now+=dt
	assert(now<2)
	root.Position+=movement*(humanoid.WalkSpeed*dt)
	if (root.Position-field.Token[2]).Magnitude<=1.1 then
		records[2].Collected=true
		field.Token[2],records[2]=nil,nil
	end
	return dt
end
assert(tasks.token({}) and records[1] and not records[2] and root.Position.X>6)
assert(not walk.Reachable(records[1],0,20,now))
now+=1
root.Position=V.zero
function step:Wait() now+=dt return dt end
assert(not walk.Collect({},V.zero,field.Token,1))
assert(not walk.Reachable(records[1],0,20,now+0.7))
assert(walk.Reachable(records[1],0,20,now+1.4))
local waypoint
local blocked = false
modules["@s/movement"] = {
	FarmParticle = function(pos)
		waypoint = pos
		return not blocked
	end,
}
modules["@s/movement/pathfinding"] = {}
modules["@s/movement/pathfinding/mesh_cache"] = {}
state.Active=true
cfg.autofarm=true
local manager=modules["@s/core/manager"]
manager.Priorities={combo=24}
modules["@s/tasks/farm/center_walk"]=loadModule("tasks/farm/center_walk")
loadModule("tasks/farm/10.center")
loadModule("tasks/farm/avoid/35.flower")
-- Profiles saved with the previous default must also cover the entire field.
cfg.farm_center=true
local full={}
assert(tasks.center(full) and not full.Origin and not full.Range)
cfg.center_only,cfg.center_radius=true,16
for _,fps in {10,30,60} do
	for _,speed in {16,80} do
		humanoid.WalkSpeed=speed
		root.Position=V.new(22,0,-20)
		local ctx={}
		local start=now
		function step:Wait()
			now+=1/fps
			assert(now-start<8)
			root.Position+=movement*(speed/fps)
			return 1/fps
		end
		assert(tasks.center(ctx) and ctx.Range==16 and ctx.Origin==V.zero)
		assert(root.Position.Magnitude<=1.5 and movement==V.zero)
		for _=1,8 do
			assert(tasks.flower(ctx))
			assert(root.Position.Magnitude<=5.1)
		end
		spawn(1,21,now+30)
		spawn(2,7,now+10)
		local original=modules["@s/movement/token_walk"].Collect
		modules["@s/movement/token_walk"].Collect=function(_,_,_,id) chosen=id return true end
		expect(2,ctx)
		modules["@s/movement/token_walk"].Collect=original
	end
end
state.FarmArea={field="Test",center=V.new(-12,0,0),size=V.new(16,0,16)}
local custom={}
assert(tasks.center(custom) and (root.Position-custom.Origin).Magnitude<=1.5 and custom.Range<7)
state.FarmArea=nil
local cancelled={}
function step:Wait() cancelled.Cancelled=true return 0.1 end
assert(not tasks.center(cancelled) and movement==V.zero)
for _,ctx in {{Loot=true},{Avoid={}},{IgnoreField=true},{Origin=V.zero,Range=40}} do
	assert(tasks.center(ctx) and not ctx.CenterFarm)
end
cfg.center_only=false
assert(tasks.center({}))
root.Position=V.zero
print("Center return, short sweeps, radius, map selection, hazards and cancellation passed")
local visited = {}
for _ = 1, 60 do
	assert(tasks.flower({}))
	assert((waypoint - root.Position).Magnitude <= 12.01)
	assert(math.abs(waypoint.X) <= 22 and math.abs(waypoint.Z) <= 22)
	visited[tostring(waypoint)] = true
	root.Position = waypoint
end
local count = 0
for _ in visited do
	count += 1
end
assert(count == 25)
spawn(1,21,now+30)
local collector=modules["@s/movement/token_walk"].Collect
modules["@s/movement/token_walk"].Collect=function(_,_,_,id) chosen=id return true end
expect(1,full)
modules["@s/movement/token_walk"].Collect=collector
blocked = true
assert(not tasks.flower({}))
local failed = waypoint
blocked = false
assert(tasks.flower({}) and waypoint ~= failed)
assert(tasks.flower({ Origin = V.zero, Range = 16 }) and waypoint.Magnitude <= 16)
print("46 pickup simulations, retries, cancellation, target selection and field coverage passed")

hasZone,cfg.marks=false,true
for _,ai in {true,false} do
	cfg.ai_enabled=ai
	for _=1,60 do
		assert(tasks.flower({}))
		assert((waypoint-root.Position).Magnitude>2)
		root.Position=waypoint
	end
end
print("Empty field movement without reachable buff zones passed")
cfg.ai_enabled,cfg.stay_under_balloons,cfg.marks=true,true,false
local balloons={a={Body={Position=V.new(15,80,0)}}}
modules["@s/listeners/state"].Items.Balloon=balloons
local shadow=loadModule("features/ai/balloon")
modules["@s/features/ai/balloon"]=shadow
root.Position=V.zero
assert(tasks.flower({}) and (waypoint-V.new(15,0,0)).Magnitude<=8.01)
balloons.b={Body={Position=V.new(0,40,0)}}
assert(shadow({}).X==15)
table.clear(field.Token)
spawn(1,1,now+30)
spawn(2,15,now+30)
modules["@s/movement/token_walk"].Collect=function(_,_,_,id) chosen=id return true end
expect(2)
balloons.a=nil
assert(shadow({}).X==0)
assert(not shadow({Loot=true}) and not shadow({Avoid={}}))
balloons.b=nil
assert(not shadow({}) and tasks.flower({}))
print("Balloon shadow, stable selection, token filter, loot and fallback passed")
-- During the confirmation frame, start a turn only towards a valid next token.
cfg.smooth_run=true
humanoid.WalkSpeed=20
humanoid.MoveDirection=V.xAxis
root.Position=V.zero
local source={}
local function handoff(expired)
	source[41],source[42]=V.zero,V.xAxis*10
	records[41],records[42]={End=now+5},{End=now+(if expired then 0 else 5)}
	function step:Wait()
		assert((movement.Magnitude>0)==not expired)
		now+=1/60
		records[41].Collected=true
		source[41],records[41]=nil,nil
		return 1/60
	end
	assert(walk.Collect({},V.zero,source,41,{{Pos=V.zero},{Id=42,Pos=source[42],Source=source}}))
	assert((movement.Magnitude>0)==not expired)
end
handoff(false)
handoff(true)
print("Smooth pickup confirmation and expired next-token stop passed")
modules["@s/features/ai/under"]=loadModule("features/ai/under")
cfg.autofarm=true
state.Active=true
state.FarmArea=nil
cfg.center_only=false
cfg.ai_enabled=false
cfg.stay_under_balloons=true
root.Position=V.zero
local plain={}
assert(tasks.center(plain) and not plain.CenterFarm)
function step:Wait()
	root.Position+=movement*(humanoid.WalkSpeed/60)
	now+=1/60
	return 1/60
end
balloons.mine={Body={Position=V.new(17,45,0)}}
local anchored={}
assert(tasks.center(anchored) and anchored.BalloonFarm and anchored.Origin.X==17)
assert((root.Position-anchored.Origin).Magnitude<2)
for i=1,6 do
	assert(tasks.flower(anchored))
	assert((root.Position-anchored.Origin).Magnitude<=8)
end
table.clear(field.Token)
spawn(1,1,now+30)
spawn(2,17,now+30)
expect(2,anchored)
balloons.mine=nil
local again={}
assert(tasks.center(again) and not again.CenterFarm and not again.Range)
expect(1,{Origin=V.zero,Range=5})
print("Normal farming, own balloon arrival, anchored pickups and normal farming on removal passed")

-- A fresh spawn must wake the planner even within the last empty-scan window.
cfg.ai_enabled, cfg.perf_interval, cfg.stay_under_balloons = true, 250, false
table.clear(field.Token)
root.Position=V.zero
expect(nil)
spawn(77, 3, now+0.5)
expect(77)
table.clear(field.Token)
cfg.perf_interval=0

-- A token inside the outer edge of a personal shadow is still collectible.
cfg.stay_under_balloons=true
balloons.mine={Body={Position=V.new(0,40,0)}}
local edge={}
assert(tasks.center(edge))
spawn(78,9.5,now+3)
spawn(79,10.5,now+3)
expect(78,edge)
field.Token[78]=nil
expect(nil,edge)
root.Position=V.new(9.5,0,0)
assert(tasks.center({}) and root.Position.X==9.5)
balloons.mine=nil

-- Low-FPS calibration must not stop short or steer away from an unconfirmed drop.
local session=modules["@s/features/ai/session"]
cfg.smart_calibrate=true
cfg.ai_enabled=true
cfg.smooth_run=true
for _,fps in {12,20,60} do
	session.Performance.FPS=fps
	humanoid.WalkSpeed=100
	root.Position=V.zero
	humanoid.MoveDirection=V.xAxis
	local src={[81]=V.xAxis*2.2,[82]=V.xAxis*-8}
	local current={End=now+.30}
	records[81],records[82]=current,{End=now+5}
	function step:Wait()
		now+=1/fps
		root.Position+=movement*(100/fps)
		if (root.Position-src[81]).Magnitude<=1.1 and now<current.End then
			current.Collected=true
			records[81],src[81]=nil,nil
		end
		return 1/fps
	end
	assert(walk.Collect({},src[81],src,81,{{Pos=src[81]},{Id=82,Pos=src[82],Source=src}}),fps)
end
print("Immediate spawns, shadow-edge pickups and short-lived low-FPS drops passed")

-- Atlas used to erase these entries at four studs without a Collect event.
modules["@s/movement/token_walk"]=walk
cfg.ai_enabled=false
cfg.priority_tokens={}
cfg.balloons,cfg.marks=false,false
humanoid.WalkSpeed=20
local cases={token=field.Token,tokenlink=field.TokenLink,prioritytoken=field.PriorityToken}
for name,bucket in cases do
	table.clear(field.Token)
	local callback=loadModule("features/atlas/original/"..name)
	local p=V.xAxis*3.9
	local rec={End=now+5}
	root.Position=V.zero
	bucket[91],records[91]=p,rec
	local confirm=false
	function step:Wait()
		now+=1/60
		root.Position+=movement*(20/60)
		if confirm and (root.Position-p).Magnitude<0.7 then
			rec.Collected=true
			bucket[91],records[91]=nil,nil
		end
		return 1/60
	end
	assert(not callback({}) and bucket[91]==p and not rec.Collected,name)
	assert(not walk.Reachable(rec,0,20,now))
	now+=0.7
	confirm=true
	assert(callback({}) and rec.Collected and not bucket[91],name)
end
print("Atlas pickup confirmation and retry for all three token jobs passed")

-- A delayed acknowledgement should not trigger a retry before it arrives.
session.Performance.Ping, session.Performance.FPS = 0.18, 30
cfg.ping_pickup, cfg.ai_enabled = true, true
local delayed = {End=now+3}
local ack = now+0.32
local sourceDelayed = {[123]=root.Position}
records[123] = delayed
function step:Wait()
	now+=1/30
	if now>=ack then
		delayed.Collected=true
		records[123],sourceDelayed[123]=nil,nil
	end
	return 1/30
end
assert(walk.Collect({},root.Position,sourceDelayed,123))
assert(not walk.Reachable(delayed,0,20,now))
print("Delayed confirmation at simulated 180 ms ping passed")

-- A wide brake zone and a short wait used to mark a miss before contact.
cfg.ai_radius, cfg.ai_brake, cfg.ai_wait = 3, 200, 80
cfg.ai_correct, cfg.ping_pickup, cfg.smart_calibrate = false, false, false
root.Position, humanoid.WalkSpeed = V.zero, 14
local precise = {End=now+3}
local close = {[140]=V.xAxis*2.7}
records[140]=precise
local contact
function step:Wait()
	now+=1/60
	root.Position+=movement*(14/60)
	if (close[140]-root.Position).Magnitude<=0.35 then contact=contact or now end
	if contact and now-contact>=0.05 then
		precise.Collected=true
		records[140],close[140]=nil,nil
	end
	return 1/60
end
assert(walk.Collect({},close[140],close,140))
-- If an obstacle enters the last stride, do not move into it.
root.Position=V.zero
local near={[141]=V.xAxis}
records[141]={End=now+3}
function step:Wait() error("should not advance into a blocked target") end
assert(not walk.Collect({Avoid={[1]=true}},near[141],near,141) and movement==V.zero)
-- A range change during a pickup cancels it without penalizing that cell.
local bounded={[142]=V.xAxis*13}
local record={End=now+3}
records[142]=record
function step:Wait()
	now+=1/30
	state.FarmArea={field="Test",center=V.zero,size=V.new(10,0,10)}
	return 1/30
end
assert(not walk.Collect({},bounded[142],bounded,142) and movement==V.zero)
assert(walk.Reachable(record,13,14,now))
state.FarmArea=nil
-- A reused server ID cannot send us to the previous position.
records[142]={End=now+3}
assert(not walk.Collect({},bounded[142],bounded,142,{{Record=record}}))
-- Reduce the handoff stride if the next pickup is close and FPS is low.
session.Performance.FPS=10
humanoid.WalkSpeed=100
humanoid.MoveDirection=V.zero
local pair={[150]=V.zero,[151]=V.xAxis*2}
records[150],records[151]={End=now+3},{End=now+3}
function step:Wait()
	now+=.1
	records[150].Collected=true
	records[150],pair[150]=nil,nil
	return .1
end
assert(walk.Collect({},pair[150],pair,150,{{Record=records[150]},{Id=151,Pos=pair[151],Source=pair}}))
assert(movement.X>0 and movement.Magnitude*10<=2)
print("Actual contact, late hazard, bounds change, ID replacement and short handoff passed")

-- Exercise high-speed turns with variable frame durations and a small pickup radius.
local runs = 0
local failures = 0
cfg.ai_correct, cfg.smart_calibrate, cfg.smooth_run=true,true,true
cfg.ai_brake, cfg.ai_radius, cfg.ai_wait=70,1.1,180
for _,fps in {8,12,20,30,60,120} do
	for _,speed in {16,50,100} do
		for _,turn in {30,150,250} do
			for i=1,16 do
				local dist=1+i*1.5
				local target=V.xAxis*dist
				local angle=math.pi*i/8
				humanoid.MoveDirection=V.new(math.cos(angle),0,math.sin(angle))
				root.Position, humanoid.WalkSpeed=V.zero,speed
				cfg.turn_ms,session.Performance.FPS=turn,fps
				local started=now
				local rec={End=now+3.5}
				records[190]=rec
				local src={[190]=target}
				local frames=0
				function step:Wait()
					frames+=1
					local frame=(if frames%3==0 then 1.35 elseif frames%3==1 then .75 else .9)/fps
					now+=frame
					assert(now-started<4)
					root.Position+=movement*(speed*frame)
					if (root.Position-target).Magnitude<=0.8 and now<rec.End then
						rec.Collected=true
						src[190], records[190]=nil,nil
					end
					return frame
				end
				runs+=1
				if not walk.Collect({},target,src,190) then
					failures+=1
					if failures<6 then print("miss",fps,speed,turn,i,root.Position,now-started) end
				end
			end
		end
	end
end
print(runs,"variable-frame pickup runs", failures,"misses")
assert(failures==0)

-- A full candidate pool cannot hide rare loot behind ordinary nearby drops.
table.clear(field.Token)
table.clear(records)
root.Position=V.zero
humanoid.WalkSpeed=20
cfg.stay_under_balloons=false
cfg.ai_enabled=true
for i=1,25 do spawn(i,i*.25,now+4) end
field.PriorityTokenLoot[45]=V.xAxis*15
field.PriorityToken[45]=field.PriorityTokenLoot[45]
records[45]={End=now+5,Rare=true,PriorityName="Mythic Egg"}
modules["@s/movement/token_walk"].Collect=function(_,_,_,id) chosen=id return true end
expect(45,{Loot=true,IgnorePrio=true})
records[45].End=now+.2
expect(1,{Loot=true,IgnorePrio=true})
print("Reachable rare loot wins in a saturated candidate pool")

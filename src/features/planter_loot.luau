local State=require("@s/state")
local cfg=require("@s/core/config").State
local Field=require("@s/movement/field")
local Movement=require("@s/movement")
local Walk=require("@s/movement/token_walk")
local Records=require("@s/listeners/state").Items.TokensIdMap
local Remotes=require("@s/remotes")
local pending

-- Snapshot the harvest time, not the time when the pot finally disappears.
local function candidate(job,id,t,now)
	if not t.Bucket1[id] or t.End<=now or t.Born and (t.Born<job.sent-0.5 or t.Born>job.started+9) then return false end
	local delta=t.Position-job.pos
	if math.abs(delta.Y)>10 then return false end
	local radius=if job.kind then 44 elseif t.Field==job.field or t.Field=="None" then 38 else 18
	return delta.X^2+delta.Z^2<=radius^2
end

local function sweep(ctx,job)
	local root,hum=State.Root,State.Humanoid
	local function enabled()
		if job.kind=="wreath" then return cfg.honey_wreath and cfg.toys_enabled end
		if job.kind=="puff" then return cfg.puffs_enabled or cfg.quest_enabled and cfg.quest_puffs end
		return cfg.planters_enabled or cfg.quest_enabled and cfg.quest_planters
	end
	local function stopped()
		return ctx.Cancelled or ctx.Cancelled2 or not cfg.autofarm or State.Root~=root or State.Humanoid~=hum
			or hum.Health<=0 or not enabled()
			or Remotes.InRoboRound and Remotes.InRoboRound()
	end
	local start=os.clock()
	local deadline=math.min(job.sent+45,job.started+22)
	if start>=deadline then return true end
	if stopped() then return false end
	if not job.kind and (root.Position-job.pos).Magnitude>42 then
		local fresh=false
		for id,t in Records do
			if candidate(job,id,t,start) then fresh=true break end
		end
		if not fresh then return true end
		if not Movement.Move(job.pos,job.field) then return not stopped() end
		if stopped() then return false end
	end
	if not job.kind then Field.Set(job.field) end
	local last=start
	while not stopped() and os.clock()<deadline do
		local now=os.clock()
		local best,score=nil,math.huge
		local waiting=false
		for id,t in Records do
			if not candidate(job,id,t,now) then continue end
			local diff=t.Position-root.Position
			if math.abs(diff.Y)>6 then continue end
			local d=math.sqrt(diff.X^2+diff.Z^2)
			local misses=job.attempts[t] or 0
			if misses>=3 then continue end
			if (job.retry[t] or 0)>now or not Walk.Reachable(t,d,hum.WalkSpeed,now) then
				if misses>0 or job.kind and t.End-now>d/math.max(1,hum.WalkSpeed)+0.12 then waiting=true end
				continue
			end
			local slack=t.End-now-d/math.max(1,hum.WalkSpeed)
			local cost=d+math.min(4,slack)*3+misses*6
			if t.PriorityName=="Token Link" then cost-=28
			elseif t.Rare or t.Bucket2 then cost-=18 end
			if cost<score then best,score=id,cost end
		end
		if best then
			local t=Records[best]
			local ok=Walk.Collect(ctx,t.Position,t.Bucket1,best)
			if stopped() then return false end
			last=os.clock()
			if ok then job.attempts[t]=3
			else
				job.attempts[t]=(job.attempts[t] or 0)+1
				job.retry[t]=last+0.45*job.attempts[t]
			end
		elseif not waiting and now-start>=6
			and now-last>=(if job.kind=="puff" then 1.8 else 3) then break end
		task.wait(if best then 0.03 else 0.1)
	end
	return not stopped()
end

local function resume(ctx)
	if not pending then return true end
	local previous,flower=ctx.Loot,ctx.IgnoreFlower
	ctx.Loot=true
	local ok,done=pcall(sweep,ctx,pending)
	ctx.Loot,ctx.IgnoreFlower=previous,flower
	if not ok then pending=nil error(done) end
	if done then pending=nil end
	return done
end
local function start(ctx,pos,field,sent)
	pending={pos=pos,field=field,sent=sent,started=os.clock(),attempts={},retry={}}
	return resume(ctx)
end
-- Keep short-lived reward sweeps separate from a pending planter harvest.
local function drops(ctx,kind,pos,sent)
	local oldLoot,oldFlower,oldField=ctx.Loot,ctx.IgnoreFlower,ctx.IgnoreField
	ctx.Loot,ctx.IgnoreFlower,ctx.IgnoreField=true,true,true
	local ok,done=pcall(sweep,ctx,{kind=kind,pos=pos,sent=sent,started=os.clock(),attempts={},retry={}})
	ctx.Loot,ctx.IgnoreFlower,ctx.IgnoreField=oldLoot,oldFlower,oldField
	if not ok then error(done) end
	return done
end
return {Drops=drops,Start=start,Resume=resume,Pending=function() return pending~=nil end}

local State=require("@s/state")
local cfg=require("@s/core/config").State
local Field=require("@s/movement/field")
local Movement=require("@s/movement")
local Walk=require("@s/movement/token_walk")
local Records=require("@s/listeners/state").Items.TokensIdMap
local Remotes=require("@s/remotes")
local pending

-- Only accept live drops close to this interaction. A planter at the
-- field edge can scatter rewards into a neighboring field or unzoned ground.
local function bucket(t,id)
	if t.Bucket1 and t.Bucket1[id] then return t.Bucket1 end
	if t.Bucket2 and t.Bucket2[id] then return t.Bucket2 end
end

local function candidate(job,id,t,now)
	if t.Collected or t.End<=now or not bucket(t,id) then return false end
	if t.Born and (t.Born<job.sent-0.5 or t.Born>job.started+job.wave) then return false end
	local delta=t.Position-job.pos
	if math.abs(delta.Y)>10 then return false end
	local radius=if job.kind=="stockings" then 46 elseif job.kind then 44
		elseif t.Field==job.field or t.Field=="None" or not t.Field then 44 else 32
	return delta.X^2+delta.Z^2<=radius^2
end

local function sweep(ctx,job)
	local root,hum=State.Root,State.Humanoid
	local extended=not job.kind or job.kind=="stockings"
	job.wave=if extended then 12 else 9
	local function enabled()
		if job.kind=="stockings" then return cfg.stockings and cfg.toys_enabled end
		if job.kind=="wreath" then return cfg.honey_wreath and cfg.toys_enabled end
		if job.kind=="puff" then return cfg.puffs_enabled or cfg.quest_enabled and cfg.quest_puffs end
		return cfg.planters_enabled or cfg.quest_enabled and cfg.quest_planters
	end
	local function stopped()
		return State.Active==false or not root or not hum or ctx.Cancelled or ctx.Cancelled2 or not cfg.autofarm or State.Root~=root or State.Humanoid~=hum
			or hum.Health<=0 or not enabled()
			or Remotes.InRoboRound and Remotes.InRoboRound()
	end
	local start=os.clock()
	local deadline=math.min(job.sent+45,job.started+(if extended then 28 else 22))
	if start>=deadline then return true end
	if stopped() then return false end
	if extended and (root.Position-job.pos).Magnitude>(if job.kind then 50 else 42) then
		local fresh=false
		for id,t in Records do
			if candidate(job,id,t,start) then fresh=true break end
		end
		if not fresh then return true end
		if not Movement.Move(job.pos,job.field or "Stockings") then return not stopped() end
		if stopped() then return false end
	end
	if not job.kind then Field.Set(job.field) end
	local last=start
	local minimum=if extended then 12 else 6
	while not stopped() and os.clock()<deadline do
		local now=os.clock()
		-- Do not burn attempts while the reward cutscene still holds the player.
		if extended and (root.Anchored or hum.WalkSpeed<=0 or Remotes.IsPlayerFrozen and Remotes.IsPlayerFrozen()) then
			last=now
			task.wait(0.1)
			continue
		end
		local best,score=nil,math.huge
		local waiting=false
		for id,t in Records do
			if not candidate(job,id,t,now) then continue end
			local diff=t.Position-root.Position
			if math.abs(diff.Y)>(if job.kind=="stockings" then 10 else 6) then continue end
			local d=math.sqrt(diff.X^2+diff.Z^2)
			local misses=job.attempts[t] or 0
			if misses>=3 then continue end
			if (job.retry[t] or 0)>now or not Walk.Reachable(t,d,hum.WalkSpeed,now) then
				if t.End-now>d/math.max(1,hum.WalkSpeed)+0.12 then waiting=true end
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
			local ok=Walk.Collect(ctx,t.Position,bucket(t,best),best)
			if stopped() then return false end
			last=os.clock()
			if ok then job.attempts[t]=3
			else
				job.attempts[t]=(job.attempts[t] or 0)+1
				job.retry[t]=last+0.45*job.attempts[t]
			end
		elseif not waiting and now-job.started>=minimum
			and now-last>=(if job.kind=="puff" then 1.8 elseif extended then 3.5 else 3) then break end
		task.wait(if best then 0.03 else 0.1)
	end
	return not stopped()
end

local function resume(ctx)
	if not pending then return true end
	local previous,flower,origin=ctx.Loot,ctx.IgnoreFlower,ctx.DropOrigin
	ctx.Loot,ctx.DropOrigin=true,pending.pos
	local ok,done=pcall(sweep,ctx,pending)
	ctx.Loot,ctx.IgnoreFlower,ctx.DropOrigin=previous,flower,origin
	if not ok then pending=nil error(done) end
	if done then pending=nil end
	return done
end
local function start(ctx,pos,field,sent)
	pending={pos=pos,field=field,sent=sent,started=os.clock(),attempts={},retry={}}
	return resume(ctx)
end
-- Keep short-lived reward sweeps separate from a pending planter harvest.
local function drops(ctx,kind,pos,sent,existing)
	local oldLoot,oldFlower,oldField,oldHeight=ctx.Loot,ctx.IgnoreFlower,ctx.IgnoreField,ctx.IgnoreHeight
	ctx.Loot,ctx.IgnoreFlower,ctx.IgnoreField=true,true,true
	local origin=ctx.DropOrigin
	if kind=="stockings" then ctx.IgnoreHeight,ctx.DropOrigin=true,pos end
	local job=existing or {kind=kind,pos=pos,sent=sent,started=os.clock(),attempts={},retry={}}
	local ok,done=pcall(sweep,ctx,job)
	ctx.IgnoreHeight,ctx.DropOrigin=oldHeight,origin
	ctx.Loot,ctx.IgnoreFlower,ctx.IgnoreField=oldLoot,oldFlower,oldField
	if not ok then error(done) end
	return done
end
return {Drops=drops,Start=start,Resume=resume,Pending=function() return pending~=nil end}

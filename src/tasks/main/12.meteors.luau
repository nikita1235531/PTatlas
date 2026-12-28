local Manager=require("@s/core/manager")
local cfg=require("@s/core/config").State
local State=require("@s/state")
local Items=require("@s/listeners/state").Items
local Field=require("@s/movement/field")
local Movement=require("@s/movement")
local Remotes=require("@s/remotes")
local collect=require("@s/features/rewards")
Manager.Add("meteors",function(ctx)
	local queue=Items.Meteors
	if not queue or #queue==0 or not cfg.meteor_collect or Remotes.InRoboRound() then return true end
	local now=os.clock()
	local best,cost
	for i=#queue,1,-1 do
		local event=queue[i]
		if now>event.at+7 then table.remove(queue,i) continue end
		local gap=(event.pos-State.Root.Position).Magnitude
		local eta=gap/math.max(1,if cfg.route_tween then cfg.route_tween_speed else State.Humanoid.WalkSpeed)
		local score=eta+math.max(0,event.at-now)
		if eta<=event.at+6-now and (not best or score<cost) then best,cost=event,score end
	end
	if not best then return true end
	table.remove(queue,table.find(queue,best))
	local root=State.Root
	if Field.Find(root.Position)~=best.field and not Movement.Move(best.pos,best.field) then return false end
	while os.clock()<best.at and cfg.autofarm and cfg.meteor_collect and State.Root==root and not ctx.Cancelled do
		task.wait(0.1)
	end
	if cfg.meteor_collect and cfg.autofarm and not ctx.Cancelled and State.Root==root and Field.Find(root.Position)==best.field then
		Field.Set(best.field)
		collect(ctx,best.pos,best.field,false,best.at,5)
	end
	return false
end)
Manager.EnabledTasks.meteors=true
return true

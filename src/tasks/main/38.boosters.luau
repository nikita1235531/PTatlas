local Manager=require("@s/core/manager")
local Config=require("@s/core/config")
local cfg=Config.State
local State=require("@s/state")
local Field=require("@s/movement/field")
local Remotes=require("@s/remotes")
local Policy=require("@s/features/opportunities")
local Toys=require("@s/features/toys")
local nextCheck,used,chosen=0,0,nil
local retry={}
Manager.Add("boosters",function(ctx)
	if not cfg.boosters_enabled or Remotes.InRoboRound() then return true end
	local now=os.clock()
	if now>=nextCheck then
		nextCheck=now+1
		local server=workspace:GetServerTimeNow()
		local field,level,left=Policy.Boost(cfg,Field.FieldNames,Remotes.GetBuffTile,server)
		chosen=if level>=cfg.boosters_min then field else nil
		local data=Remotes.Cache()
		if not field then
			for _,name in {"Field Booster","Blue Field Booster","Red Field Booster"} do
				if not cfg.boosters_allowed[name] or now<(retry[name] or 0) then continue end
				local toy=workspace.Toys:FindFirstChild(name)
				local platform=toy and toy:FindFirstChild("Platform")
				if platform and Toys.GetCooldown(name,toy,data)<=0 then
					retry[name]=now+60
					Toys.DoToy(name,{Instance=toy,Position=platform.Position})
					nextCheck=os.clock()+3
					return false
				end
			end
		end
		local item=Policy.Item(cfg,data,used,field,level,left,Field.Find(State.Root.Position),server)
		if item and not ctx.Cancelled and cfg.autofarm and cfg.boosters_enabled then
			used+=1
			nextCheck=now+8
			local update=Config.GetUpdateEvent("boost_spent")
			if update then update(item.." · "..used.." / "..cfg.boost_limit) end
			Remotes.Event.PlayerActivesCommand({Name=item})
		end
	end
	if not chosen or cfg.boosters_fields_bl[chosen] then return true end
	if State.FieldName~=chosen then Field.Set(chosen,true,true) end
	return "farm"
end)
Manager.EnabledTasks.boosters=true
return true

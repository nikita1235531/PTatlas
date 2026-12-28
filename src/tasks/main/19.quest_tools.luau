local Manager=require("@s/core/manager")
local cfg=require("@s/core/config").State
local Remotes=require("@s/remotes")
local Quests=require("@s/features/quests")
local Toys=require("@s/features/toys")
local retry={}
local scan=0
local lastTool
-- Only activations with no item selection or purchase dialog.
local free={
	["Wealth Clock"]=true,["Blueberry Dispenser"]=true,["Strawberry Dispenser"]=true,
	["Treat Dispenser"]=true,["Coconut Dispenser"]=true,["Honey Dispenser"]=true,
	["Free Ant Pass Dispenser"]=true,["Free Royal Jelly Dispenser"]=true,["Free Robo Pass Dispenser"]=true,
	["Field Booster"]=true,["Red Field Booster"]=true,["Blue Field Booster"]=true,
	["Honeystorm"]=true,["Sprout Summoner"]=true,["Mythic Meteor Shower"]=true,
}
Manager.Add("quest_tools",function()
	local now=os.clock()
	if not cfg.quest_enabled or now<scan or not (cfg.quest_tools or cfg.quest_toys) then return true end
	scan=now+5
	if Remotes.InRoboRound() then return true end
	Quests.Refresh()
	local tool
	for _,q in Quests.State.Priority do
		if q.Type=="Tool" then tool=q.Tool break end
	end
	if not tool then lastTool=nil end
	for _,q in Quests.State.Priority do
		local name=q.Tool or q.Toy
		if not name or now<(retry[name] or 0) then continue end
		retry[name]=now+60
		if q.Type=="Tool" and cfg.quest_tools and name==tool and lastTool~=name then
			local data=Remotes.Cache()
			if table.find(data.Collectors,name) and not require("@s/state").Character:FindFirstChild(name) then
				if require("@s/features/equipment").Equip(name,true) then lastTool=name end
				return false
			end
		elseif q.Type=="Toy" and cfg.quest_toys and free[name] then
			local toy=workspace.Toys:FindFirstChild(name)
			local platform=toy and toy:FindFirstChild("Platform")
			if platform and Toys.GetCooldown(name,toy,Remotes.Cache())<=0 then
				Toys.DoToy(name,{Instance=toy,Position=platform.Position})
				return false
			end
		end
	end
	return true
end)
Manager.EnabledTasks.quest_tools=true
return true

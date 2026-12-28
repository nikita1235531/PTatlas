local Config=require("@s/core/config")
local cfg=Config.State
local Manager=require("@s/core/manager")
local State=require("@s/state")
local Remotes=require("@s/remotes")
local Player=require("@s/services").LocalPlayer
local Move=require("@s/movement").Move
local Offer=require("@s/features/offering")
local Gui=require("@s/features/game_panel")
local Text=require("@s/library/preferences").Text
local nextCheck,spent,condensed=0,0,0
local cooldown={}
local function show(id,message)
	local out=Config.GetUpdateEvent(id)
	if out then out(Text(message)) end
end
local function open(ctx,name,panels,enabled)
	local toy=workspace.Toys:FindFirstChild(name)
	local platform=toy and toy:FindFirstChild("Platform")
	if not platform or os.clock()<(cooldown[name] or 0) then return end
	cooldown[name]=os.clock()+120
	if not Move(platform.Position,name) or ctx.Cancelled or not enabled() or not cfg.autofarm then return end
	if (State.Root.Position-platform.Position).Magnitude>12 then return end
	Remotes.Button("Toys",false,Player,toy)
	local deadline=os.clock()+4
	repeat
		task.wait(0.25)
		if ctx.Cancelled or not cfg.autofarm or not enabled() then return end
		local panel=Gui.Find(panels)
		if panel then return panel end
	until os.clock()>deadline
end
local function readNectar()
	return Offer.Nectar(cfg,Remotes.GetBuffTile,workspace:GetServerTimeNow())
end
Manager.Add("offerings",function(ctx)
	local now=os.clock()
	if not (cfg.windshrine or cfg.condenser) or now<nextCheck or Remotes.InRoboRound() then return true end
	nextCheck=now+10
	if cfg.condenser and condensed<cfg.condense_cap and now>=(cooldown["Nectar Condenser"] or 0) then
		local name=readNectar()
		if name then
			local panel=open(ctx,"Nectar Condenser",{"NectarCondenser","NectarCondenserFrame"},function() return cfg.condenser end)
			if not panel then show("condense_status","Condenser unavailable") return false end
			local selected,before=readNectar()
			if selected~=name or condensed>=cfg.condense_cap then return false end
			local label=name:lower()
			if Gui.Exact(panel,{"condense "..label.." nectar","condense "..label}) then
				condensed+=1
				task.wait(2)
				local tile=Remotes.GetBuffTile(name.." Nectar")
				local left=tile and tile.TimerStart+tile.TimerDur-workspace:GetServerTimeNow() or 0
				show("condense_status",if tile and left<before-60 then "Nectar reduced" else "Check condenser")
			else show("condense_status","Check condenser") end
			return false
		end
	end
	if cfg.windshrine and now>=(cooldown["Wind Shrine"] or 0) then
		local name,n,id=Offer.Donation(cfg,Remotes.Cache().Eggs,spent)
		if not name then return true end
		local panel=open(ctx,"Wind Shrine",{"WindShrine","WindShrineFrame"},function() return cfg.windshrine end)
		if not panel then show("shrine_status","Shrine unavailable") return false end
		local eggs=Remotes.Cache().Eggs
		local current,amount=Offer.Donation(cfg,eggs,spent)
		if current~=name or amount~=n then return false end
		local before=eggs[id]
		-- Never press a generic Donate/Confirm button with an unknown selection.
		local label=name:lower()
		if Gui.Exact(panel,{"donate "..n.." "..label,"donate "..label.." x"..n}) then
			spent+=n
			cooldown["Wind Shrine"]=os.clock()+3600
			task.wait(2)
			local after=Remotes.Cache().Eggs[id]
			show("shrine_status",if after and before-after==n then "Donation confirmed" else "Check donation")
		else show("shrine_status","Check donation") end
		return false
	end
	return true
end)
Manager.EnabledTasks.offerings=true
return true

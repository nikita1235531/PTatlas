local Manager=require("@s/core/manager")
local Config=require("@s/core/config")
local cfg=Config.State
local State=require("@s/state")
local Field=require("@s/movement/field")
local Remotes=require("@s/remotes")
local Movement=require("@s/movement")
local Player=require("@s/services").LocalPlayer
local Items=require("@s/listeners/state").Items
local P=require("@s/features/challenge_policy")
local Gui=require("@s/features/game_panel")
local status=require("@s/library/preferences").Text
local nextRead,nextStart,antAttempts,antUntil=0,0,0,0
local function show(id,msg)
	local send=Config.GetUpdateEvent(id)
	if send then send(status(msg)) end
end
local function amulet()
	local panel=Gui.Find({"AmuletPrompt","AmuletGui","AmuletFrame"})
	if not panel then return false end
	local labels=table.concat(Gui.Labels(panel)," ")
	local key
	for name,id in {["moon amulet"]="moon",["star amulet"]="star",["king beetle amulet"]="kb",["shell amulet"]="snail",["ant amulet"]="ant",["cog amulet"]="cog"} do
		if labels:find(name,1,true) then key=id break end
	end
	if not key or not cfg["amulet_"..key] then return false end
	local old=panel:FindFirstChild("OldStats",true)
	local new=panel:FindFirstChild("NewStats",true)
	local verdict=if cfg["amulet_"..key.."_old"] then "keep" elseif old and new then P.Compare(Gui.Labels(old),Gui.Labels(new)) else nil
	show("amulet_result",if verdict=="replace" then "Upgrade" elseif verdict=="keep" then "Keep current" else "Review amulet")
	if verdict=="keep" then Gui.Exact(panel,{"keep old","keep old amulet"}) end
	if verdict=="replace" and cfg.amulet_replace then Gui.Exact(panel,{"replace","replace amulet"}) end
	return true
end
local roboTries,nextRobo=0,0
local function startRobo(ctx,now)
	if now<nextRobo or roboTries>=cfg.robo_limit or (Remotes.Cache().Eggs.RoboPass or 0)<1 then return true end
	nextRobo=now+120
	local npc=Remotes.NPCData["Robo Bear"]
	local model=npc and npc.Model
	local platform=model and model:FindFirstChild("Platform")
	if not platform or not Movement.Move(platform.Position,"Robo Bear") then return true end
	if ctx.Cancelled or ctx.Cancelled2 or not cfg.autofarm or not cfg.rbc_enabled or Remotes.InRoboRound()
        or roboTries>=cfg.robo_limit or (Remotes.Cache().Eggs.RoboPass or 0)<1 or State.Humanoid.Health<=0 then return false end
	roboTries+=1
	State.RoboDialogUntil=os.clock()+12
	Remotes.Button("NPCs",nil,Player,model)
	task.wait(0.5)
	return false
end
local function robo()
	local panel=Gui.Find({"RoboBearChallenge","RoboBearChallengeFrame","RoboBearGui"})
	if not panel then return false end
	local best,score
	for button,label in Gui.Buttons(panel) do
		local candidate
		if label=="claim reward" or label=="collect rewards" then candidate=200
		elseif label=="select" or label=="choose" then
			for _,text in Gui.Labels(button.Parent) do
				local n=P.Rank(text,cfg.rbc_preset,if cfg.rbc_upgrades then cfg.rbc_choices else "",cfg.robo_bees)
				if n and (not candidate or n>candidate) then candidate=n end
			end
		else candidate=P.Rank(label,cfg.rbc_preset,if cfg.rbc_upgrades then cfg.rbc_choices else "",cfg.robo_bees) end
		if candidate and (not best or candidate>score) then best,score=button,candidate end
	end
	if best then
		show("robo_action",best.Text)
		return Gui.Click(best)
	end
	return false
end
local function antEnabled()
	if cfg.ant then return true end
	if cfg.quest_enabled and cfg.quest_ants then
		local q=require("@s/features/quests")
		q.Refresh()
		for _,goal in q.State.Priority do if goal.Type=="Ant" then return true end end
	end
	return false
end
local function ant(ctx,now)
	local zone=workspace.FlowerZones:FindFirstChild("Ant Field")
	if not zone then return true end
	local root=State.Root
	local d=root.Position-zone.Position
	if math.abs(d.X)<zone.Size.X/2 and math.abs(d.Z)<zone.Size.Z/2 and math.abs(d.Y)<20 then
		local hazards={}
		for fire in Items.AntFire do
			if fire.Parent and fire:IsA("BasePart") then table.insert(hazards,fire.Position) end
		end
		for mob in Items.Mob do
			if mob.Parent and mob.Name:find("Ant") then table.insert(hazards,mob:GetPivot().Position) end
		end
		local pos=P.SafeSpot(zone.Position,zone.Size,root.Position,hazards)
		local dir=pos-root.Position
		State.Humanoid:Move(if dir.Magnitude>2 then dir.Unit else Vector3.zero,false)
		task.wait(0.1)
		return false
	end
	if now<antUntil then return false end
	if antAttempts>=cfg.ant_session_limit or now<nextStart then return true end
	nextStart=now+60
	if (Remotes.Cache().Eggs.AntPass or 0)<1 then return true end
	local toy=workspace.Toys:FindFirstChild("Ant Challenge")
	local platform=toy and toy:FindFirstChild("Platform")
	local busy=toy and toy:FindFirstChild("Busy")
	if not platform or busy and busy.Value then return true end
	if Movement.Move(platform.Position,"Ant Challenge") and not ctx.Cancelled and not ctx.Cancelled2
        and cfg.autofarm and antEnabled() and (not busy or not busy.Value) and State.Humanoid.Health>0
        and antAttempts<cfg.ant_session_limit and (Remotes.Cache().Eggs.AntPass or 0)>0 and not Remotes.InRoboRound() then
		antAttempts+=1
		antUntil=os.clock()+5
		Remotes.Button("Toys",false,Player,toy)
	end
	return false
end
Manager.Add("challenges",function(ctx)
	local now=os.clock()
	if now>=nextRead then
		nextRead=now+1.5
		if (cfg.amulet_kb or cfg.amulet_ant or cfg.amulet_snail or cfg.amulet_cog or cfg.amulet_moon or cfg.amulet_star) and amulet() then return false end
		if cfg.rbc_enabled and robo() then return false end
	end
	if cfg.rbc_enabled and Remotes.InRoboRound() then
		local field=cfg["rbc_best_"..cfg.rbc_preset:lower().."_field"]
		if not Field.FieldNames[field] then field=cfg.field end
		if field~=State.FieldName then Field.Set(field,true,true) end
		return "farm"
	end
	if cfg.rbc_enabled and cfg.robo_limit>roboTries and now>=nextRobo and not Gui.Find({"RoboBearChallenge","RoboBearChallengeFrame","RoboBearGui"}) then
		if not startRobo(ctx,now) then return false end
	end
	if antEnabled() and not Remotes.InRoboRound() then return ant(ctx,now) end
	return true
end)
Config.OnChange("ant",require("@s/listeners/events/flowers"))
Manager.EnabledTasks.challenges=true
return true

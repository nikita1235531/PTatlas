local Manager=require("@s/core/manager")
local Config=require("@s/core/config")
local cfg=Config.State
local State=require("@s/state")
local Field=require("@s/movement/field")
local Items=require("@s/listeners/state").Items
local Remotes=require("@s/remotes")
local Policy=require("@s/features/opportunities")
local nextScan,choice,source=0,nil,nil
local selectedPuff,capped=false,false
local stemPos,collecting,disappeared=nil,false,nil
local function nearby(pos,radius)
	local root=State.Root
	if not root or not pos then return false end
	local d=root.Position-pos
	return math.abs(d.Y)<24 and d.X*d.X+d.Z*d.Z<=radius*radius
end
local function full()
	local buff=Remotes.GetBuffTile("Puffshroom Blessing")
	return buff~=nil and (tonumber(buff.Combo) or 0)>=100
end
local function position(obj)
	if obj:IsA("BasePart") or obj:IsA("Model") then return obj:GetPivot().Position end
	if obj:IsA("Attachment") then return obj.WorldPosition end
end
local function scan()
	local best,bestDistance=-1,math.huge
	local current=selectedPuff and source
	stemPos,disappeared=nil,nil
	choice,source,selectedPuff=nil,nil,false
	local objectives={}
	if not capped and cfg.quest_enabled and cfg.quest_puffs then
		local q=require("@s/features/quests")
		q.Refresh()
		objectives=q.State.Puffshrooms
	end
	if not capped and (cfg.puffs_enabled or #objectives>0) then
		local happenings=workspace:FindFirstChild("Happenings")
		local folder=(happenings and happenings:FindFirstChild("Puffshrooms")) or workspace:FindFirstChild("Puffshrooms")
		for _,obj in if folder then folder:GetChildren() else {} do
			local stem=obj:FindFirstChild("Puffball Stem",true)
			local pos=position(stem or obj)
			local field=pos and Field.Find(pos)
			if not field or not Field.FieldNames[field] then continue end
			local labels={obj.Name}
			for _,child in obj:GetDescendants() do
				if child:IsA("TextLabel") then table.insert(labels,child.Text) end
			end
			local description=table.concat(labels," ")
			local engaged=obj==current and nearby(pos,16)
			local score=Policy.Score(cfg,field,description,engaged)
			if score and #objectives>0 then
				local match=false
				for _,goal in objectives do if not goal.Field or goal.Field==field then match=true break end end
				if match then score+=20000 elseif not cfg.puffs_enabled then score=nil end
			end
			if score and cfg.puffs_maintain and State.FieldName==field then score+=500 end
			if score then
				-- Keep working on a nearby target, but respect quest and field priorities.
				if engaged then score+=1000 end
				local distance=if State.Root then (State.Root.Position-pos).Magnitude else 0
				if score>best or score==best and distance<bestDistance then
					best,bestDistance,choice,source,stemPos=score,distance,field,obj,pos
				end
			end
		end
		selectedPuff=choice~=nil
	end
	if not choice and (cfg.gummy_beacon or cfg.winds_farm) then
		local now=workspace:GetServerTimeNow()
		for field in Field.FieldNames do
			local wind=cfg.winds_farm and not cfg.winds_fields_bl[field] and Remotes.GetBuffTile(field.." Winds")
			local gummy=cfg.gummy_beacon and not cfg.gummy_beacon_fields_bl[field] and Remotes.GetBuffTile(field.." Gummy Beacon")
			local tile=gummy or wind
			if tile and tile.TimerStart+tile.TimerDur>now then
				choice,source=field,workspace.FlowerZones:FindFirstChild(field)
				break
			end
		end
	end
	if not choice and cfg.guiding then
		for obj,data in Items.Guiding do
			if not obj.Parent then continue end
			local pos=position(obj)
			local field=data.Field or pos and Field.Find(pos)
			if field and Field.FieldNames[field] and not cfg.guidingfieldsbl[field] then
				choice,source=field,obj
				break
			end
		end
	end
end
-- Stop even if a walk or flight to a mushroom is still in progress.
require("@s/core/listeners").Add("puffCap",require("@s/services").RunService.Heartbeat:Connect(function()
	if selectedPuff and State.Task1 and State.Task1.Name=="guiding" then
		-- Finish the last mushroom's drops even if it awarded stack 100.
		if collecting then return end
		if not source.Parent then
			if not disappeared then
				disappeared=os.clock()
				State.Context.Cancelled,State.Context.Cancelled2=true,true
			end
			return
		end
		if not full() then return end
		collecting=false
		choice,source,selectedPuff,nextScan=nil,nil,false,0
		State.Context.Cancelled,State.Context.Cancelled2=true,true
	end
end))
Manager.Add("guiding",function(context)
	context=context or State.Context
	if not (cfg.guiding or cfg.puffs_enabled or cfg.quest_enabled and cfg.quest_puffs or cfg.winds_farm or cfg.gummy_beacon) or Remotes.InRoboRound() then return true end
	local now=os.clock()
	local limit=full()
	if limit~=capped then capped,nextScan=limit,0 end
	if selectedPuff and not source.Parent then
		-- Drops arrive after the model disappears. Never travel back for remote kills.
		if nearby(stemPos,32) and (cfg.puffs_enabled or cfg.quest_enabled and cfg.quest_puffs) then
			disappeared=disappeared or now
			collecting=true
			local done=require("@s/features/planter_loot").Drops(context,"puff",stemPos,disappeared-1)
			collecting=false
			if not done then return false end
			now=os.clock()
		end
		nextScan=0
	end
	if now>=nextScan or source and not source.Parent then
		nextScan=now+(if cfg.perf_slow then 2 else 0.75)
		scan()
	end
	if not choice or not source or not source.Parent then return true end
	if choice~=State.FieldName then Field.Set(choice,true,true) end
	if selectedPuff then
		context.Puff,context.CenterFarm,context.OneSprinkler=true,true,true
		context.Origin,context.Range=stemPos,12
	end
	return "farm"
end)
Manager.EnabledTasks.guiding=true
Config.Subscribe("guiding",function() Manager.EnabledTasks.guiding=true nextScan=0 end)
Config.Subscribe("puffs_enabled",function() Manager.EnabledTasks.guiding=true nextScan=0 end)
Config.Subscribe("quest_puffs",function() nextScan=0 end)
return true

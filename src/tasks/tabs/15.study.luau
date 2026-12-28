local Study=require("@s/features/ai/study")
local Plot=require("@s/features/ai/field_plot")
local Stats=require("@s/features/ai/session").Stats
local Config=require("@s/core/config")
local cfg=Config.State
local State=require("@s/state")
local Find=require("@s/movement/field").Find
local Items=require("@s/listeners/state").Items
local honey=require("@s/services").LocalPlayer.CoreStats.Honey
local Text=require("@s/library/preferences").Text
local num=require("@s/utils/format").FormatNum
local function show(id,value)
	local fn=Config.GetUpdateEvent(id)
	if fn then fn(value) end
end
local function forecast(now)
	local field
	for model in Items.WindyMob do
		local part=model.Parent and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
		if part then field=Find(part.Position) end
		if field then break end
	end
	Study.Windy(field,now)
	local from,to,hits,total=Study.Forecast()
	show("windy_forecast",if not from and to then Text("Next spawn").." → "..Text(to).." · "..hits.."/"..total
		elseif not from then Text("Waiting for Windy Bee").." · "..total.."/3"
		elseif to then Text(from).." → "..Text(to).." · "..hits.."/"..total
		else Text(from).." · "..Text("Transitions").." "..total.."/3")
end
local function replay()
	if not cfg.perf_preview then Config.Set("perf_preview",true) end
	if not Study.Play(os.clock()) then show("replay_info",Text("No recorded movement")) end
end
Config.OnChange("replay_start",replay)
Config.OnChange("replay_pause",Study.Pause)
Config.OnChange("replay_next",function() Study.Seek(30) end)
Config.OnChange("replay_back",function() Study.Seek(-30) end)
local function stop() Study.Stop() show("replay_info","") end
Config.OnChange("replay_stop",stop)
Config.Subscribe("record_route",function(on) if not on then stop() Study.ClearFrames() end end)
Config.Subscribe("perf_preview",function(on) if not on then stop() end end)
Config.Subscribe("windy_prediction",function() show("windy_forecast","") end)
local function clearComparison()
	show("compare_info","")
	show("compare_rates","")
end
Config.Subscribe("compare_farms",clearComparison)
Config.Subscribe("flower_heat",function() show("flower_info","") end)
Config.Subscribe("smart_heat",function() show("flower_info","") end)
local function reset()
	stop()
	Study.Reset()
	Plot.Reset()
	clearComparison()
	show("flower_info","")
end
Config.OnChange("ai_clear",function() require("@s/features/ai/session").Reset() reset() end)
Config.Subscribe("ai_enabled",clearComparison)

local last,previous,priorField,priorBoost,priorMode=0,honey.Value,nil,nil,nil
local nextWind,nextReport=0,0
local function tick(now)
	local dt,gain=now-last,math.max(0,honey.Value-previous)
	last,previous=now,honey.Value
	if cfg.windy_prediction and now>=nextWind then nextWind=now+0.5 forecast(now) end
	if not State.Active or not State.Root or not State.Root.Parent or State.Humanoid.Health<=0 then priorField=nil return end
	local pos=State.Root.Position
	local field=Find(pos)
	if cfg.record_route then Study.Record(now,field,pos) end
	local mode=Study.Active
	local boost=Stats.Boost==field
	local farming=cfg.autofarm and field and State.FieldName==field and State.Task1 and State.Task1.Name=="setfield"
		and State.Status=="farm" and not State.Context.Loot and not State.Context.Cancelled
	local stable=farming and field==priorField and dt>0 and dt<=1 and priorBoost==boost and priorMode==mode
	priorField,priorBoost,priorMode=if farming then field else nil,boost,mode
	if not stable then
		if not farming and now>=nextReport then
			nextReport=now+1
			show("flower_info","")
		end
		return
	end
	local report=now>=nextReport
	if report then nextReport=now+1 end
	if cfg.compare_farms and cfg.ai_enabled and mode==Study.UseAI(field,boost) then
		local name,u,a,winner,elapsed=Study.Compare(field,boost,dt,gain)
		if report then
			show("compare_info",Text(field).." · "..Text(if winner then "Selected" else "Testing").." "..name.." "..math.floor(elapsed)..Text(" sec"))
			show("compare_rates","Universe "..num(u).." · Atlas "..num(a).." "..Text("honey/min"))
		end
	end
	if cfg.smart_heat and cfg.flower_heat then
		local zone=workspace.FlowerZones:FindFirstChild(field)
		if not zone then return end
		local row=Plot.Sample(field,workspace:FindFirstChild("Flowers"),zone.Position,zone.Size,pos,dt,gain,now)
		if report then show("flower_info",if row then Text("Current flower").." · "..num(row.rate).." "..Text("honey/min").." · "..math.floor(row.time).."s" else "") end
	end
end
require("@s/core/tasks").Add("study",function()
	while true do
		tick(os.clock())
		task.wait(if cfg.perf_slow then 0.5 else 0.25)
	end
end)
return true

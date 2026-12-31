local Config = require("@s/core/config")
local cfg = Config.State
local State = require("@s/state")
local Tasks = require("@s/core/tasks")
local Services = require("@s/services")
local Player = Services.LocalPlayer
local Http = Services.HttpService
local Field = require("@s/movement/field")
local Log = require("@s/core/diagnostics")
local Text = require("@s/library/preferences").Text
local Night = require("@s/features/night_policy")
local storage = require("@s/core/storage").Folder
local path = storage.."/_night_"..Player.UserId..".json"

local function loadSession()
	local ok,s=pcall(function()
		if isfile(path) then return Http:JSONDecode(readfile(path)) end
	end)
	if ok and Night.valid(s) then return s end
end

local function duration(t)
	t=math.max(0,math.floor(t))
	return string.format("%02d:%02d:%02d",t//3600,t//60%60,t%60)
end

local function report(s)
	if not s then return {Text("No night sessions")} end
	local elapsed=math.max(1,s.updated-s.started)
	local rows={
		s.field.." · "..duration(elapsed),
		Text("Honey gained").."  "..string.format("%.0f",s.honey),
		Text("Honey per hour").."  "..string.format("%.0f",s.honey*3600/elapsed),
		Text("Estimated downtime").."  "..duration(s.idle),
		Text("Activity estimate").."  "..string.format("%.1f%%",100*math.max(0,1-s.idle/elapsed)),
		Text("Collected tokens").."  "..s.tokens,
		Text("Monster kills").."  "..s.kills,
		Text("Confirmed harvests").."  "..s.pots,
		Text("Recovery attempts").."  "..s.interventions,
		Text("Reconnect attempts").."  "..s.retries,
		Text("Resumed sessions").."  "..s.resumes,
		Text("Item requests").."  "..s.spent.."/"..s.limit,
		Text("Skipped checks").."  "..(s.skipped or 0),
		Text("Task errors").."  "..(s.taskErrors or 0),
		Text("Blocked requests").."  "..s.blocked,
		Text("Peak Lua memory").."  "..math.floor(s.peak or 0).." MB",
	}
	if s.reason then table.insert(rows,Text(s.reason)) end
	for _,p in s.schedule do
		table.insert(rows,p.name.." · "..p.field.." · "..Text("Estimated maturity").." "..os.date("%H:%M",p.at))
	end
	return rows
end

local function notify(s,msg)
	if s.alerts and State.DiscordEvent then State.DiscordEvent("night",msg) end
end

return function(library)
	local last=loadSession()
	local alive,closing=true,false
	local prev,originalFPS,nextSave,nextAlert,memHigh=nil,nil,0,0,0
	local function status(msg)
		local fn=Config.GetUpdateEvent("night_status")
		if fn then fn(msg) end
	end
	local function save()
		if not last then return false end
		local ok=pcall(function()
			if not isfolder(storage) then makefolder(storage) end
			writefile(path,Http:JSONEncode(last))
		end)
		if not ok and last.saved~=false then Log.Record("Night","Session save unavailable") end
		last.saved=ok
		return ok
	end
	local function cancelMove()
		State.Context.Cancelled,State.Context.Cancelled2=true,true
		if cfg.route_tween then require("@s/movement/pathfinding/route_tween").Cancel() end
		if State.Humanoid then State.Humanoid:Move(Vector3.zero,false) end
	end
	local function finish(reason)
		local s=State.Night
		if closing then return end
		if not s then
			if last and last.running then
				last.running,last.reason=false,reason
				save()
				status(Text(reason))
			end
			return
		end
		closing=true
		s.running,s.reason,s.updated=false,reason,math.min(os.time(),s.deadline)
		State.Night=nil
		if State.ResetNightNetwork then State.ResetNightNetwork() end
		save()
		Config.Set("autofarm",false)
		cancelMove()
		Config.Restore()
		if originalFPS then pcall(setfpscap,originalFPS) originalFPS=nil end
		closing=false
		status(Text(reason))
		notify(s,table.concat(report(s),"\n"))
	end
	local function apply(s)
		local set=Config.Override
		for id,value in {field=s.field,field_rotate=false,smart_field=false,smart_boost=false,
			quest_enabled=false,planters_enabled=s.planters,convert_honey=true,convert_wait=false,
			convert_field=false,convert_reset=false,convert_instant=false,convert_coconut_use=false,
			convert_snowflake=false,convert_cool_breeze=false,auto_rejoin=s.reconnect,ai_detour=true,smart_recovery=s.recover} do set(id,value) end
		if s.limit==0 then set("materials",false) end
		if s.planters then
			for id,value in {atlas_planters=false,planters_method="Nectar",pot_all=true,pot_repeat=true,
				pot_targets=false,planters_full=true,planters_rewards_enabled=false,
				planters_nectar_harvest_atpercentage=false,planters_nectar_harvest_after_time=false} do set(id,value) end
		end
		if s.low then
			for _,key in {"perf_auto","perf_shadows","perf_water","perf_post","perf_light","reduce_motion","hide_particles"} do set(key,true) end
			set("flight_fx",false)
			if cfg.perf_mode=="BlueStacks" then
				set("perf_slow",true)
				set("perf_interval",math.max(150,cfg.perf_interval or 0))
				set("perf_budget",1)
				set("perf_map",math.max(800,cfg.perf_map or 0))
			end
			if type(getfpscap)=="function" and type(setfpscap)=="function" then
				local ok,old=pcall(getfpscap)
				if ok and type(old)=="number" and pcall(setfpscap,if old>0 then math.min(old,s.fps) else s.fps) then originalFPS=old end
			end
		end
	end
	local function start(s)
		if State.Night or closing then return end
		if not Night.valid(s) then status(Text("Setup failed")) return end
		if not Field.FieldNames[s.field] then status(Text("Field unavailable")) return end
		Config.Set("autofarm",false)
		Config.SaveConfig(true)
		State.Night,last=s,s
		if State.ResetNightNetwork then State.ResetNightNetwork() end
		prev,nextSave,nextAlert,memHigh=nil,0,0,0
		local ok,err=pcall(apply,s)
		if not ok then Log.Record("Night",err) finish("Setup failed") return end
		save()
		Config.Override("autofarm",true)
		status(s.field.." · "..duration(s.deadline-os.time()))
	end
	local function recover(s,action,now)
		cancelMove()
		if action=="route" then
			if State.Humanoid and State.Humanoid.Health>0 then State.Humanoid.Jump=true end
		elseif action=="field" or action=="hive" then
			State.SprinklersField=nil
			Field.Set(s.field,true,true)
			if action=="hive" then
				local hive=Player:FindFirstChild("Honeycomb")
				local core=Player.CoreStats
				if not hive or not hive.Value then Log.Record("Night","Hive unavailable") end
				if core.Pollen.Value>=core.Capacity.Value*0.9 then Config.Override("convert_honey_at",90) end
				Config.RunAction("autofarm",false,true)
				Config.RunAction("autofarm",true,false)
			end
		elseif action=="connection" then
			save()
			if State.CheckNightNetwork then State.CheckNightNetwork() end
			s.stage=0
			s.progress=now
		end
		-- Give the current task a chance to release movement before replacing a stalled worker.
		local worker=Tasks.Get("farm")
		if action=="field" and worker then
			local revision=State.NightRevision
			task.delay(5,function()
				if not alive or State.Night~=s or not cfg.autofarm or State.NightRevision~=revision
					or Tasks.Get("farm")~=worker or not State.Context.Cancelled then return end
				cancelMove()
				Tasks.Cancel("farm")
				State.Task1,State.Task2=nil,nil
				State.StopDig=nil
				require("@s/tasks").Start(require("@s/features/atlas"))
			end)
		elseif not worker then
			require("@s/tasks").Start(require("@s/features/atlas"))
		end
		if not Tasks.Get("autodig") then Config.RunAction("autofarm",true,false) end
		Log.Record("Night",action)
		if action~="route" and now>=nextAlert then
			nextAlert=now+300
			notify(s,Text("Recovery attempts").." · "..action.." · "..s.field)
		end
	end
	local function tick(s,now)
		if now>=s.deadline then
			if s.deadline-s.updated>5 then s.idle+=s.deadline-s.updated end
			finish("Night completed")
			return
		end
		if not cfg.autofarm then finish("Night stopped") return end
		local core=Player.CoreStats
		local root,hum=State.Root,State.Humanoid
		local job=State.Task1 and State.Task1.Name
		local sub=State.Task2 and State.Task2.Name
		local dead=not root or not root.Parent or not hum or hum.Health<=0
		local pos=if dead then nil else root.Position
		local x={pos=pos,honey=core.Honey.Value,pollen=core.Pollen.Value,tokens=s.tokens,kills=s.kills,pots=s.pots}
		local old=prev or x
		prev=x
		local waiting=dead or job=="menus" or job=="nightmatch" or job=="monsters" or job=="planters"
		if waiting then s.waitSince=s.waitSince or now else s.waitSince=nil end
		local converting=sub=="convert" and core.Capacity.Value>0 and x.pollen>0
		local action=Night.step(s,now,{
			gain=math.max(0,x.honey-old.honey),pollen=if converting then x.pollen<old.pollen else x.pollen~=old.pollen,
			harvest=x.pots~=old.pots,kill=x.kills~=old.kills,picked=x.tokens~=old.tokens,
			waiting=(State.FireflyWaitUntil and State.FireflyWaitUntil>os.clock()) or (waiting and now-s.waitSince<120),
			converting=converting,
			moving=not dead and job=="setfield" and sub~="convert" and (sub=="movetofield" or hum.MoveDirection.Magnitude>0.1),
			moved=pos and old.pos and (pos-old.pos).Magnitude>1,
		})
		if action then recover(s,action,now) end
		local mb=gcinfo()/1024
		s.peak=math.max(s.peak or 0,mb)
		memHigh=if mb>512 then memHigh+1 else 0
		if s.low and memHigh==10 then
			Config.Override("perf_candidates",math.min(12,cfg.perf_candidates))
			Config.Override("perf_map",math.max(1000,cfg.perf_map))
			Config.Override("perf_zones",math.max(500,cfg.perf_zones))
		end
		if now>=nextSave then save() nextSave=now+15 end
		status(duration(s.deadline-now).." · "..s.field.." · "..(if s.saved then tostring(s.pots) else Text("Save failed")))
	end
	State.NightNetworkAlert=function()
		if State.Night and State.Night.retries==1 then notify(State.Night,Text("Reconnect attempts").." · "..State.Night.field) end
	end
	State.SaveNight=save
	Config.OnChange("night_start",function() start(Night.new(os.time(),State.ActiveConfig,cfg.night_field,cfg)) end)
	Config.OnChange("night_stop",function() finish("Night stopped") end)
	Config.OnChange("night_report",function()
		local showList=require("@s/ui_modals/list")
		showList(library,Text("Morning report"),function()
			local rows={}
			for _,line in report(last) do table.insert(rows,{Text=line}) end
			return rows
		end)
	end)
	local off=Config.Subscribe("autofarm",function(on)
		if not on and State.Night then finish("Night stopped") end
	end)
	library.Screen.Destroying:Once(function()
		alive=false
		off()
		if State.Night then save() end
		if originalFPS then pcall(setfpscap,originalFPS) end
		State.SaveNight=nil
		State.NightNetworkAlert=nil
	end)
	if last and last.running then
		local now=os.time()
		if now>=last.deadline then
			last.idle+=math.max(0,last.deadline-last.updated)
			last.running,last.updated,last.reason=false,last.deadline,"Night completed"
			save()
		elseif last.resume and cfg.night_resume and last.profile==State.ActiveConfig and now>=last.updated then
			last.idle+=now-last.updated
			last.resumes+=1
			last.progress,last.updated,last.stage=now,now,0
			last.still,last.waitSince,last.returnUntil=0,nil,nil
			start(last)
		else
			status(Text("Night paused"))
		end
	end
	Tasks.Add("night",function()
		local failures, session = 0, nil
		while alive do
			task.wait(1)
			if alive and State.Night then
				local active = State.Night
				if session ~= active then session, failures = active, 0 end
				local ok,err=pcall(tick,active,os.time())
				if ok then
					failures = 0
				elseif State.Night == active then
					failures += 1
					active.taskErrors = (active.taskErrors or 0) + 1
					Log.Record("Night",err)
					if not active.recover or failures >= 3 or os.time() >= active.deadline then
						finish("Night stopped")
					else
						save()
					end
				end
			end
		end
	end)
end

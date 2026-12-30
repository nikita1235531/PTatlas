local Config=require("@s/core/config")
local cfg=Config.State
local State=require("@s/state")
local Services=require("@s/services")
local Http=Services.HttpService
local Player=Services.LocalPlayer
local Field=require("@s/movement/field")
local Remotes=require("@s/remotes")
local Format=require("@s/utils/format")
local Metrics=require("@s/library/features/metrics")
local Text=require("@s/library/preferences").Text
local Theme=require("@s/features/field_policy").Theme
local Card=require("@s/integrations/discord_card")
local HoneyReport=require("@s/integrations/honey_report")
local byField={}
for name,fields in require("@s/utils/constants/planters/nectar_fields") do
	for _,field in fields do byField[field]=name end
end
local Stats=require("@s/features/ai/session").Stats
local folder=require("@s/core/storage").Folder
local file=folder.."/_discord_"..Player.UserId..".txt"

return function(library)
	local endpoint,earned,rate,chart=nil,"0","0",""
	local elapsed=0
	local alive,busy,nextReport,generation=true,false,nil,0
	local queue={}
	local function status(key)
		local show=Config.GetUpdateEvent("discord_status")
		if show then show(Text(key)) end
	end
	pcall(function()
		if isfile(file) then endpoint=Card.Address(readfile(file)) end
	end)
	status(if endpoint then "Webhook configured" else "Webhook not set")
	local function change(url)
		generation+=1
		table.clear(queue)
		endpoint,nextReport=url,nil
		local ok=pcall(function()
			if not isfolder(folder) then makefolder(folder) end
			writefile(file,url or "")
		end)
		if not ok then
			status(if url then "Session only" else "Could not clear local file")
		else
			status(if url then "Webhook configured" else "Webhook not set")
		end
	end
	Config.OnChange("discord_address",function(value)
		local url=Card.Address(value)
		if not url then
			if value~="" then
				Config.Set("universe_discord",false)
				generation+=1
				table.clear(queue)
				endpoint=nil
				status("Invalid Discord URL")
			end
			return
		end
		change(url)
	end)
	Config.OnChange("discord_forget",function()
		Config.Set("universe_discord",false)
		change(nil)
	end)
	Metrics.Bind(library.Screen,function(values,r,g,_,seconds)
		rate,earned,elapsed=r,g,seconds or 0
		if cfg.discord_graph then chart=Card.Graph(values) end
	end)
	local function make(title,fields,detail)
		return Card.Card(Text(title),Theme(cfg,State.FarmingFieldName,Field),fields,detail,os.time())
	end
	local function report()
		local now=workspace:GetServerTimeNow()
		local cache=Remotes.Cache() or {}
		local blessing=cfg.webhook_balloon and Remotes.GetBuffTile("Balloon Blessing")
		local data={
			earned=earned,rate=rate,elapsed=elapsed,now=now,byField=byField,nectars={},
			pollen=cache.HiveBalloon and cache.HiveBalloon.Pollen or 0,blessing=blessing and blessing.Combo or 0,
			planters=State.MapPots or {},eggs=cache.Eggs or {},loot=Stats.Loot or {},offers={},
		}
		if cfg.webhook_nectars then
			for _,name in {"Comforting","Motivating","Refreshing","Satisfying","Invigorating"} do
				local tile=Remotes.GetBuffTile(name.." Nectar")
				if tile and tile.TimerStart and tile.TimerDur then data.nectars[name]=tile.TimerStart+tile.TimerDur-now end
			end
		end
		if cfg.webhook_planters and State.RefreshPlanterTimers then
			local ok,list=pcall(State.RefreshPlanterTimers)
			if ok then data.planters=list or {} end
		end
		if cfg.webhook_dapper then
			local ok,offers=pcall(function()
				return require(game.ReplicatedStorage.ShopTools.CyclingShopTools).GetCache()
			end)
			if ok and type(offers)=="table" then data.offers=offers end
		end
		local fields=HoneyReport(cfg,data,Format)
		if State.Night then table.insert(fields,{name="🌙  "..Text("Night remaining"),value=Format.FormatTime(math.max(0,State.Night.deadline-os.time()))}) end
		if cfg.discord_graph and chart~="" then table.insert(fields,{name="📊  "..Text("Honey · 60 min"),value="`"..chart.."`"}) end
		local payload=make("Farm report",fields)
		local embed=payload.embeds[1]
		embed.author={name="Honey Update - Universe",icon_url=Card.HoneyIcon}
		embed.title,embed.footer,embed.timestamp=nil,nil,nil
		return payload
	end

	local function deliver(job)
		local send=request or http_request
		if type(send)~="function" then status("HTTP unavailable") return end
		for attempt=1,2 do
			if not alive or job.generation~=generation or not endpoint or (not job.test and not cfg.universe_discord) then return end
			local ok,response=pcall(send,{Url=endpoint,Method="POST",Headers={["Content-Type"]="application/json"},Body=Http:JSONEncode(job.data)})
			if not alive or job.generation~=generation then return end
			if not ok or type(response)~="table" then status("Discord delivery failed") return end
			local code=response.StatusCode
			if code==200 or code==204 then status("Delivered to Discord") return end
			if code~=429 or attempt==2 then status("Discord delivery failed") return end
			local parsed,info=pcall(Http.JSONDecode,Http,response.Body)
			local delay=if parsed and type(info)=="table" then tonumber(info.retry_after) else nil
			if delay and delay>60 then status("Discord rate limit") return end
			status("Discord rate limit")
			task.wait(math.max(1,delay or 3))
		end
	end
	local function enqueue(payload,test)
		if not alive or not test and not cfg.universe_discord then return end
		if not endpoint then status("Webhook not set") return end
		if #queue>=8 then status("Discord rate limit") return end
		table.insert(queue,{data=payload,test=test,generation=generation})
		if busy then return end
		busy=true
		task.spawn(function()
			while alive and #queue>0 do
				if not pcall(deliver,table.remove(queue,1)) then status("Discord delivery failed") end
				task.wait(1)
			end
			busy=false
		end)
	end
	Config.OnChange("webhook_test",function() enqueue(report(),true) end)
	Config.OnChange("discord_preview",function()
		local list=require("@s/ui_modals/list")
		local embed=report().embeds[1]
		list(library,embed.author.name,function()
			local rows={}
			for _,f in embed.fields do
				if f.name~="\u{200B}" then table.insert(rows,{Text=f.name.."\n"..f.value}) end
			end
			return rows
		end)
	end)
	local events={boss={"discord_boss","Boss defeated"},pot={"discord_pot","Planter collected"},
		network={"webhook_disconnect","Connection lost"},night={"night_alerts","Night Mode"}}
	local eventIcons={boss="⚔️",pot="🪴",network="📡",night="🌙"}
	State.DiscordEvent=function(kind,message)
		local event=events[kind]
		if not event or not cfg.universe_discord or not cfg[event[1]] or not endpoint then return end
		local ticket=generation
		task.defer(function()
			if alive and ticket==generation and cfg[event[1]] then pcall(function()
				local payload=make(event[2],nil,message)
				payload.embeds[1].title=eventIcons[kind].."  "..payload.embeds[1].title
				enqueue(payload)
			end) end
		end)
	end
	for _,id in {"universe_discord","webhook_interval","discord_periodic","autofarm"} do
		library.Screen.Destroying:Once(Config.Subscribe(id,function()
			nextReport=nil
			if not cfg.universe_discord and id=="universe_discord" then generation+=1 table.clear(queue) end
		end))
	end
	library.Screen.Destroying:Once(function()
		alive=false
		State.DiscordEvent=nil
		table.clear(queue)
	end)
	require("@s/core/tasks").Add("universe_discord",function()
		while alive do
			task.wait(1)
			if alive and endpoint and cfg.universe_discord and cfg.discord_periodic and cfg.autofarm then
				local now=os.clock()
				nextReport=nextReport or now+60*cfg.webhook_interval
				if now>=nextReport then
					nextReport=nil
					local ok,payload=pcall(report)
					if ok then enqueue(payload) else status("Report unavailable") end
				end
			end
		end
	end)
end

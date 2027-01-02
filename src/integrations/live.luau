local services=require("@s/services")
local http=services.HttpService
local me=services.LocalPlayer
local state=require("@s/state")
local config=require("@s/core/config")
local cfg=config.State
local fields=require("@s/movement/field").FieldNames
local digest=require("@s/utils/digest")
local radar=require("@s/integrations/radar")
local function guid() return (http:GenerateGUID(false):gsub("-",""):lower()) end
local function label(id,text)
	local update=config.GetUpdateEvent(id.."_status")
	if update then update(text) end
end
local function allowedKey(k)
	return type(k)=="string" and #k==32 and k:match("^[a-f0-9]+$")
end
return function(screen)
	local draw=radar.Create(screen)
	local api=WebSocket or websocket or (syn and syn.websocket)
	local active={}
	local alive=true
	local stats=me.CoreStats
	local fieldList={}
	for field in fields do table.insert(fieldList,field) end
	table.sort(fieldList)
	local function stop(id,reason)
		local session=active[id]
		active[id]=nil
		if id=="party" then state.UniverseRoster=nil end
		if session and session.ws then pcall(function() session.ws:Close() end) end
		if alive then label(id,reason or "Отключено") end
	end
	local function send(id,s,data)
		if not pcall(function() s.ws:Send(http:JSONEncode(data)) end) and active[id]==s then
			stop(id,"Нет соединения")
		end
	end
	local function receive(id,s,m)
		if type(m)~="table" or not cfg.enable_websocket then return end
		if id=="party" then
			if m.type=="joined" then
				s.ready=true
				label(id,"В группе · 1/6")
			elseif m.type=="roster" and type(m.members)=="table" then
				s.members=m.members
				state.UniverseRoster=m.members
				local lines={`Группа · {#m.members}/6` }
				for _,p in m.members do
					table.insert(lines,`{if p.running then "▶" else "■"} {p.name} · {p.field} · {p.bag}%`)
				end
				label(id,table.concat(lines,"\n"))
			end
			return
		end
		if m.type=="paired" and allowedKey(m.key) then
			s.link=s.base:gsub("^ws","http").."/#"..s.room.."."..m.key
			s.ready=true
			label(id,"Готово · скопируй личную ссылку")
		elseif s.ready and m.type=="farm" and type(m.running)=="boolean" then
			if not m.running and state.Night then config.RunAction("night_stop") end
			config.Set("autofarm",m.running)
		elseif s.ready and m.type=="field" and not state.Night and type(m.field)=="string" and fields[m.field] then
			config.Set("field",m.field)
		end
	end
	local function start(id,code)
		local url=(cfg.storm_url or ""):gsub("/+$","")
		if not cfg.enable_websocket or not api or not api.connect then label(id,"Включи WebSocket") return end
		if url~="ws://127.0.0.1:8788" and not url:match("^wss://[%w%.%-]+$") then label(id,"Проверь адрес Storm") return end
		local party=id=="party"
		if party and (not allowedKey(code) or game.JobId=="") then label(id,"Проверь код и сервер") return end
		local room=if party then digest("Universe/party/"..game.JobId.."/"..code) else guid()
		if not room then label(id,"Нет SHA-256") return end
		stop(id,"Подключение…")
		local s={base=url,room=room,code=code,started=os.clock(),members={}}
		active[id]=s
		task.spawn(function()
			local ok,ws=pcall(api.connect,url.."/"..id.."/"..room)
			if active[id]~=s then
				if ok and ws then pcall(function() ws:Close() end) end
				return
			end
			if not ok or not ws then stop(id,"Сервер недоступен") return end
			s.ws=ws
			ws.OnClose:Connect(function()
				if active[id]==s then stop(id,"Соединение закрыто") end
			end)
			ws.OnMessage:Connect(function(raw)
				if active[id]~=s or type(raw)~="string" or #raw>12000 then return end
				local parsed,m=pcall(http.JSONDecode,http,raw)
				if parsed then receive(id,s,m) end
			end)
			send(id,s,if party then {type="join",key=code} else {type="host"})
		end)
	end
	local function copy(id)
		local s=active[id]
		if not s or not s.ready then label(id,"Сначала подключись") return end
		local value=s.link or s.code
		if setclipboard and pcall(setclipboard,value) then label(id,"Скопировано")
		elseif state.Notify then state.Notify("Universe",value) end
	end
	config.OnChange("live_start",function() start("live") end)
	config.OnChange("live_copy",function() copy("live") end)
	config.OnChange("live_stop",function() stop("live") end)
	config.OnChange("party_create",function() start("party",guid()) end)
	config.OnChange("party_join",function(v) if type(v)=="string" then start("party",v:lower():match("^%s*(.-)%s*$")) end end)
	config.OnChange("party_copy",function() copy("party") end)
	config.OnChange("party_leave",function() stop("party") end)
	local last,tx,shown=0,0,false
	local conn=services.RunService.Heartbeat:Connect(function()
		local now=os.clock()
		if now<last then return end
		last=now+0.35
		for id,s in active do
			if not cfg.enable_websocket or s.base~=(cfg.storm_url or ""):gsub("/+$","") or not s.ready and now-s.started>12 then stop(id) end
		end
		local visible=cfg.live_map or cfg.live_boss
		local live,party=active.live,active.party
		local points=if visible or live and now>=tx then radar.Scan() else {}
		if party and party.ready and not cfg.anonymous then
			for _,member in party.members do
				for _,point in points do
					if point.kind=="player" and point.name==member.name then point.friend=true end
				end
			end
		end
		if visible or shown then draw(points) end
		shown=visible
		if now<tx or not (live or party) then return end
		tx=now+2
		local bag=math.clamp(math.floor(stats.Pollen.Value/math.max(1,stats.Capacity.Value)*100),0,100)
		local field=state.FieldName or cfg.field or "—"
		if party and party.ready then
			send("party",party,{type="status",name=if cfg.anonymous then "Bee" else me.Name,field=field,bag=bag,running=cfg.autofarm})
		end
		if live and live.ready then
			for i=#points,49,-1 do points[i]=nil end
			for _,p in points do if p.kind=="player" then p.name="Игрок" end end
			send("live",live,{type="state",bag=bag,running=cfg.autofarm,field=field,selected=cfg.field,night=state.Night~=nil,
				fields=fieldList,honey=stats.Honey.Value,points=points,party=if party then party.members else {}})
		end
	end)
	screen.Destroying:Once(function()
		alive=false
		conn:Disconnect()
		stop("live")
		stop("party")
	end)
end

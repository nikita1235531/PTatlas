local K=require("@s/library/features/panel_kit")
local T=K.T
local U=require("@s/library/utils")
local C=require("@s/core/config")
local P=require("@s/library/preferences")
local D=require("@s/library/features/os_data")
local State=require("@s/state")
local S=require("@s/services")
local F=require("@s/utils/format").FormatNum
local Log=require("@s/core/diagnostics")
local Perf=require("@s/features/ai/session").Performance
local Economy=require("@s/features/economy")
local cfg=C.State
local function rows(target,values)
	for _,value in values do table.insert(target,value) end
end

return function(ui,tab,items)
	local page=tab.Left
	local root=K.Box(page.Frame,"UniverseOS",0,420)
	root.BackgroundTransparency=1
	local history=require("@s/library/features/os_history")(ui.Screen)
	local saved=history.saved
	local selected=1
	local render
	local nav={}
	local function labels()
		return {T("Улей 3D","3D Hive"),T("Планы","Planner"),T("История","Timeline"),
			"Wrapped",T("Друзья","Friends"),T("Стили","Styles"),
			T("Система","System"),T("Избранное","Favorites"),T("Обновления","Updates")}
	end
	local content=K.Box(root,"Workspace",104,300,U.ObjectColor)
	local header=K.Label(content,12,8,12,25,15,U.Ice)
	local notice=K.Label(content,12,35,12,22,12,U.Lilac)
	local hive=K.Box(content,"Hive3D",62,332,U.BackgroundColor)
	local drawHive
	local body=K.Label(content,12,64,12,200,13,U.Text)
	body.TextTruncate=Enum.TextTruncate.None
	body.TextYAlignment=Enum.TextYAlignment.Top
	body.TextWrapped=true
	body.RichText=false
	local swatch=K.Box(content,"PaletteSwatch",0,108,U.BackgroundColor)
	local example=K.Label(swatch,12,10,12,84,13,U.Text)
	example.TextWrapped=true
	local actions,inputs={},{}
	local function input(hint,value)
		local box=Instance.new("TextBox")
		box.Text=value or ""
		box.ClearTextOnFocus=false
		box.PlaceholderText=hint
		box.Font=Enum.Font.BuilderSansMedium
		box.BackgroundColor3=U.BackgroundColor
		box.TextColor3=U.Text
		box.PlaceholderColor3=U.Muted
		box.TextSize=13
		box.BorderSizePixel=0
		box.Size=UDim2.new(1,-20,0,30)
		box.Parent=content
		U.AddCorner(box,7)
		table.insert(inputs,box)
		return box
	end
	local function action(title,fn)
		local button=K.Button(content,0,0,100,title,function()
			local ok,result=pcall(fn)
			if not ok then
				Log.Record("Universe OS",result)
				notice.Text=T("Ошибка · см. диагностику","See diagnostics")
			else
				notice.Text=result or ""
			end
			render()
		end)
		table.insert(actions,button)
		return button
	end
	local function save()
		P.Save()
		return T("Сохранено","Saved")
	end
	local function restoreScreen()
		ui.Screen.Enabled=true
	end
	local function cinematic()
		ui.Screen.Enabled=false
		task.delay(10,function()
			if ui.Screen.Parent and not ui.Screen.Enabled then restoreScreen() end
		end)
	end
	local preview
	local backup
	local function checkpoint()
		backup=C.Export()
		return T("Снимок настроек создан до выхода","Snapshot saved for this session")
	end
	local function rollback()
		if not backup then return T("Сначала создай снимок","Take a snapshot first") end
		local before=C.Export()
		local ok,reason=require("@s/utils/config").ImportJSON(backup)
		if not ok then return tostring(reason) end
		backup=before
		return T("Настройки восстановлены","Settings restored")
	end
	local function configure()
		for _,set in {inputs,actions} do
			for _,obj in set do obj:Destroy() end
			table.clear(set)
		end
		notice.Text=""
		if selected==1 then
			action(T("Скрыть HUD на 10 с","Hide HUD for 10s"),cinematic)
		elseif selected==2 then
			local gear=input(T("Название экипировки","Equipment name"),saved.gear)
			local cost=input("Honey=1000000, Glue=5",saved.plan)
			action(T("Записать план","Save plan"),function()
				if cost.Text~="" and not D.plan(cost.Text) then return "Honey=1000000, Glue=5" end
				saved.gear,saved.plan=gear.Text:sub(1,60),cost.Text
				return save()
			end)
		elseif selected==4 then
			local goal=input(T("Мёд за день","Daily honey"),tostring(saved.goal))
			action(T("Цель на день","Daily goal"),function()
				local number=tonumber(goal.Text)
				if not number or number<1 or number>9e15 then return T("Проверь число","Check amount") end
				saved.goal=math.floor(number)
				return save()
			end)
		elseif selected==5 then
			local friend=input("Roblox username")
			action(T("Добавить / убрать","Add / remove"),function()
				local name=friend.Text
				if #name<3 or #name>20 or not name:match("^[%w_]+$") then return T("Проверь имя","Check username") end
				local id=name:lower()
				saved.friends[id]=if saved.friends[id] then nil else name
				friend.Text=""
				return save()
			end)
			action("Discord RPC",function()
				if not history.toggle() then return T("Файл недоступен","File unavailable") end
				return if history.presence then T("Запусти локальный мост Discord","Start Discord bridge") else "Off"
			end)
		elseif selected==6 then
			local code=input("U2-…",D.code(cfg) or "")
			preview=D.parse(code.Text) or D.parse("U2-1-100-100-15-0")
			action(T("Следующая тема","Next theme"),function()
				local idx=table.find(D.themes,preview.theme)
				preview.theme=D.themes[idx%#D.themes+1]
				code.Text=D.code(preview)
			end)
			action(T("Предпросмотр","Preview"),function()
				local data=D.parse(code.Text)
				if not data then return T("Неверный код","Invalid code") end
				preview=data
			end)
			action(T("Применить","Apply"),function()
				local data=D.parse(code.Text)
				if not data then return T("Неверный код","Invalid code") end
				checkpoint()
				preview=data
				for key,v in data do C.Set(key,v) end
				return save()
			end)
			action(T("Копировать код","Copy code"),function()
				if not D.parse(code.Text) then return T("Неверный код","Invalid code") end
				setclipboard(code.Text)
				return T("Скопировано","Copied")
			end)
		elseif selected==7 then
			action(T("Снимок","Snapshot"),checkpoint)
			action(T("Откат","Rollback"),rollback)
		elseif selected==8 then
			for _,id in P.Pins do
				for _,item in items do
					if item.ID==id then
						action("★  "..P.Text(item.Title),function()
							if item.IsAvailable() then item.NavigateTo() else ui.OpenSearch() end
						end)
						break
					end
				end
			end
			action("＋  Ctrl K",function() ui.OpenSearch() end)
		end
	end
	for i,title in labels() do
		nav[i]=K.Button(root,0,0,80,title,function()
			selected=i
			configure()
			render()
		end)
	end
	local function planner(lines)
		table.insert(lines,T("Экипировка · ","Equipment · ")..saved.gear)
		local need=D.plan(saved.plan) or {}
		local list={}
		for key,n in need do
			local have=history.stock[key] or 0
			local missing=math.max(0,n-have)
			local speed=history.rate[key]
			local eta=if missing==0 then "✓" elseif speed then "~"..math.ceil(missing/speed/60).." min" else "—"
			table.insert(list,key.."   "..F(have).." / "..F(n).."    −"..F(missing).."   "..eta)
		end
		table.sort(list)
		rows(lines,list)
		table.insert(lines,T("Цена вручную · прогноз по приросту за сессию","Enter costs above · ETA by session rate"))
		table.insert(lines,T("Крафт · требуется / не хватает","Craft · need / missing"))
		local function recipe(name)
			local db=S.ReplicatedStorage:FindFirstChild("BlenderRecipes")
			if not db then return end
			local ok,result=pcall(function() return require(db).Get(name) end)
			if ok then return result end
		end
		local report=Economy.Craft(cfg,history.stock,recipe)
		table.insert(lines,if report=="" then T("Выбери рецепты в крафте","Select crafting recipes") else report)
	end
	local function community(lines)
		local names={}
		for _,player in S.Players:GetPlayers() do names[player.Name:lower()]=true end
		local members=State.UniverseRoster or {}
		local count,bag=0,0
		for _,m in members do
			if m.running then count+=1 end
			bag+=tonumber(m.bag) or 0
			names[m.name:lower()]=true
		end
		table.insert(lines,T("В группе ","Party ")..#members.."   ·   ▶ "..count.."   ·   "..T("Средний рюкзак ","Avg. bag ")..math.round(bag/math.max(1,#members)).."%")
		for _,m in members do table.insert(lines,m.name.."  ·  "..m.field.."  ·  "..m.bag.."%") end
		table.insert(lines,T("Друзья на сервере и в группе","Friends on server or in party"))
		for id,name in saved.friends do table.insert(lines,(if names[id] then "●  " else "○  ")..name) end
		table.insert(lines,"Discord RPC  ·  "..(if history.presence then "ON" else "OFF"))
		table.insert(lines,T("Локальный мост передаёт доход в час и рюкзак.","Local bridge displays hourly income and backpack."))
	end
	local function report()
		local lines={}
		if selected==2 then
			planner(lines)
		elseif selected==3 then
			table.insert(lines,T("Изменения за 15 с · последние 100","15s samples · latest 100 changes"))
			for _,event in saved.events do
				table.insert(lines,os.date("%d.%m %H:%M",event.time).."   "..event.name.."   "..(if event.delta>0 then "+" else "")..F(event.delta))
			end
		elseif selected==4 then
			local now=os.time()
			local total,seconds,best=D.week(saved.days,now)
			local today=saved.days[tostring(math.floor(now/86400))]
			local amount=if today then today.gain else 0
			rows(lines,{T("Сегодня UTC   ","Today UTC   ")..F(amount).." / "..F(saved.goal).."  ·  "..math.min(100,math.floor(amount/saved.goal*100)).."%",
				"Universe Wrapped  ·  "..F(total).." 🍯  ·  "..math.floor(seconds/60).." min",
				T("Лучший день  ","Best day  ")..best})
			for i=0,6 do
				local stamp=now-i*86400
				local day=saved.days[tostring(math.floor(stamp/86400))]
				table.insert(lines,os.date("!%d.%m",stamp).."   "..(if day then F(day.gain).."   ·   "..math.floor(day.time/60).." min" else "—"))
			end
		elseif selected==5 then
			community(lines)
		elseif selected==6 then
			rows(lines,{preview.theme.."   ·   UI "..preview.ui_scale.."%   ·   HUD "..preview.hud_scale.."%",
				T("Прозрачность ","Transparency ")..preview.hud_opacity.."%",
				T("Код передаёт оформление и настройку анимаций.","Code shares appearance and motion settings.")})
		elseif selected==7 then
			local fps=math.round(Perf.FPS or 0)
			table.insert(lines,"FPS  "..fps.."   ·   "..T("Ошибок ","Errors ")..Log.Count())
			if fps>0 and fps<25 then table.insert(lines,T("Низкий FPS · уменьши детализацию карты","Low FPS · reduce map detail")) end
			if not next(history.stock) then table.insert(lines,T("Ожидание данных инвентаря","Waiting for inventory")) end
			if not State.UniverseRoster then table.insert(lines,T("Группа отключена","Party disconnected")) end
			if backup then table.insert(lines,T("Есть снимок текущей сессии","Session snapshot available")) end
			for i=1,5 do
				local line=Log.Line(i)
				if line~="" then
					local lower=line:lower()
					if lower:find("timeout") then table.insert(lines,T("Таймаут · проверь соединение","Timeout · check connection"))
					elseif lower:find("nil") then table.insert(lines,T("Отсутствуют данные модуля","Missing module data")) end
					table.insert(lines,line)
				end
			end
		elseif selected==8 then
			table.insert(lines,T("Закрепляй функции через поиск","Pin controls from search"))
		elseif selected==9 then
			rows(lines,{"Universe OS  ·  "..T("Улей 3D, цели, отчёт и стили","3D hive, goals, reports and styles"),
				"78d72ef  ·  "..T("Слои карты и выбор объектов","Map layers and object focus"),
				"8335f08  ·  "..T("Маршруты и сбор токенов","Routes and pickups"),
				"f872659  ·  "..T("Контроль срока ключа","License expiry"),
				"8bf2fe3  ·  "..T("Настройки шаров","Balloon settings")})
		end
		return table.concat(lines,"\n")
	end
	local function update()
		local w=K.Width(page.Frame)
		local names=labels()
		for i,button in nav do
			button.Text=names[i]
			button.Position=UDim2.fromOffset((i-1)%3*(w+6)/3,math.floor((i-1)/3)*34)
			button.Size=UDim2.fromOffset((w-12)/3,28)
			button.TextColor3=if selected==i then U.Ice else U.Muted
		end
		header.Text="Universe OS   /   "..names[selected]
		local top=62
		for _,box in inputs do
			box.Position=UDim2.fromOffset(10,top)
			top+=36
		end
		for i,b in actions do
			b.Position=UDim2.fromOffset(10+(i-1)%2*(w-14)/2,top+math.floor((i-1)/2)*34)
			b.Size=UDim2.fromOffset((w-26)/2,28)
		end
		top+=math.ceil(#actions/2)*34
		hive.Visible=selected==1
		swatch.Visible=selected==6
		body.Visible=not hive.Visible and not swatch.Visible
		if hive.Visible then
			hive.Position=UDim2.fromOffset(0,top)
			if not drawHive then drawHive=require("@s/library/features/os_hive")(hive) end
			drawHive()
			top+=332
		elseif swatch.Visible then
			local index=table.find(D.themes,preview.theme)
			swatch.Position=UDim2.fromOffset(0,top)
			swatch.BackgroundTransparency=preview.hud_opacity/100
			swatch.BackgroundColor3=Color3.fromHex(D.colors[index])
			example.TextColor3=Color3.fromHex(D.ink[index])
			example.TextSize=math.round(13*preview.ui_scale/100)
			example.Text=report()
			local height=math.max(108,S.TextService:GetTextSize(example.Text,example.TextSize,Enum.Font.SourceSansBold,Vector2.new(math.max(1,w-32),1000)).Y*1.35+28)
			example.Size=UDim2.new(1,-24,0,height-20)
			swatch.Size=UDim2.new(1,0,0,height)
			top+=height
		else
			body.Text=report()
			body.Position=UDim2.fromOffset(12,top)
			local size=S.TextService:GetTextSize(body.Text,body.TextSize,Enum.Font.SourceSansBold,Vector2.new(math.max(1,w-32),10000))
			local height=math.max(100,math.ceil(size.Y*1.35)+24)
			body.Size=UDim2.new(1,-24,0,height)
			top+=height
		end
		content.Size=UDim2.new(1,0,0,top+12)
		root.Size=UDim2.new(1,0,0,top+120)
	end
	configure()
	render=K.Bind(ui,page,update,1,"Universe OS")
	P.Watch(root,function()
		if selected==8 then configure() render() end
	end,true)
end

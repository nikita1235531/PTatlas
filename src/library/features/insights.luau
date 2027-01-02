local K = require("@s/library/features/panel_kit")
local T = K.T
local U = require("@s/library/utils")
local Data = require("@s/library/features/insight_data")
local Session = require("@s/features/ai/session")
local Remotes = require("@s/remotes")
local State = require("@s/state")
local Prefs = require("@s/library/preferences")
local cfg = require("@s/core/config").State
local RS = require("@s/services").ReplicatedStorage
local Icons = require("@s/library/icons")
local Format = require("@s/utils/format").FormatNum
local Bee=require("@s/library/features/bee_portraits")
local catalog = {}
local function key(s) return (s:gsub("[^%w]",""):lower()) end
for _,entry in require("@s/utils/constants/priority_tokens").Choices do
	catalog[key(entry.Name)]=entry.Icon
end
for name,uri in Icons.Planters do catalog[key(name)]=uri end
for name,uri in Icons.Drives do catalog[key(name.." Drive")]=uri end

local cache = {}
local function texture(name)
	local id="item:"..name
	if cache[id] then return cache[id] end
	local source=RS:FindFirstChild("EggTypes")
	local function take(v)
		if typeof(v)=="Instance" then
			if v:IsA("Decal") then v=v.Texture
			elseif v:IsA("ImageLabel") then v=v.Image
			else return end
		end
		if type(v)=="number" then v=tostring(v) end
		if type(v)=="string" and v~="" then
			if v:match("^%d+$") then v="rbxassetid://"..v end
			if v:match("^rbxasset") or v:match("^https?://") then cache[id]=v end
		end
	end
	if source then
		take(source:FindFirstChild(name.."Icon"))
		if not cache[id] and source:IsA("ModuleScript") then
			pcall(function()
				local db=require(source)
				if db.Get then
					local def=db.Get(name)
					if def then take(def.Icon or def.Image or def.Texture) end
				end
			end)
		end
	end
	cache[id]=cache[id] or catalog[key(name)] or ""
	return cache[id]
end

local reasons={
	rare={"Редкий токен","Rare token"}, avoid={"Обход препятствия","Obstacle detour"}, forecast={"Прогноз появления","Predicted spawn"},
	bees={"Движение пчёл","Bee movement"},walk={"Обход поля","Field sweep"},
	link={"Сбор через Token Link","Token Link pickup"},morph={"Выбран Bear Morph","Bear Morph selected"},
	chain={"Несколько точек подряд","Multi-point path"},direct={"Одна цель","Single target"},
}
local function why(code)
	local row=reasons[code] or reasons.direct
	return T(row[1],row[2])
end
local function clock(stamp)
	return os.date("%H:%M:%S",stamp)
end

return function(ui,tab,kind)
	local inventory,hive,loot=kind=="Inventory",kind=="Hive",kind=="Loot History"
	local perf=kind=="Performance Inspector"
	local inspector=not (inventory or hive or loot or perf)
	local host=tab.Left.Frame
	local root=K.Box(host,"InsightPage",0,160)
	root.BackgroundTransparency=1
	local top=K.Box(root,"Summary",0,84,U.ObjectColor)
	U.AddBorder(top,U.Line).Transparency=0.36
	require("@s/library/features/liquid").Bind(top)
	local headline=K.Label(top,13,6,12,22,15,U.Ice)
	local subtitle=K.Label(top,13,30,12,19,12,U.Text)
	local detail=K.Label(top,13,52,12,22,12,U.Lilac)
	detail.TextTruncate=Enum.TextTruncate.None
	detail.TextWrapped=true
	local search=Instance.new("TextBox")
	search.Name="Filter"
	search.Size=UDim2.new(1,-118,0,30)
	search.Position=UDim2.fromOffset(0,93)
	search.BackgroundColor3=U.ObjectColor
	search.TextXAlignment=Enum.TextXAlignment.Left
	search.ClearTextOnFocus=false
	search.TextColor3=U.Text
	search.PlaceholderColor3=U.Muted
	search.Font=Enum.Font.BuilderSansMedium
	search.TextSize=13
	search.BorderSizePixel=0
	search.Text=""
	U.AddCorner(search,8)
	U.AddPadding(search,{Left=10,Right=8})
	require("@s/library/motion").Focus(search,search)
	search.Parent=root
	local page,alternate,chosen=1,false,nil
	local monitor=require("@s/features/ai/monitor")
	local draw
	local mode=K.Button(root,-110,94,110,"",function()
		alternate=not alternate
		page,chosen=1,nil
		draw()
	end)
	local reset
	if perf then
		reset=K.Button(top,-84,5,77,"",function() monitor.reset() page,chosen=1,nil draw() end)
		headline.Size=UDim2.new(1,-100,0,22)
	end
	local prev=K.Button(root,0,132,35,"‹",function() page-=1 draw() end)
	local nextButton=K.Button(root,-35,132,35,"›",function() page+=1 draw() end)
	local pageLabel=K.Label(root,39,132,39,28,12,U.Muted)
	pageLabel.TextXAlignment=Enum.TextXAlignment.Center
	local comb
	if hive then
		comb=require("@s/library/features/comb")(root,function(id)
			chosen=if chosen==id then nil else id
			draw()
		end,function() draw() end)
	end
	local pool={}
	local function card(i)
		if pool[i] then return pool[i] end
		local item={}
		local b=K.Button(root,0,0,100,"",function()
			chosen=if chosen==item.id then nil else item.id
			draw()
		end)
		b.BackgroundColor3=U.FolderColor
		local icon=Instance.new("ImageLabel")
		if hive then icon.Name="BeePortrait" end
		icon.Position=UDim2.fromOffset(10,11)
		icon.Size=UDim2.fromOffset(32,32)
		icon.BackgroundTransparency=1
		icon.ScaleType=Enum.ScaleType.Fit
		icon.Parent=b
		local fallback=K.Label(b,7,9,0,36,15,U.Lilac)
		fallback.Size=UDim2.fromOffset(38,36)
		fallback.TextXAlignment=Enum.TextXAlignment.Center
		if hive then
			item.portrait=Bee.Bind(icon)
			item.rim=Instance.new("UIStroke")
			item.rim.Name="GiftedRim"
			item.rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
			item.rim.Color=Color3.fromHex("FFDC32")
			item.rim.Thickness=2
			item.rim.Parent=b
		end
		local function loaded() fallback.Visible=not hive and (icon.Image=="" or not icon.IsLoaded) end
		icon:GetPropertyChangedSignal("IsLoaded"):Connect(loaded)
		item.button,item.icon,item.fallback,item.loaded=b,icon,fallback,loaded
		item.title=K.Label(b,50,5,8,21,13)
		item.body=K.Label(b,50,27,7,20,12,U.Ice)
		pool[i]=item
		return item
	end
	local function render()
		local width=K.Width(host)
		local extra=if width<395 then 37 else 12
		top.Size=UDim2.new(1,0,0,84+extra)
		detail.Size=UDim2.new(1,-25,0,22+extra)
		local bees,summary
		if comb then
			Bee.Scan()
			local data=Remotes.Cache()
			bees,summary=Data.Hive(data,alternate,Bee.Gifted)
			extra+=comb(bees,width,93+extra,chosen,data)
		end
		search.Position=UDim2.fromOffset(0,93+extra)
		mode.Position=UDim2.new(1,-110,0,94+extra)
		prev.Position=UDim2.fromOffset(0,132+extra)
		nextButton.Position=UDim2.new(1,-35,0,132+extra)
		pageLabel.Position=UDim2.fromOffset(39,132+extra)
		local cols=math.clamp(math.floor((width+7)/(if inventory then 177 elseif hive then 234 else 285)),1,4)
		local cell=math.floor((width-7*(cols-1))/cols)
		local limit=cols*6
		local rows={}
		local query=search.Text:lower()
		local function add(id,name,desc,icon,initial,full,color)
			if not (name.." "..desc.." "..full):lower():find(query,1,true) then return end
			table.insert(rows,{id=id,title=name,body=desc,icon=icon,initial=initial,full=full,color=color})
		end
		local info
		search.PlaceholderText=Prefs.Text("Search...")
		if inventory then
			local list=Data.Inventory(Remotes.Cache(),not alternate)
			headline.Text=T("В рюкзаке","Inventory").."   ·   "..#list
			subtitle.Text=T("Предметы, материалы и яйца","Items, materials and eggs")
			mode.Text=if alternate then "A – Z" else T("По количеству","Quantity")
			for _,r in list do
				add(r.key,r.name,"× "..Format(r.amount),nil,r.name:sub(1,1),r.name.."   × "..tostring(r.amount))
			end
		elseif hive then
			local list,total=bees,summary
			local avg=if total.levels>0 then string.format("%.1f",total.sum/total.levels) else "—"
			headline.Text=T("Пчёл","Bees").."  "..#list.."    ·    "..T("Видов","Types").."  "..#total.types.."    ·    Lv "..avg
			subtitle.Text="★ Gifted  "..total.gifted..(if total.unknown>0 then "   ? "..total.unknown else "").."    ·    "..T("С мутациями","Mutated").."  "..total.mutated
			mode.Text=if alternate then T("По виду","Species") else T("По ячейке","Cell")
			for _,c in list do
				local id=c.x..":"..c.y
				local g=if c.gifted then "★ Gifted" elseif c.gifted==nil then "—" else T("Обычная","Normal")
				local title="Lv "..tostring(c.level or "—").."   ·   "..id
				local desc=g..(if c.mutation~="" then "  ·  "..c.mutation else "")
				local full=c.name.." ×"..total.counts[c.key].."  ·  "..title.."  ·  "..desc
				add(id,title,desc,c.key,"",full,if c.gifted then Color3.fromHex("FFE29B") else nil)
			end
		elseif loot then
			local history,collected=Session.History()
			headline.Text=T("Подборов за сеанс","Session pickups").."   "..Format(collected)
			subtitle.Text=T("Последние 500 записей · время, поле и количество","Latest 500 entries · time, field and quantity")
			mode.Text=if alternate then T("Итоги","Totals") else T("Хронология","Timeline")
			if alternate then
				local kinds={}
				for name,n in Session.Stats.Loot or {} do table.insert(kinds,{name,n}) end
				table.sort(kinds,function(a,b) return if a[2]==b[2] then a[1]<b[1] else a[2]>b[2] end)
				for _,r in kinds do
					add(r[1],Prefs.Text(r[1]),"× "..Format(r[2]),catalog[key(r[1])],r[1]:sub(1,1),r[1].."  × "..r[2])
				end
			else
				for _,r in history do
					local desc=clock(r.time).."   ·   "..(r.field or "—")
					local title=Prefs.Text(r.name).."  ×"..r.count
					add(r,title,desc,r.icon,r.name:sub(1,1),title.."  ·  "..desc)
				end
			end
		elseif perf then
			reset.Text=T("Сброс","Reset")
			local stats=Session.Performance
			local memory="—"
			pcall(function() memory=math.round(game:GetService("Stats"):GetTotalMemoryUsageMb()).." MB" end)
			headline.Text=stats.FPS.." FPS    ·    "..(if stats.Ping then math.round(stats.Ping*1000).." ms" else "—")
			subtitle.Text=T("Игра ","Game ")..memory.."   ·   Lua "..string.format("%.1f MB",gcinfo()/1024)
			info=T("Время вызовов с ожиданием · память всего клиента","Elapsed time includes waits · client-wide memory")
			mode.Text=if alternate then T("По пику","Peak") else T("По времени","Total time")
			for _,r in monitor.snapshot(alternate) do
				local title=r.name.."  ×"..r.runs
				local desc=string.format("Σ %.2fs   ·   Ø %.2f ms   ·   ↑ %.2f ms",r.total,1000*r.total/r.runs,r.peak*1000)
				local full=title.."   ·   "..T("Ошибок ","Errors ")..r.errors.."   ·   "..desc
				add(r.name,title,desc,nil,if r.errors>0 then "!" else "ms",full,if r.errors>0 then Color3.fromHex("FF8589") else nil)
			end
		else
			local s=Session.Stats
			local now=os.clock()
			local pos=s.Route[1]
			local active=cfg.autofarm and pos and now-s.Updated<3
			local taskName=(State.Task2 or State.Task1 or {}).Name or "—"
			headline.Text=(if cfg.ai_enabled then cfg.ai_mode or "AI" else T("AI выключен","AI off")).."   ·   "..taskName
			subtitle.Text=if active then Prefs.Text(s.Kind).."  ·  "..why((s.Decisions or {})[1] and s.Decisions[1].reason) else Prefs.Text("Waiting for target")
			if active and State.Root then
				local gap=(pos-State.Root.Position).Magnitude
				subtitle.Text..=string.format("  ·  %.1f stud",gap)
				if s.TargetPos==pos and s.TargetEnd then
					local speed=State.Humanoid and State.Humanoid.WalkSpeed or 0
					if speed>0 then subtitle.Text..=string.format("  ·  ETA %.1fs",gap/speed) end
					subtitle.Text..=string.format("  ·  TTL %.1fs",math.max(0,s.TargetEnd-now))
				end
			end
			info=T("Подборы ","Pickups ")..s.Pickups.."/"..s.Attempts.."   ·   "..T("Обходы ","Detours ")..s.Detours.."   ·   "..(s.ActiveBoost or State.FieldName or cfg.field or "—")
			mode.Text=if alternate then T("Маршрут","Path") else T("Решения","Decisions")
			if alternate then
				if active then
					local last=State.Root and State.Root.Position
					for i,point in s.Route do
						local xyz=string.format("X %.0f   Y %.0f   Z %.0f",point.X,point.Y,point.Z)
						local name=(if i==1 then Prefs.Text(s.Kind) else T("Точка ","Point ")..i)..(if last then string.format(" · %.1f stud",(point-last).Magnitude) else "")
						add(point,name,xyz,if point==s.TargetPos then s.TargetIcon else nil,tostring(i),xyz)
						last=point
					end
				end
			else
				for i,d in s.Decisions or {} do
					local desc=why(d.reason).."  ·  "..d.steps.." "..T("точ.","pts")
					local title=Prefs.Text(d.kind).."  ·  "..math.floor(now-d.time)..T(" с назад","s ago")
					local summary=title.."  ·  "..desc
					if d.cost and d.bonus then
						summary..=string.format(T("  ·  Цена первого шага %.1f  ·  Бонус %+.1f","  ·  First step cost %.1f  ·  Bonus %+.1f"),d.cost,d.bonus)
					end
					add(d,title,desc,d.icon,tostring(i),summary)
				end
			end
		end
		local pages=math.max(1,math.ceil(#rows/limit))
		page=math.clamp(page,1,pages)
		local first=(page-1)*limit
		local n=math.min(limit,#rows-first)
		pageLabel.Text=if n==0 then T("Нет записей","No entries") else string.format("%d / %d    ·    %d",page,pages,#rows)
		prev.Interactable=page>1
		nextButton.Interactable=page<pages
		prev.TextTransparency=if page>1 then 0 else 0.6
		nextButton.TextTransparency=if page<pages then 0 else 0.6
		root.Size=UDim2.new(1,0,0,168+extra+math.ceil(n/cols)*61)
		for j,item in pool do item.button.Visible=j<=n end
		for i=1,n do
			local row=rows[first+i]
			local item=card(i)
			item.id=row.id
			item.button.Size=UDim2.fromOffset(cell,54)
			item.button.Position=UDim2.fromOffset((i-1)%cols*(cell+7),168+extra+math.floor((i-1)/cols)*61)
			item.button.BackgroundColor3=if chosen==row.id then U.ObjectLightColor else U.FolderColor
			if chosen==row.id then info=row.full end
			item.title.Text=row.title
			item.body.Text=row.body
			item.body.TextColor3=row.color or U.Ice
			if hive then
				item.rim.Enabled=row.color~=nil
				item.portrait(row.icon,row.id,row.color~=nil)
			else
				local src=if inventory then texture(row.id) else row.icon or ""
				if item.icon.Image~=src then item.icon.Image=src end
			end
			item.fallback.Text=row.initial
			item.loaded()
		end
		detail.Text=info or (if n>0 then T("Нажми на карточку для подробностей","Select a card for details") else "—")
	end
	draw=K.Bind(ui,tab.Left,render,if inspector then 0.28 else 1,kind)
	search:GetPropertyChangedSignal("Text"):Connect(function() page=1 chosen=nil draw() end)
end
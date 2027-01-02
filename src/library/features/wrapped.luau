local D=require("@s/library/features/wrapped_data")
local K=require("@s/library/features/panel_kit")
local T=K.T
local C=require("@s/core/config")
local P=require("@s/library/preferences")
local F=require("@s/utils/format")
local store=require("@s/core/storage").Folder
local player=require("@s/services").LocalPlayer
local State=require("@s/state")

return function(ui)
	local key="wrapped_"..player.UserId
	if type(P.Extra[key])~="table" then P.Extra[key]={} end
	local book=P.Extra[key]
	local active,card
	local honey=player.CoreStats.Honey
	local function status(msg)
		local fn=C.GetUpdateEvent("wrapped_status")
		if fn then fn(msg) end
	end
	local function close()
		if card then card:Destroy() card=nil end
	end
	local function show()
		local row=book.last
		if type(row)~="table" or type(row.records)~="table" or type(row.seconds)~="number"
			or type(row.honey)~="number" or type(row.tickets)~="number" then
			status(T("Завершите сессию фарма","Finish a farm session first"))
			return
		end
		close()
		local lines=D.lines(row,T,F.FormatNum)
		local time=F.FormatTime(row.seconds)
		card=K.Box(ui.Screen,"UniverseWrapped",0,418,Color3.fromHex("151A38"))
		card.Active=true
		card.AnchorPoint=Vector2.new(.5,.5)
		card.Position=UDim2.fromScale(.5,.5)
		card.Size=UDim2.fromOffset(440,418)
		card.ZIndex=200
		local scale=Instance.new("UIScale")
		scale.Parent=card
		local function fit()
			local size=ui.Screen.AbsoluteSize
			scale.Scale=math.clamp(math.min((size.X-16)/440,(size.Y-16)/418),0.1,1.25)
		end
		fit()
		local resize=ui.Screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		card.Destroying:Once(function() resize:Disconnect() end)
		local g=Instance.new("UIGradient")
		card.BackgroundColor3=Color3.new(1,1,1)
		g.Color=ColorSequence.new(Color3.fromHex("111937"),Color3.fromHex("332056"))
		g.Rotation=32
		g.Parent=card
		local function line(y,size,value,right,color)
			local l=K.Label(card,20,y,20,30,size,color or Color3.fromHex("E1E5FF"))
			l.ZIndex=201
			l.Text=value
			if right then l.TextXAlignment=Enum.TextXAlignment.Right end
			return l
		end
		line(10,12,"U N I V E R S E    /    "..time,false,Color3.fromHex("9FEAFF"))
		line(39,26,"Wrapped")
		for i,pair in lines do
			local y=48+i*39
			local l=line(y,13,pair[1])
			l.Size=UDim2.fromOffset(186,30)
			local value=line(y,if i==1 then 23 else 15,pair[2],true,if i==1 then Color3.fromHex("FFDC91") else nil)
			value.Position=UDim2.fromOffset(208,y)
			value.Size=UDim2.fromOffset(212,30)
		end
		local message=line(326,11,T("Рейтинг предметов Universe · с начала до остановки","Universe item ranking · from Start to Stop"))
		local export=K.Button(card,20,370,238,T("Сохранить карточку SVG","Export SVG card"),function()
			local file=store.."/Wrapped-"..os.date("%Y%m%d-%H%M%S")..".svg"
			local svg=D.svg(lines,time)
			local ok=pcall(function()
				if not isfolder(store) then makefolder(store) end
				writefile(file,svg)
				assert(readfile(file)==svg)
			end)
			if ok then message.Text=file
			elseif pcall(function() setclipboard(svg) end) then message.Text=T("Код SVG скопирован","SVG copied")
			else message.Text=T("Запись недоступна","Export unavailable") end
		end)
		export.ZIndex=202
		K.Button(card,270,370,150,T("Закрыть","Close"),close).ZIndex=202
	end
	local function sample()
		if active then D.sample(active,honey.Value) end
	end
	local function finish(popup)
		if not active then return end
		sample()
		D.finish(active,os.clock(),book)
		active=nil
		P.Save()
		status(T("Отчёт готов","Report ready"))
		if popup and C.State.wrapped_auto then show() end
	end
	local function toggle(on)
		if on and not active then
			close()
			active=D.start(os.clock(),honey.Value)
			status(T("Идёт запись сессии","Recording session"))
		elseif not on then finish(true) end
	end
	State.WrappedPickup=function(t) if active then D.pick(active,t) end end
	C.OnChange("wrapped_open",show)
	local sub=C.Subscribe("autofarm",toggle)
	local connection=honey:GetPropertyChangedSignal("Value"):Connect(sample)
	ui.Screen.Destroying:Once(function()
		sub()
		connection:Disconnect()
		State.WrappedPickup=nil
		finish(false)
	end)
	toggle(C.State.autofarm)
	return book
end

local K=require("@s/library/features/panel_kit")
local U=require("@s/library/utils")
local cfg=require("@s/core/config").State
local Motion=require("@s/library/motion")
local Analytics=require("@s/features/ai/analytics")
local analyze=require("@s/features/ai/hive_advice")
local T=K.T
local gold=Color3.fromHex("FFE29B")
local goals={"Auto","Mixed Hive","Blue Hive","Red Hive","White Hive"}
local function short(cell)
	return cell.name.." ["..cell.x..","..cell.y.."]"
end
local function hex(parent,scale)
	local parts={}
	for i=0,2 do
		local piece=Instance.new("Frame")
		if scale==1 then piece.Name="GiftedRim" end
		piece.AnchorPoint=Vector2.new(.5,.5)
		piece.Position=UDim2.fromScale(.5,.5)
		piece.Size=UDim2.fromScale(.86*scale,.5*scale)
		piece.Rotation=30+i*60
		piece.BorderSizePixel=0
		piece.Interactable=false
		piece.Parent=parent
		table.insert(parts,piece)
	end
	return parts
end
local makeCombos=require("@s/library/features/combo_panel")
local Bee=require("@s/library/features/bee_portraits")
return function(root,selectCell,redraw)
	local board=K.Box(root,"Honeycomb",0,200,U.FolderColor)
	U.AddBorder(board,U.Line).Transparency=.45
	require("@s/library/features/liquid").Bind(board)
	local combos=makeCombos(board,redraw)
	local goal,collapsed=1,false
	local heading=K.Label(board,11,6,108,27,13,U.Ice)
	local toggle=K.Button(board,-95,6,86,"",function() collapsed=not collapsed redraw() end)
	local side=K.Box(board,"Analyzer",0,169)
	side.BackgroundTransparency=1
	local title=K.Label(side,0,0,0,23,14,U.Lilac)
	local preset=K.Button(side,0,26,170,"",function() goal=goal%#goals+1 redraw() end)
	local bars=K.Label(side,0,57,0,21,12,U.Ice)
	local tip=K.Label(side,0,81,0,84,12,U.Text)
	tip.TextTruncate=Enum.TextTruncate.None
	tip.TextWrapped=true
	tip.TextYAlignment=Enum.TextYAlignment.Top
	local focus=K.Label(board,12,0,12,42,12,gold)
	focus.TextWrapped=true
	focus.TextTruncate=Enum.TextTruncate.None
	local pool={}
	local function create(id)
		local b=Instance.new("TextButton")
		b.Name="Cell"..id
		b.BackgroundTransparency=1
		b.AutoButtonColor=false
		b.Text=""
		b.Parent=board
		b.AnchorPoint=Vector2.new(.5,.5)
		local scale=Instance.new("UIScale")
		scale.Parent=b
		local outline=hex(b,1)
		for _,p in outline do
			p.BackgroundColor3=Color3.fromHex("FFDC32")
		end
		local pieces=hex(b,.88)
		local photo=Instance.new("ImageLabel")
		photo.Name="BeePortrait"
		photo.BackgroundTransparency=1
		photo.Position=UDim2.fromScale(.10,.04)
		photo.Size=UDim2.fromScale(.80,.72)
		photo.ScaleType=Enum.ScaleType.Fit
		photo.Parent=b
		local portrait=Bee.Bind(photo)
		local badge=K.Label(b,0,0,0,0,11,gold)
		badge.Position=UDim2.fromScale(0,.62)
		badge.Size=UDim2.fromScale(1,.32)
		badge.TextXAlignment=Enum.TextXAlignment.Center
		local slot={button=b,portrait=portrait,badge=badge,outline=outline,pieces=pieces}
		local function animate(target)
			if not Motion.Enabled() or cfg.perf_light or cfg.perf_slow or cfg.perf_mode=="Ultra Low" then
				scale.Scale=target
			else Motion.Play(scale,Motion.Enter,{Scale=target}) end
		end
		b.MouseEnter:Connect(function() animate(1.09) end)
		b.MouseLeave:Connect(function() animate(if slot.on then 1.05 else 1) end)
		b.Activated:Connect(function() selectCell(id) end)
		slot.animate=animate
		slot.scale=scale
		pool[id]=slot
		return slot
	end
	return function(list,width,y,chosen,data)
		local analysis=analyze(list,Analytics,goals[goal])
		board.Position=UDim2.fromOffset(0,y)
		heading.Text=analysis.mode or T("Ждём данные улья","Waiting for hive")
		toggle.Text=if collapsed then T("Показать","Expand") else T("Свернуть","Collapse")
		side.Visible=not collapsed
		focus.Visible=not collapsed
		local pad,marks=combos(list,data,width,collapsed)
		local rows,cols=1,5
		local seen={}
		for _,c in list do
			rows=math.max(rows,c.y)
			cols=math.max(cols,c.x)
			seen[c.x..":"..c.y]=true
		end
		for id,s in pool do s.button.Visible=not collapsed and seen[id]==true end
		if collapsed then board.Size=UDim2.new(1,0,0,40) return 48 end
		local wide=width>=475
		local area=if wide then math.min(309,math.floor(width*.53)) else width
		local d=math.max(1,math.min(56,math.floor((area-18)/(1+(cols-1)*.86))))
		local gridH=math.ceil(d*(1+(rows-.5)*.94))
		local left=math.floor((area-d*(1+(cols-1)*.86))/2)
		local sw=if wide then width-area-12 else width-24
		local offset=pad+(if wide then 43 else 53+gridH)
		side.Position=UDim2.fromOffset(if wide then area else 12,offset)
		side.Size=UDim2.fromOffset(sw,169)
		preset.Size=UDim2.new(1,0,0,28)
		title.Text=T("Анализ улья","Hive Analyzer")
		preset.Text=T("Цель  ·  ","Goal  ·  ")..(if goal==1 then "Auto" else analysis.goal).."  ›"
		local n=analysis.counts
		bars.Text=string.format(T("Син. %d   Кр. %d   Бел. %d   +%d","Blue %d   Red %d   White %d   +%d"),n.Blue,n.Red,n.White,n.Other)
		local a=analysis.candidate
		local advice=if not analysis.mode then "—"
			elseif a then T("Вариант замены дубля","Consider replacing duplicate").."\n"..short(a).." → "..analysis.missing
			elseif analysis.missing then T("В новую ячейку","Next free slot").." · "..analysis.missing
			else T("Основные виды на месте","Core species present")
		if analysis.train then advice..="\n"..T("Поднять уровень","Level up").." · "..short(analysis.train) end
		tip.Text=advice
		local bottom=math.max(pad+43+gridH,offset+169)
		focus.Position=UDim2.fromOffset(12,bottom)
		focus.Text=T("Нажми на соту, чтобы увидеть пчелу","Tap a cell to inspect its bee")
		for _,c in list do
			local id=c.x..":"..c.y
			local slot=pool[id] or create(id)
			local on=id==chosen
			local b=slot.button
			local x=left+(c.x-1)*d*.86
			local yy=pad+41+(rows-c.y+c.x%2*.5)*d*.94
			b.Visible=true
			b.Position=UDim2.fromOffset(math.round(x+d*.5),math.round(yy+d*.5))
			b.Size=UDim2.fromOffset(d,d)
			local color=if marks[id]==true then Color3.fromHex("146453") elseif marks[id]==false then Color3.fromHex("944824") elseif on then Color3.fromHex("6265AA") elseif c.gifted then Color3.fromHex("735431") elseif c.mutation~="" then Color3.fromHex("473967") else Color3.fromHex("233855")
			for _,p in slot.pieces do p.BackgroundColor3=color end
			for _,p in slot.outline do p.Visible=c.gifted==true end
			slot.portrait(c.key,id,c.gifted)
			if slot.key~=c.key then
				slot.key=c.key
				slot.scale.Scale=.76
				slot.on=nil
			end
			if slot.on~=on then slot.on=on slot.animate(if on then 1.05 else 1) end
			slot.badge.Text=(if c.gifted then "★" else "")..tostring(c.level or "—")
			if on then
				focus.Text=short(c).."  ·  Lv "..tostring(c.level or "—")..(if c.gifted then "  ★ Gifted" else "")
					..(if c.mutation~="" then "  ·  "..c.mutation else "")
			end
		end
		board.Size=UDim2.new(1,0,0,bottom+47)
		return bottom+55
	end
end

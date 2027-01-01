local K=require("@s/library/features/panel_kit")
local U=require("@s/library/utils")
local Services=require("@s/services")
local reference=require("@s/library/features/combo_data")
local match=require("@s/library/features/combo_match")
local T=K.T

local function snapshot(api,data,list)
	local state=data and data.HiveCombos or {}
	local catalog,names=table.clone(reference),{}
	for i,d in reference do names[d.Name]=i end
	local stamp={}
	if api then
		table.insert(stamp,tostring(api.GetListVersion()))
		for _,d in api.GetAll() do
			if not d.Hidden and d.Slots and d.Slots[1] and d.Slots[1][3] and d.Index and d.Name then
				catalog[d.Index]=d
				names[d.Name]=d.Index
			end
		end
	end
	local current=state.Active
	if api then
		local player=Services.LocalPlayer
		local ref=player:FindFirstChild("Honeycomb")
		local hive=ref and ref.Value
		local raw=hive and hive:GetAttribute("HiveCombos")
		if raw then
			local ok,user,rows=pcall(api.DecodeShown,raw)
			if ok and user==player.UserId and type(rows)=="table" then current=rows end
		end
	end
	local active,known={},{}
	for _,name in state.Discovered or {} do
		local index=names[name]
		if index then known[index]=true table.insert(stamp,"K"..index) end
	end
	for _,row in current or {} do
		local index=type(row)=="table" and names[row.Name]
		if index then
			active[index]=row
			table.insert(stamp,"A"..index.."@"..tostring(row.X)..","..tostring(row.Y))
		end
	end
	for _,c in list do
		table.insert(stamp,c.x..":"..c.y..c.key..tostring(c.gifted)..tostring(c.level)..c.mutation)
	end
	return table.concat(stamp,"|"),catalog,active,known
end

return function(board,redraw)
	local box=K.Box(board,"HiveCombos",39,38,U.ObjectColor)
	local open,mode,page=false,1,1
	local toggle=K.Button(box,6,5,100,"",function() open=not open redraw() end)
	toggle.Size=UDim2.new(1,-12,0,28)
	local search=Instance.new("TextBox")
	search.Name="ComboSearch"
	search.Position=UDim2.fromOffset(6,39)
	search.Size=UDim2.new(1,-117,0,28)
	search.BackgroundColor3=U.ObjectLightColor
	search.TextColor3=U.Text
	search.PlaceholderColor3=U.Muted
	search.Font=Enum.Font.BuilderSansMedium
	search.TextSize=12
	search.Text=""
	search.ClearTextOnFocus=false
	search.BorderSizePixel=0
	U.AddCorner(search,8)
	search.Parent=box
	search:GetPropertyChangedSignal("Text"):Connect(function() page=1 redraw() end)
	local filter=K.Button(box,-105,39,99,"",function() mode=mode%4+1 page=1 redraw() end)
	local prev=K.Button(box,6,73,30,"‹",function() page-=1 redraw() end)
	local nextButton=K.Button(box,-36,73,30,"›",function() page+=1 redraw() end)
	local title=K.Label(box,39,70,39,34,13,U.Ice)
	title.TextXAlignment=Enum.TextXAlignment.Center
	title.TextWrapped=true
	local status=K.Label(box,9,105,9,20,12,U.Lilac)
	status.TextWrapped=true
	local lines={}
	for i=1,6 do lines[i]=K.Label(box,9,0,0,20,12,U.Text) end
	local api,stamp,results
	local function read(list,data)
		if not api and Services.ReplicatedStorage then
			local module=Services.ReplicatedStorage:FindFirstChild("HiveCombos")
			if module then
				local ok,value=pcall(require,module)
				if ok then api=value end
			end
		end
		local ok,key,catalog,active,known=pcall(snapshot,api,data,list)
		if not ok then key,catalog,active,known=snapshot(nil,nil,list) end
		if stamp~=key then
			results=match(catalog,list,active,known)
			stamp=key
		end
	end
	return function(list,data,width,collapsed)
		box.Visible=not collapsed
		if collapsed then return 0,{} end
		read(list,data)
		local query=search.Text:lower():match("^%s*(.-)%s*$")
		local shown={}
		local total=0
		for _,r in results do
			if r.active then total+=1 end
			if mode==2 and not r.active or mode==3 and r.missing~=1 or mode==4 and r.known then continue end
			if query~="" and not r.def.Name:lower():find(query,1,true) and query~=tostring(r.index) then continue end
			table.insert(shown,r)
		end
		toggle.Text=T("Комбо улья","Hive Combos").."  ·  "..total..T(" активно"," active")..(if open then "  −" else "  +")
		for _,obj in {search,filter,prev,nextButton,title} do obj.Visible=open end
		for _,line in lines do line.Visible=false end
		local h=38
		local marks={}
		status.Visible=open and #shown>0
		if open then
			search.PlaceholderText=T("Название / №","Name / #")
			filter.Text=({T("Все","All"),T("Активные","Active"),T("Не хватает 1","One away"),T("Не открыты","Undiscovered")})[mode]
			page=(page-1)%math.max(1,#shown)+1
			local r=shown[page]
			h=108
			title.Text=T("Ничего не найдено","No matches")
			if r then
				local def=r.def
				marks=r.marks
				title.Text=page.."/"..#shown.."  ·  "..(def.PlainName or def.Name)
				local label=if r.active then T("Активно","Active") elseif r.missing==0 then T("Совпадает","Matches")
					elseif r.known then T("Открыто","Discovered") else T("План","Plan")
				status.Text=label.."  ·  "..r.count.."/"..#def.Slots.."  ·  Lv "..def.Level
				local cols=if width>=440 then 2 else 1
				local w=math.floor((width-18)/cols)
				h=127
				if def.Mutation then
					status.Text..="\n"..def.Mutation
					h+=20
				end
				status.Size=UDim2.new(1,-18,0,h-107)
				for i,s in def.Slots do
					local pos=r.offsets[i]
					local line=lines[i]
					line.Visible=true
					line.Size=UDim2.fromOffset(w,20)
					line.Position=UDim2.fromOffset(9+(i-1)%cols*w,h+math.floor((i-1)/cols)*20)
					line.TextColor3=if marks[pos] then Color3.fromHex("73E5BF") else Color3.fromHex("FFC78B")
					line.Text=(if marks[pos] then "✓ " else "→ ").."["..pos.."]  "..(if s.Gifted then "★ " else "")..s[3]
				end
				h+=math.ceil(#def.Slots/cols)*20+6
			end
		end
		box.Size=UDim2.new(1,0,0,h)
		return h+6,marks
	end
end

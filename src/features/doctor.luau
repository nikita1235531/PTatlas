local D={}
local pairsToCheck={
	{"puffs_min_lvl","puffs_max_lvl","Puffshroom"},
	{"windy_min","windy_max","Windy Bee"},
	{"vicious_min","vicious_max","Vicious Bee"},
}
function D.scan(C,values,T)
	local messages,fixes={},{}
	local function issue(id,why,value)
		table.insert(messages,id.." · "..why)
		fixes[id]=value
	end
	for id,default in C.Defaults do
		local value=values[id]
		local slider=C.Sliders[id]
		if type(value)~=type(default) or type(value)=="number" and not (math.abs(value)<math.huge) then
			issue(id,T("Неверный тип или число","Invalid type or number"),default)
		elseif type(value)=="table" then
			local clean,bad={},false
			for k,v in value do
				if type(k)=="string" and v==true then clean[k]=true
				elseif type(k)~="string" or v~=false then bad=true end
			end
			if bad then issue(id,T("Повреждён список","Invalid selection list"),clean) end
		elseif slider and (value<slider.Min or value>slider.Max) then
			issue(id,T("За пределами шкалы","Out of range"),math.clamp(value,slider.Min,slider.Max))
		elseif C.Choices[id] and not C.Choices[id][value] then
			issue(id,T("Нет такого варианта","Unknown option"),default)
		elseif (id=="color" or id:match("^paint_") and type(default)=="string" and default:sub(1,1)=="#" or table.find({"studio_canvas","studio_surface","studio_text","studio_accent"},id))
			and not value:match("^#?%x%x%x%x%x%x$") then
			issue(id,T("Неверный цвет","Invalid color"),default)
		end
	end
	for _,p in pairsToCheck do
		local a,b=p[1],p[2]
		local lo,hi=fixes[a] or values[a],fixes[b] or values[b]
		if type(lo)=="number" and type(hi)=="number" and lo>hi then
			table.insert(messages,p[3]..T(" · минимум выше максимума"," · minimum exceeds maximum"))
			fixes[a],fixes[b]=hi,lo
		end
	end
	if values.convert_instant==true and type(values.convert_allowed_instants)=="table" and not next(values.convert_allowed_instants) then
		issue("convert_instant",T("Не выбраны предметы","No items selected"),false)
	end
	if values.quest_planters==true and type(values.quest_allowed_planters)=="table" and not next(values.quest_allowed_planters) then
		issue("quest_planters",T("Нет разрешённых плантеров","No allowed planters"),false)
	end
	table.sort(messages)
	return messages,fixes
end
function D.explain(line,T)
	local s=line:lower()
	if s:find("timeout") or s:find("network") or s:find("teleport") or s:find("http") then
		return T("Ошибка соединения. Проверьте сеть и доступность сервиса.","Connection failure. Check the network and service.")
	elseif s:find("config") or s:find("writefile") or s:find("json") then
		return T("Проблема профиля. Проверьте файл и права записи.","Profile error. Check the file and write permissions.")
	elseif s:find("planter") then
		return T("Сбой плантеров. Проверьте загрузку поля и настройки сбора.","Planter error. Check field loading and harvest settings.")
	elseif s:find("nil") then
		return T("Данные недоступны. Дождитесь загрузки и повторите.","Missing data. Wait for loading and retry.")
	end
	return T("Задача прервана. Подробности в журнале ошибок.","Task interrupted. See the error log for details.")
end
return D

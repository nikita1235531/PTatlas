-- Only defaults backed by UI controls are portable. Free text, destinations,
-- device identifiers and session actions never cross the device boundary.
local function clean(values,defaults,choices,fields)
	local result={}
	for id,value in values do
		local kind=type(value)
		if type(defaults[id])~=kind or id=="autofarm" or id=="follow" then continue end
		if id:find("discord") or id:find("webhook") or id:find("license") or id:find("url")
			or id:find("secret") or id:find("address") or id:find("password") or id:find("discard") then continue end
		if kind=="boolean" or kind=="number" and math.abs(value)<math.huge then
			result[id]=value
		elseif kind=="string" and #value<=8192 and not value:find("://",1,true) then
			if choices[id] and choices[id][value] or fields[value] or id=="color" and value:match("^#%x%x%x%x%x%x$")
				or (id=="farm_order" or id=="token_order") and value:match("^[%w |_%-%.'()]+$") then
				result[id]=value
			end
		elseif kind=="table" then
			local flags={}
			for k,enabled in value do
				if type(k)=="string" and #k<=128 and not k:find("://",1,true) and enabled==true then flags[k]=true end
			end
			if next(flags) then result[id]=flags end
		end
	end
	return result
end

local function register(refresh)
	local Config=require("@s/core/config")
	local State=require("@s/state")
	local Http=require("@s/services").HttpService
	local fields=require("@s/movement/field").FieldNames
	local path=require("@s/core/storage").Folder
	local T=require("@s/library/features/panel_kit").T
	local code,revision,busy
	local function status(text,fail)
		local show=Config.GetUpdateEvent("cloud_status")
		if show then show(text) end
		if State.Notify then State.Notify("Cloud Configs",text,{Type=if fail then "error" else "success"}) end
	end
	local function portable(data)
		local filtered=clean(data,Config.Defaults,Config.Choices,fields)
		-- An empty Luau table otherwise serializes as an array.
		filtered._schema=1
		return filtered
	end
	local function copy()
		if not code then return status(T("Сначала подключи профиль","Connect a profile first"),true) end
		if not pcall(setclipboard,code) then return status(T("Буфер обмена недоступен","Clipboard unavailable"),true) end
		status(T("Личный код скопирован","Private code copied").." · v"..revision)
	end
	local function run(op,input)
		local key=if op=="read" and input then input:lower():match("^%s*([a-f0-9]+)%s*$") else code
		local headers={["Content-Type"]="application/json"}
		local payload={op=op}
		if op~="create" then
			if not key or #key~=32 then return status(T("Нужен личный код из 32 символов","Enter a 32-character private code"),true) end
			headers.Authorization="Bearer "..key
			payload.revision=revision
		end
		if op=="create" or op=="write" then
			payload.data=portable(Http:JSONDecode(Config.Export()))
		end
		local send=request or http_request
		local res=send({Url="https://universe-profile-sync.nikita-ivonenko2011.workers.dev/profile",
			Method="POST",Headers=headers,Body=Http:JSONEncode(payload)})
		if res.StatusCode==409 then return status(T("Есть новая версия. Сначала скачай её","New version available. Download first"),true) end
		if res.StatusCode==404 then return status(T("Профиль не найден или истёк","Missing or expired profile"),true) end
		if res.StatusCode~=200 then return status("Cloud HTTP "..tostring(res.StatusCode),true) end
		local row=Http:JSONDecode(res.Body)
		if op=="delete" then
			assert(row.deleted)
			code,revision=nil,nil
			return status(T("Облачная копия удалена","Cloud copy deleted"))
		end
		assert(type(row.revision)=="number")
		if op=="read" then
			assert(row.data._schema==1)
			local data=portable(row.data)
			data._schema=nil
			local name="Cloud-v"..row.revision
			local n=1
			while isfile(path.."/"..name..".json") or name==State.ActiveConfig do
				n+=1
				name="Cloud-v"..row.revision.."-"..n
			end
			local ok=Config.WriteConfig(name,if next(data) then Http:JSONEncode(data) else "{}")
			if not ok then return status(T("Ошибка сохранения","Could not save local copy"),true) end
			code,revision=key,row.revision
			State.SelectedConfig=name
			refresh()
			return status(T("Скачано. Нажми «Загрузить»","Downloaded. Press Load config").." · "..name)
		elseif op=="create" then
			assert(type(row.code)=="string" and #row.code==32)
			code,revision=row.code,row.revision
			return copy()
		end
		revision=row.revision
		status(T("Обновлено","Updated").." · v"..revision)
	end
	local function bind(id,op)
		Config.OnChange(id,function(value)
			if id=="cloud_join" and (type(value)~="string" or value:match("^%s*$")) then return end
			if busy then return status(T("Дождись завершения запроса","Request in progress"),true) end
			if id=="cloud_join" then code,revision=nil,nil end
			if op=="create" and type(setclipboard)~="function" then return status(T("Буфер обмена недоступен","Clipboard unavailable"),true) end
			busy=true
			task.spawn(function()
				local ok=pcall(run,op,if id=="cloud_join" then value else nil)
				busy=false
				if not ok then status(T("Ошибка запроса или сохранения","Request or save failed"),true) end
			end)
		end)
	end
	bind("cloud_join","read")
	for _,op in {"create","read","write","delete"} do bind("cloud_"..op,op) end
	Config.OnChange("cloud_copy",copy)
end
return {Clean=clean,Register=register}

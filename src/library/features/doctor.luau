local C=require("@s/core/config")
local D=require("@s/features/doctor")
local State=require("@s/state")
local Log=require("@s/core/diagnostics")
local T=require("@s/library/features/panel_kit").T
local Services=require("@s/services")
local Http=Services.HttpService
local base=require("@s/core/storage").Folder
local folder=base.."/doctor"
local user=tostring(Services.LocalPlayer.UserId)
local function path(suffix)
	return folder.."/"..user.."_"..State.ActiveConfig:gsub("[^%w%-]",function(ch) return string.format("_%02X",ch:byte()) end)..suffix..".json"
end
local function output(id,text)
	local fn=C.GetUpdateEvent("doctor_"..id)
	if fn then fn(text) end
end
local function scan()
	local errors,fix=D.scan(C,C.Values,T)
	local text=if #errors==0 then T("Проверка пройдена","No issues found") else table.concat(errors,"\n")
	local ok=pcall(function() Http:JSONDecode(C.Export()) end)
	local diskOk=pcall(function()
		local file=base.."/"..State.ActiveConfig..".json"
		if not isfile(file) then return end
		local raw=readfile(file)
		assert(raw:match("^%s*{"))
		local decoded=Http:JSONDecode(raw)
		assert(type(decoded)=="table")
		local full=table.clone(C.Defaults)
		for id,value in decoded do full[id]=value end
		assert(#D.scan(C,full,T)==0)
	end)
	if not diskOk then text=T("Файл профиля повреждён или недоступен","Profile file invalid or unreadable")..(if #errors==0 then "" else "\n"..text) end
	if not ok then text=T("Не удалось сериализовать настройки","Cannot serialize settings")..(if #errors==0 then "" else "\n"..text) end
	output("result",text)
	local rows={}
	for i=1,8 do
		local line=Log.Line(i)
		if line=="" then break end
		table.insert(rows,(line:match("^(.-) ×") or line:sub(1,8)).." · "..D.explain(line,T))
	end
	output("errors",if #rows>0 then table.concat(rows,"\n") else T("Сбоев не зарегистрировано","No failures recorded"))
	return ok and diskOk and #errors==0,fix
end
local function snapshot(suffix)
	if not isfolder(base) then makefolder(base) end
	if not isfolder(folder) then makefolder(folder) end
	local data=Http:JSONDecode(C.Export())
	data.autofarm=false
	local encoded=Http:JSONEncode({version=1,profile=State.ActiveConfig,user=user,settings=data})
	local file=path(suffix)
	writefile(file,encoded)
	assert(readfile(file)==encoded)
end
local function restore(suffix)
	local data=Http:JSONDecode(readfile(path(suffix)))
	assert(data.version==1 and data.profile==State.ActiveConfig and data.user==user and type(data.settings)=="table")
	local full=table.clone(C.Defaults)
	for id,v in data.settings do full[id]=v end
	assert(data.settings.autofarm==false and #D.scan(C,full,T)==0)
	data.settings.autofarm=false
	local raw=Http:JSONEncode(data.settings)
	if suffix=="_good" then snapshot("_undo") end
	assert(require("@s/utils/config").ImportJSON(raw))
end
return function(ui)
	local function action(id,f)
		C.OnChange("doctor_"..id,function()
			if State.Night or C.State.autofarm then
				output("status",T("Сначала остановите фарм и ночной режим","Stop farm and night mode first"))
				return
			end
			local ok,result=pcall(f)
			output("status",if ok then result else T("Операция не выполнена. Проверьте копию и доступ к файлам.","Operation failed. Check backup and file access."))
			scan()
		end)
	end
	C.OnChange("doctor_scan",function() scan() end)
	action("fix",function()
		local _,fix=scan()
		for id,value in fix do C.Set(id,value) end
		assert(C.SaveConfig(true,true))
		return T("Исправления применены","Repairs applied")
	end)
	action("save",function()
		if not scan() then return T("Сначала исправьте ошибки","Resolve issues first") end
		snapshot("_good")
		return T("Копия сохранена локально","Backup saved locally")
	end)
	action("restore",function() restore("_good") return T("Профиль восстановлен","Profile restored") end)
	action("undo",function() restore("_undo") return T("Восстановление отменено","Restore undone") end)
	local started,count,profile
	local function begin(on)
		started=if on then os.clock() else nil
		count,profile=Log.Count(),State.ActiveConfig
	end
	begin(C.State.autofarm)
	ui.Screen.Destroying:Once(C.Subscribe("autofarm",function(on)
		if not on and started and os.clock()-started>=60 and not State.Night and Log.Count()==count and profile==State.ActiveConfig then
			task.defer(function()
				if not ui.Screen.Parent or profile~=State.ActiveConfig or C.State.autofarm or State.Night then return end
				if scan() then
					local ok=pcall(snapshot,"_good")
					output("status",if ok then T("Рабочий профиль сохранён","Working profile saved") else T("Копия не записана","Backup failed"))
				end
			end)
		end
		begin(on)
	end))
	scan()
end

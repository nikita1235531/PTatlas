local C=require("@s/core/config")
local D=require("@s/library/features/palette_data")
local P=require("@s/library/preferences")
local T=require("@s/library/features/panel_kit").T
local cfg=C.Values
return function(ui)
	local key="palettes_"..require("@s/services").LocalPlayer.UserId
	local slots=P.Extra[key]
	if type(slots)~="table" then slots={} P.Extra[key]=slots end
	local function show(id,text)
		local fn=C.GetUpdateEvent("studio_"..id)
		if fn then fn(text) end
	end
	local function display()
		local contrast=D.contrast(cfg.studio_text,cfg.studio_surface)
		show("contrast",string.format("%s   %.2f : 1   %s",T("Контраст","Contrast"),contrast,if contrast>=4.5 then "✓" else T("Низкий","Low")))
		local list={}
		for i=1,6 do
			local slot=slots[tostring(i)]
			local name=if type(slot)=="table" then slot.name else nil
			table.insert(list,(if cfg.paint_slot==i then "› " else "  ")..i.."   "..(name or "—"))
		end
		show("presets",table.concat(list,"\n"))
	end
	local busy=false
	local undo,redo={},{}
	local function snapshot()
		return {data=D.encode(cfg),theme=cfg.theme,field=cfg.theme_field,color=cfg.color,advanced=cfg.paint_enabled}
	end
	local previous=snapshot()
	for _,key in {"theme","theme_field","color","paint_enabled"} do
		ui.Screen.Destroying:Once(C.Subscribe(key,function()
			if not busy then previous=snapshot() end
		end))
	end
	local lastKey,lastTime=nil,0
	local function remember(id)
		if id~=lastKey or os.clock()-lastTime>.5 or not id then
			table.insert(undo,previous)
			if #undo>30 then table.remove(undo,1) end
		end
		lastKey,lastTime=id,os.clock()
		table.clear(redo)
	end
	local function apply(data,restoring)
		busy=true
		for k,v in data do C.Set(k,v) end
		C.Set("paint_enabled",if restoring then restoring.advanced else true)
		C.Set("theme_field",if restoring then restoring.field else false)
		C.Set("color",if restoring then restoring.color else cfg.studio_accent)
		C.Set("theme",if restoring then restoring.theme else "Custom")
		busy=false
		previous=snapshot()
		display()
	end
	local function edit(k)
		C.OnChange(k,function(_,_,loaded)
			if busy then return end
			if loaded then table.clear(undo) table.clear(redo) previous=snapshot() display() return end
			remember(k)
			if cfg.paint_live then apply({}) else previous=snapshot() display() end
		end)
	end
	for _,k in D.colors do edit(k) end
	for _,p in D.numbers do edit(p[1]) end
	local function step(from,to)
		local old=table.remove(from)
		if not old then return end
		table.insert(to,snapshot())
		lastKey=nil
		apply(D.decode(old.data,C.Defaults),old)
	end
	local function loadCode(code)
		local data=D.decode(code,C.Defaults)
		if not data then show("theme",T("Неверный код темы","Invalid theme code")) return end
		remember()
		apply(data)
		show("theme",T("Тема применена","Theme applied"))
	end
	C.OnChange("paint_live",function(on,_,loaded) if on and not loaded then remember() apply({}) end end)
	C.OnChange("paint_undo",function() step(undo,redo) end)
	C.OnChange("paint_redo",function() step(redo,undo) end)
	C.OnChange("paint_default",function() loadCode(D.encode(C.Defaults)) end)
	C.OnChange("paint_slot",display)
	C.OnChange("paint_save",function()
		local name=cfg.paint_name:gsub("%c"," "):match("^%s*(.-)%s*$")
		if name=="" then name="Theme "..cfg.paint_slot end
		if not utf8.len(name) or utf8.len(name)>26 then show("presets",T("До 26 символов","Up to 26 characters")) return end
		slots[tostring(cfg.paint_slot)]={name=name,code=D.encode(cfg)}
		P.Save()
		display()
	end)
	C.OnChange("paint_load",function()
		local slot=slots[tostring(cfg.paint_slot)]
		if type(slot)~="table" then show("presets",T("Ячейка пуста","Empty slot")) return end
		loadCode(slot.code)
		C.Set("paint_name",slot.name)
	end)
	C.OnChange("paint_contrast",function()
		local bg=cfg.studio_surface
		local best=if D.contrast("#FFFFFF",bg)>D.contrast("#000000",bg) then "#FFFFFF" else "#000000"
		remember()
		apply({studio_text=best,paint_muted=best})
	end)
	C.OnChange("paint_shuffle",function()
		local h=math.random()
		local function rgb(offset,s,v) return "#"..Color3.fromHSV((h+offset)%1,s,v):ToHex() end
		remember()
		apply({studio_canvas=rgb(0,.62,.11),studio_surface=rgb(0,.52,.19),studio_accent=rgb(.08,.58,.96),
			studio_text="#FAFCFF",paint_control=rgb(0,.38,.28),paint_button=rgb(.02,.46,.39),
			paint_hover=rgb(.04,.44,.55),paint_icons=rgb(.12,.42,1),paint_gradient1=rgb(0,.69,.22),
			paint_gradient2=rgb(.12,.61,.54),paint_outline=rgb(.04,.48,.56),paint_muted=rgb(0,.18,.84)})
	end)
	C.OnChange("studio_apply",function() remember() apply({}) end)
	C.OnChange("studio_import",function() loadCode(cfg.studio_code) end)
	C.OnChange("studio_copy",function()
		local ok=pcall(function() setclipboard(D.encode(cfg)) end)
		show("theme",if ok then T("Код UNI2 скопирован","UNI2 code copied") else T("Буфер недоступен","Clipboard unavailable"))
	end)
	display()
end

local fs=require("@lune/fs")
local r=require("@lune/roblox")
local D=require("../../src/library/features/palette_data")
local defaults={paint_name="",paint_slot=1,theme="Blue",theme_field=true,color="#FFFFFF",paint_live=true,paint_enabled=false}
for _,id in D.colors do defaults[id]="#1188AA" end
for _,n in D.numbers do defaults[n[1]]=n[3] end
assert(D.contrast("#FFFFFF","#000000")==21)
local code=D.encode(defaults)
assert(D.encode(D.decode(code,defaults))==code)
assert(not D.decode(code.."-00",defaults))
assert(not D.decode(code:gsub("360","500"),defaults))
assert(D.decode("UNI1-000000-111111-AAAAAA-FFFFFF",defaults).studio_text=="#FFFFFF")
local values=table.clone(defaults)
local actions,listeners,labels={},{},{}
local C={Values=values,Defaults=defaults}
function C.OnChange(id,f) actions[id]=f end
function C.Subscribe(id,f) listeners[id]=f end
function C.GetUpdateEvent(id) return function(s) labels[id]=s end end
function C.Set(id,v)
	local old=values[id]
	if old==v then return end
	values[id]=v
	if listeners[id] then listeners[id](v) end
	if actions[id] then actions[id](v,old) end
end
local mods={
 ["@s/core/config"]=C,["@s/library/features/palette_data"]=D,
 ["@s/library/preferences"]={Extra={},Save=function() end},["@s/services"]={LocalPlayer={UserId=1}},
 ["@s/library/features/panel_kit"]={T=function(a,b) return b end},
}
local chunk=assert(loadstring(fs.readFile("src/library/features/palette_editor.luau")))
setfenv(chunk,setmetatable({require=function(k) return assert(mods[k]) end,Color3=r.Color3},{__index=getfenv()}))
chunk()({Screen={Destroying={Once=function() end}}})
C.Set("studio_accent","#FFEEDD")
assert(values.color=="#FFEEDD" and values.theme=="Custom" and not values.theme_field)
actions.paint_undo()
assert(values.theme=="Blue" and values.theme_field and values.studio_accent=="#1188AA")
actions.paint_redo()
assert(values.color=="#FFEEDD" and values.paint_enabled)
C.Set("paint_name","Океан")
actions.paint_save()
actions.paint_default()
assert(values.color=="#1188AA")
actions.paint_load()
assert(values.color=="#FFEEDD" and labels.studio_presets:find("Океан"))
actions.paint_contrast()
assert(D.contrast(values.studio_text,values.studio_surface)>=4.5)
print("UNI1/2, live preview, undo, redo, slots and contrast passed")

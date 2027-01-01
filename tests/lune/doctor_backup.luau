local fs=require("@lune/fs")
local serde=require("@lune/serde")
local D=require("../../src/features/doctor")
local http={JSONEncode=function(_,t) return serde.encode("json",t) end,JSONDecode=function(_,s) return serde.decode("json",s) end}
local T=function(a,b) return b end
local values={autofarm=false,windy_min=1,windy_max=15}
local actions,files,labels={}, {}, {}
local C={Defaults=table.clone(values),Values=values,State=values,Choices={},Sliders={},Set=function(k,v) values[k]=v end}
local now,cnt=0,0
function C.Export() return http:JSONEncode(values) end
function C.GetUpdateEvent(k) return function(v) labels[k]=v end end
function C.OnChange(k,fn) actions[k]=fn end
function C.Subscribe(k,fn) actions[k]=fn end
function C.SaveConfig() files["atlas/default.json"]=C.Export() return true end
local mods={
 ["@s/core/config"]=C,["@s/features/doctor"]=D,["@s/state"]={ActiveConfig="default"},
 ["@s/core/diagnostics"]={Line=function() return "" end,Count=function() return cnt end},
 ["@s/services"]={LocalPlayer={UserId=47},HttpService=http},["@s/core/storage"]={Folder="atlas"},
 ["@s/library/features/panel_kit"]={T=T},["@s/utils/config"]={ImportJSON=function(raw)
 for k,v in http:JSONDecode(raw) do values[k]=v end
 return C.SaveConfig() end},
}
local chunk=assert(loadstring(fs.readFile("src/library/features/doctor.luau")))
setfenv(chunk,setmetatable({
 require=function(k) return assert(mods[k],k) end,
 isfolder=function() return true end,writefile=function(k,v) files[k]=v end,
 readfile=function(k) return files[k] end,isfile=function(k) return files[k]~=nil end,
 task={defer=function(f) f() end},os={clock=function() return now end}
},{__index=getfenv()}))
chunk()({Screen={Parent=true,Destroying={Once=function() end}}})
local path="atlas/doctor/47_default_good.json"
actions.autofarm(true)
now=65
actions.autofarm(false)
assert(files[path])
local old=files[path]
values.windy_min=8
actions.autofarm(true)
now+=90 cnt+=1
actions.autofarm(false)
assert(files[path]==old)
actions.doctor_restore()
assert(values.windy_min==1 and not values.autofarm)
actions.doctor_undo()
assert(values.windy_min==8)
files[path]="bad"
actions.doctor_restore()
assert(values.windy_min==8 and labels.doctor_status:find("failed"))
files["atlas/default.json"]="["
actions.doctor_scan()
assert(labels.doctor_result:find("invalid"))
values.windy_min=20
actions.doctor_fix()
assert(values.windy_min==15 and values.windy_max==20 and labels.doctor_result=="No issues found")
print("Doctor backup, rollback, error gate, corrupt profile and repair passed")

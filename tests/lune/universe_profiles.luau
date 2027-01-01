local fs=require("@lune/fs")
local serde=require("@lune/serde")
local encode=function(v) return serde.encode("json",v) end
local decode=function(v) return serde.decode("json",v) end
local config={Defaults={field="Dandelion Field",theme="Standard",color="#ffffff",autofarm=false,priority_tokens={},follow="",storm_url="",window_title="",discord_address="",webhook_balloon=false},Choices={theme={Iris=true}}}
local state={ActiveConfig="default"}
local actions,files={},{}
local uploaded,clip,notice
config.OnChange=function(id,cb) actions[id]=cb end
config.GetUpdateEvent=function() return function(text) notice=text end end
config.Set=function() end
config.Export=function() return encode({field="Rose Field",theme="Iris",autofarm=true,
	priority_tokens={Link=true},follow="Example",storm_url="https://example.test",window_title="Private",
	discord_address="hidden",webhook_balloon=true,cloud_join="PRIVATE",color="#ff1122"}) end
config.WriteConfig=function(name,raw) files[name]=decode(raw) return true end
local modules={
	["@s/core/config"]=config,["@s/state"]=state,["@s/movement/field"]={FieldNames={["Rose Field"]=true}},
	["@s/core/storage"]={Folder="test"},["@s/library/features/panel_kit"]={T=function(_,en) return en end},
	["@s/services"]={HttpService={JSONEncode=function(_,v) return encode(v) end,JSONDecode=function(_,v) return decode(v) end}},
}
local src=assert(loadstring(fs.readFile("src/integrations/cloud_profile.luau")))
local code=string.rep("b",32)
local requests=0
local function send(req)
	requests+=1
	local m=decode(req.Body)
	if m.op=="create" then
		uploaded=m.data
		return {StatusCode=200,Body=encode({code=code,revision=1})}
	end
	assert(req.Headers.Authorization=="Bearer "..code)
	if m.op=="write" then return {StatusCode=409} end
	if m.op=="delete" then return {StatusCode=200,Body=encode({deleted=true})} end
	uploaded.storm_url="https://example.test"
	return {StatusCode=200,Body=encode({revision=1,data=uploaded})}
end
setfenv(src,setmetatable({require=function(k) return assert(modules[k],k) end,
	task={spawn=function(cb) cb() end},request=send,setclipboard=function(s) clip=s end,
	isfile=function(path) return files[path:match("test/(.+)%.json")]~=nil end},{__index=getfenv()}))
src().Register(function() end)
actions.cloud_create()
assert(clip==code and uploaded.theme=="Iris" and uploaded.priority_tokens.Link and uploaded.color=="#ff1122" and uploaded.field=="Rose Field")
for _,id in {"storm_url","follow","window_title","discord_address","webhook_balloon","autofarm","cloud_join"} do assert(not uploaded[id]) end
actions.cloud_join(code)
assert(state.SelectedConfig=="Cloud-v1" and not files["Cloud-v1"].storm_url and not files["Cloud-v1"]._schema)
actions.cloud_read()
assert(state.SelectedConfig=="Cloud-v1-2" and state.ActiveConfig=="default")
actions.cloud_write()
assert(notice:find("New version"))
actions.cloud_delete()
assert(notice=="Cloud copy deleted")
actions.cloud_read()
assert(requests==5)
print("Cloud profile flow, filtering, local copies and conflict handling passed")

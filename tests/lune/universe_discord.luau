local fs=require("@lune/fs")
local serde=require("@lune/serde")
local card=require("../../src/integrations/discord_card")
local url="https://discord.com/api/webhooks/123456789012345678/"..string.rep("demo",16)
assert(card.Address(url)==url and card.Address("  "..url.." ")==url)
for _,bad in {"",url.."?wait=true",url:gsub("discord.com","discord.com.example.org"),"http://discord.com/api/webhooks/1/test"} do
	assert(not card.Address(bad))
end
assert(card.Graph({0,1,7})=="▁▂█")
local now,status,metrics,preview,localFile,periodic=0,nil,nil,nil,nil,nil
local actions,listeners,cleanup,posts={},{},{},{}
local cfg={theme="Blue",autofarm=true,discord_graph=true,webhook_items=true,webhook_planters=true,webhook_balloon=true,
	webhook_nectars=true,discord_periodic=true,webhook_interval=1,night_alerts=true,discord_boss=true,discord_pot=true}
local state={FieldName="Rose Field",MapPots={{mine=true,field="Rose Field",name="Candy Planter",percent=75}}}
local mods={
	["@s/integrations/discord_card"]=card,["@s/state"]=state,
	["@s/core/config"]={State=cfg,OnChange=function(k,f) actions[k]=f end,
		GetUpdateEvent=function() return function(v) status=v end end,
		Subscribe=function(k,f) listeners[k]=f return function() end end,
		Set=function(k,v) cfg[k]=v listeners[k]() end},
	["@s/core/storage"]={Folder="tests"},
	["@s/core/tasks"]={Add=function(_,fn) periodic=coroutine.create(fn) end},
	["@s/services"]={LocalPlayer={UserId=7,CoreStats={Pollen={Value=350},Capacity={Value=500}}},
		HttpService={JSONEncode=function(_,v) return serde.encode("json",v) end,JSONDecode=function(_,v) return serde.decode("json",v) end}},
	["@s/movement/field"]={},["@s/remotes"]={Cache=function() return {HiveBalloon={Pollen=270000}} end,
		GetBuffTile=function() return {TimerStart=50,TimerDur=600} end},
	["@s/utils/format"]=require("../../src/utils/format"),
	["@s/library/features/metrics"]={Bind=function(_,fn) metrics=fn end},
	["@s/features/ai/session"]={Stats={Loot={Ticket=12,Oil=8}}},
	["@s/features/field_policy"]=require("../../src/features/field_policy"),
	["@s/library/preferences"]={Text=tostring},
	["@s/ui_modals/list"]=function(_,_,rows) preview=rows() end,
}
local responses={429,204}
local fn=assert(loadstring(fs.readFile("src/ui_config_actions/8.webhook.luau")))
setfenv(fn,setmetatable({
	require=function(id) return assert(mods[id],id) end,
	isfile=function() return false end,isfolder=function() return true end,writefile=function(_,v) localFile=v end,
	workspace={GetServerTimeNow=function() return 100 end},os={clock=function() return now end,time=os.time},
	task={wait=function() if coroutine.running()==periodic then coroutine.yield() end end,
		spawn=function(f) f() end,defer=function(f) f() end},
	request=function(r)
		assert(r.Method=="POST" and r.Url==url and not r.Body:find(url,1,true))
		table.insert(posts,serde.decode("json",r.Body))
		return {StatusCode=table.remove(responses,1) or 204,Body='{"retry_after":1}'}
	end,
},{__index=getfenv()}))
fn()({Screen={Destroying={Once=function(_,f) table.insert(cleanup,f) end}}})
metrics({1,4,8},"4.8B","2.4B")
actions.discord_preview()
assert(#preview==9 and #posts==0)
actions.discord_address("https://example.org")
assert(not localFile)
actions.discord_address(url)
assert(localFile==url)
state.DiscordEvent("boss","Windy Bee")
assert(#posts==0)
actions.webhook_test()
assert(#posts==2 and status=="Delivered to Discord")
local m=posts[2]
assert(m.username=="Universe" and m.avatar_url:find("Digital_Bee.png",1,true))
assert(m.embeds[1].color==0x6BE3FF and m.embeds[1].fields[1].value=="2.4B")
cfg.universe_discord=true
cfg.theme="Dark"
state.DiscordEvent("boss","Windy Bee")
state.DiscordEvent("night","Done")
state.DiscordEvent("network","277")
assert(#posts==4 and posts[3].embeds[1].color==0xFF8590 and posts[4].embeds[1].description=="Done")
local function step()
	local ok,err=coroutine.resume(periodic)
	assert(ok,err)
end
step() step()
now=61
step()
assert(#posts==5)
actions.discord_forget()
assert(localFile=="" and not cfg.universe_discord)
actions.webhook_test()
assert(#posts==5)
for _,f in cleanup do f() end
assert(not state.DiscordEvent)
print("Discord preview, delivery, 429, theme, event filters, periodic and removal passed")

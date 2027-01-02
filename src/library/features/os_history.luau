local D=require("@s/library/features/os_data")
local P=require("@s/library/preferences")
local S=require("@s/services")
local Cache=require("@s/remotes").Cache
local Metrics=require("@s/library/features/metrics")
local storage=require("@s/core/storage").Folder
local file=storage.."/universe-presence.json"

return function(screen)
	local key="os2_"..S.LocalPlayer.UserId
	local saved=if type(P.Extra[key])=="table" then P.Extra[key] else {}
	for _,field in {"days","events","friends"} do
		if type(saved[field])~="table" then saved[field]={} end
	end
	saved.goal=math.max(1,tonumber(saved.goal) or 1000000)
	saved.gear=tostring(saved.gear or "")
	saved.plan=tostring(saved.plan or "")
	P.Extra[key]=saved
	local history={saved=saved,stock={},rate={},presence=false}
	local previous,baseline,started,lastElapsed
	local nextSample,nextSave,nextPresence=0,0,0
	local function sample(now)
		local cache=Cache()
		if not cache or not cache.Eggs then return end
		local stock=table.clone(cache.Eggs)
		stock.Honey=S.LocalPlayer.CoreStats.Honey.Value
		if previous then D.changes(saved.events,previous,stock,now) end
		previous=stock
		history.stock=stock
		if not baseline then baseline,started=stock,now end
		if now-started>=60 then
			history.rate={}
			for name,value in stock do
				local delta=(tonumber(value) or 0)-(tonumber(baseline[name]) or 0)
				if delta>0 then history.rate[name]=delta/(now-started) end
			end
		end
	end
	local function publish()
		local data={enabled=history.presence,time=os.time(),rate=history.hourly,bag=history.bag}
		local ok=pcall(function() writefile(file,S.HttpService:JSONEncode(data)) end)
		if not ok then history.presence=false end
		return ok
	end
	function history.toggle()
		history.presence=not history.presence
		return publish()
	end
	Metrics.Bind(screen,function(_,hourly,_,fraction,elapsed,delta)
		local now=os.time()
		local seconds=if lastElapsed and elapsed>=lastElapsed then elapsed-lastElapsed else elapsed
		lastElapsed=elapsed
		D.record(saved.days,now,delta or 0,seconds)
		history.hourly=hourly
		history.bag=math.round(fraction*100)
		if now>=nextSample then
			nextSample=now+15
			local ok,err=pcall(sample,now)
			if not ok then require("@s/core/diagnostics").Record("Inventory Timeline",err) end
		end
		if now>=nextSave then
			nextSave=now+60
			P.Save()
		end
		if history.presence and now>=nextPresence then
			nextPresence=now+15
			publish()
		end
	end)
	screen.Destroying:Once(function()
		if history.presence then history.presence=false publish() end
		P.Save()
	end)
	return history
end
local policy = {}

-- Use the same Unix clock for verification, display and session expiry.
function policy.now()
	local ok, stamp = pcall(function() return workspace:GetServerTimeNow() end)
	if ok and type(stamp)=="number" and stamp>0 and stamp<math.huge then return stamp end
	return os.time()
end

function policy.parse(input)
	-- Mobile text viewers sometimes insert a BOM, a zero-width space or a line wrap.
	local key = string.lower(input):gsub("\239\187\191", ""):gsub("\226\128\139", ""):gsub("%s+", "")
	local id, secret = key:match("^uni%-(%x+)%-(%x+)$")
	if not id or #id ~= 12 or #secret ~= 32 then
		return nil
	end
	return "UNI-" .. id .. "-" .. secret, id
end

function policy.check(records, id, digest, now, device, account)
	if type(records) ~= "table" then
		return "network"
	end
	local entry = records[id]
	if
		type(entry) ~= "table"
		or type(digest) ~= "string"
		or #digest ~= 64
		or (if entry.account ~= nil then entry.accountDigest else entry.digest) ~= digest
		or type(entry.expires) ~= "number"
	then
		return "invalid"
	end
	if entry.expires ~= 0 and not (entry.expires > now) then
		return "expired"
	end
	if entry.account ~= nil then
		if entry.digest ~= nil or type(entry.account) ~= "string" or #entry.account ~= 64 or not entry.account:match("^%x+$") then
			return "invalid"
		end
		if not account or account ~= entry.account then return "account" end
	elseif entry.accountDigest ~= nil then
		return "invalid"
	end
	if entry.device ~= nil then
		if type(entry.device) ~= "string" or #entry.device ~= 64 or not entry.device:match("^%x+$") then
			return "invalid"
		end
		if not device then
			return "unavailable"
		end
		if entry.device ~= device then
			return "device"
		end
	end
	return "ok"
end

function policy.countdown(expires, now, ru)
	if expires == 0 then
		return if ru then "Бессрочно" else "Permanent"
	end
	local seconds = math.ceil(expires - now)
	if seconds <= 0 then
		return if ru then "Срок истёк" else "Expired"
	end
	local clock =
		string.format("%02d:%02d:%02d", math.floor(seconds / 3600) % 24, math.floor(seconds / 60) % 60, seconds % 60)
	if seconds < 86400 then
		return clock
	end
	return math.floor(seconds / 86400) .. (if ru then "д " else "d ") .. clock
end

return policy

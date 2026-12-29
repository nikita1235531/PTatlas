local policy = {}

function policy.parse(input)
	local key = string.lower(input):match("^%s*(.-)%s*$")
	local id, secret = key:match("^uni%-(%x+)%-(%x+)$")
	if not id or #id ~= 12 or #secret ~= 32 then
		return nil
	end
	return "UNI-" .. id .. "-" .. secret, id
end

function policy.check(records, id, digest, now)
	if type(records) ~= "table" then
		return "network"
	end
	local entry = records[id]
	if
		type(entry) ~= "table"
		or type(digest) ~= "string"
		or #digest ~= 64
		or entry.digest ~= digest
		or type(entry.expires) ~= "number"
	then
		return "invalid"
	end
	if entry.expires ~= 0 and not (entry.expires > now) then
		return "expired"
	end
	return "ok"
end

return policy

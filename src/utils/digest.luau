-- Some runtimes silently accept reversed arguments and hash the algorithm name.
-- Select a provider only after a SHA-256 known-answer check.
local provider
local function hexHash(fn, input)
	local ok, value = pcall(fn, input)
	if not ok or type(value) ~= "string" then return nil end
	if #value == 64 and value:match("^%x+$") then return value:lower() end
	if #value == 32 then
		return (value:gsub(".", function(c) return string.format("%02x", string.byte(c)) end))
	end
	return nil
end

local function digest(key)
	if provider then return hexHash(provider, key) end
	local api = crypt or (syn and syn.crypt)
	local candidates = {}
	if api and api.hash then
		for _, algo in {"sha256", "sha-256"} do
			table.insert(candidates, function(input) return api.hash(input, algo) end)
			table.insert(candidates, function(input) return api.hash(algo, input) end)
		end
	end
	table.insert(candidates, function(input)
		return game:GetService("EncodingService"):ComputeStringHash(input, Enum.HashAlgorithm.Sha256)
	end)
	for _, fn in candidates do
		if hexHash(fn, "abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" then
			provider = fn
			return hexHash(fn, key)
		end
	end
	return nil
end

return digest

--!strict
-- Decides which of several fields to farm now. No Roblox access, so it can be tested alone.
-- The idea of farming several fields in turns is from https://github.com/Chris12089/atlasbss/pull/46 by amer6767

const function New()
	local signature: string?
	local index = 1
	local since = 0

	--- `available` skips a field for as long as it can not be farmed, for example while a boss is in it.
	return function(fields: { string }, seconds: number, available: (string) -> boolean, now: number): string?
		const new_signature = table.concat(fields, "|")
		if new_signature ~= signature then
			signature = new_signature
			index, since = 1, now
		end

		const count = #fields
		if count == 0 then
			return nil
		end

		if now - since >= seconds then
			index = index % count + 1
			since = now
		end

		for step = 0, count - 1 do
			const i = (index - 1 + step) % count + 1
			if available(fields[i]) then
				if i ~= index then
					index, since = i, now
				end
				return fields[i]
			end
		end
		return nil
	end
end

return { New = New }

const Types = require("@s/types")
const CheckRange = require("@s/tasks/farm/check_range")
const TokensIdMap = require("@s/listeners/state").Items.TokensIdMap

--the server answers late, so a token that was just touched is left alone for a moment
const RETRY_SECONDS = 0.5
const MAX_TRIES = 3
--loot falls all at once, so a short look around after the last one is enough
const SETTLE_SECONDS = 1.25

const function Forget(id: number)
	const token = TokensIdMap[id]
	if not token then
		return
	end

	TokensIdMap[id] = nil
	token.Bucket1[id] = nil
	if token.Bucket2 then
		token.Bucket2[id] = nil
	end
end

--- The player was at the token (or could not get to it), but the server did not say that it is collected yet.
const function Tried(id: number, now: number, ping: number)
	const token = TokensIdMap[id]
	if not token then
		return
	end

	const tries = (token.Tries or 0) + 1
	if tries >= MAX_TRIES then
		Forget(id)
		return
	end
	token.Tries = tries
	token.RetryAt = now + RETRY_SECONDS + ping * 2
end

--- `distance` is squared.
const function CanCollect(token: Types.Token, distance: number, speed: number, now: number): boolean
	return now >= (token.RetryAt or 0) and token.End - now - 0.5 >= math.sqrt(distance) / speed
end

export type LootFilter = {
	Field: string?,
	Origin: Vector3?,
	Range: number?,
	SkipTreats: boolean?,
	--- The bees keep making new tokens, so only the ones up to this id are loot.
	LastId: number?,
}

--- The newest item on the ground, nil when there is none. Tokens that the bees made do not count.
const function NewestItem(filter: LootFilter): number?
	local newest: number?
	for id, token in TokensIdMap do
		if
			token.Icon ~= "rbxassetid://1472135114" and token.Icon ~= "rbxassetid://2028574353"
			and (not filter.Field or token.Field == filter.Field)
			and (not filter.LastId or id <= filter.LastId)
			and not (filter.SkipTreats and token.Treat)
			and CheckRange(token.Position, filter.Origin, filter.Range)
			and (not newest or id > newest)
		then
			newest = id
		end
	end
	return newest
end

--- Tells when a pile of loot is done: `quiet` seconds without any, or shortly after the last one is collected.
const function LootTimer(filter: LootFilter, quiet: number): () -> boolean
	const start = os.clock()
	local last_seen = start
	local last_id = 0
	local found = false

	return function(): boolean
		const now = os.clock()
		if now - start < quiet + 1 then
			filter.LastId = nil
			last_id = math.max(last_id, NewestItem(filter) or 0)
		end
		filter.LastId = last_id

		if NewestItem(filter) then
			last_seen = now
			found = true
		end
		return now - last_seen > (if found then math.min(quiet, SETTLE_SECONDS) else quiet)
	end
end

return {
	NewestItem = NewestItem,
	LootTimer = LootTimer,
	Forget = Forget,
	Tried = Tried,
	CanCollect = CanCollect,
}

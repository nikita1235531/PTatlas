local State = require("@s/state")
local cfg = require("@s/core/config").State
local items = require("@s/listeners/state").Items
local Walk = require("@s/movement/token_walk")
local Battle = require("@s/features/battle")
return function(ctx, origin, field, scatter, since, seconds, arena)
	local root = State.Root
	local start = os.clock()
	local last = start
	local count = 0
	local loot = {}
	local retry = {}
	local retryUntil = start
	local records = items.TokensIdMap
	local previous = ctx.Loot
	ctx.Loot = true
	local ok, err = pcall(function()
		while
			State.Active
			and cfg.autofarm
			and not ctx.Cancelled
			and not ctx.Cancelled2
			and State.Root == root
			and State.Humanoid.Health > 0
			and os.clock() - start < seconds
		do
			local now = os.clock()
			local id = Battle.Reward(
				records,
				origin,
				field,
				scatter,
				since,
				now,
				root.Position,
				State.Humanoid.WalkSpeed,
				Walk.Reachable,
				retry,
				arena
			)
			local token = id and records[id]
			if token then
				local bucket = if token.Bucket1[id] then token.Bucket1 else token.Bucket2
				if Walk.Collect(ctx, token.Position, bucket, id) then
					count += 1
					local kind=token.PriorityName or "Token"
					loot[kind]=(loot[kind] or 0)+1
					last = os.clock()
					retry[token] = math.huge
				else
					-- Let other drops take priority before retrying an inaccessible token.
					retry[token] = os.clock() + 1.25
					if records[id] == token then
						retryUntil = retry[token] + 0.3
					end
				end
			elseif
				now >= retryUntil
				and now - start >= (if scatter then 4 else 3)
				and now - last >= (if scatter then 2 else 1.5)
			then
				break
			end
			task.wait(0.06)
		end
	end)
	ctx.Loot = previous
	if not ok then
		error(err, 0)
	end
	return count,loot
end

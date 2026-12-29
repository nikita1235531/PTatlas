local State = require("@s/state")
local cfg = require("@s/core/config").State
local items = require("@s/listeners/state").Items
local Walk = require("@s/movement/token_walk")
local Battle = require("@s/features/battle")
return function(ctx, origin, field, scatter, since, seconds)
	local root = State.Root
	local start = os.clock()
	local last = start
	local count = 0
	local retry = {}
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
				retry
			)
			local token = id and records[id]
			if token then
				if Walk.Collect(ctx, token.Position, token.Bucket1, id) then
					count += 1
					last = os.clock()
					retry[id] = math.huge
				else
					-- Let other drops take priority before retrying an inaccessible token.
					retry[id] = os.clock() + 1.25
				end
			elseif now - start >= (if scatter then 4 else 1.5) and now - last >= (if scatter then 2 else 1) then
				break
			end
			task.wait(0.06)
		end
	end)
	ctx.Loot = previous
	if not ok then
		error(err, 0)
	end
	return count
end

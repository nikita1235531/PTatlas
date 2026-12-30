-- Use the ported Atlas selectors without dispatching other farm jobs between drops.
local link = require("@s/features/atlas/tokenlink")
local priority = require("@s/features/atlas/prioritytoken")
local token = require("@s/features/atlas/token")
local state = require("@s/state")
local cfg = require("@s/core/config").State

return function(ctx, field, seconds)
	local start = os.clock()
	local last = start
	local root = state.Root
	local count = 0
	local function running()
		return state.Active
			and cfg.autofarm
			and state.Root == root
			and state.FieldName == field
			and state.Humanoid.Health > 0
			and not ctx.Cancelled
			and not ctx.Cancelled2
			and os.clock() - start < seconds
	end
	while running() do
		-- Walk.Collect sets IgnoreFlower only after a confirmed pickup.
		ctx.IgnoreFlower = nil
		link(ctx)
		if running() and not ctx.IgnoreFlower then
			priority(ctx, true)
		end
		if running() and not ctx.IgnoreFlower then
			token(ctx)
		end
		if ctx.IgnoreFlower then
			count += 1
			last = os.clock()
		elseif os.clock() - start >= 4 and os.clock() - last >= 2.5 then
			break
		end
		task.wait(if ctx.IgnoreFlower then 0.02 else 0.09)
	end
	return count
end

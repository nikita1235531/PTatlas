local fs = require("@lune/fs")
local now, clicks, result = 0, 0, ""
local grid = { Alive = true, InputActive = true, SlotArray = {} }
local board =
	{ Grid = grid, GameType = { Name = "Night" }, Chances = 1, NumTiles = 2, MatchedTiles = {}, RevealedTiles = {} }
local pending
local function advance(dt)
	now += dt
	if pending and now >= pending.at then
		local i = pending.index
		pending = nil
		board.WaitingForResponse = false
		board.RevealedTiles[i] = "Wax"
		grid.SlotArray[i].Tile.Flipped = false
		if clicks == 2 then
			board.MatchedTiles = { [1] = true, [2] = true }
			board.Chances = 0
			board.Finished = true
		else
			board.LastSelectedIndex = i
		end
	end
end
for i = 1, 2 do
	grid.SlotArray[i] = { Index = i, Tile = { Flipped = true, Button = {
		IsA = function()
			return true
		end,
		Activated = i,
	} } }
end
local mods = {
	["@s/types"] = {},
	["@s/core/config"] = { Values = {} },
	["@s/state"] = { Context = {}, Console = {
		Status = function(_, msg)
			result = msg
		end,
		Error = error,
	} },
	["@s/services"] = {
		WaitWhile = function(predicate, limit)
			local deadline = now + limit
			while predicate() do
				if now >= deadline then
					return false
				end
				advance(0.05)
			end
			return true
		end,
	},
	["@s/remotes"] = {},
	["@s/remotes/secure_call"] = function(fn)
		fn()
	end,
}
local chunk = assert(loadstring(fs.readFile("src/features/memory_match.luau")))
setfenv(
	chunk,
	setmetatable({
		os = {
			clock = function()
				return now
			end,
		},
		debug = {
			getupvalue = function()
				if now >= 0.3 then
					return board
				end
			end,
		},
		game = {
			GetService = function()
				return { Gui = { MemoryMatchGui = {} } }
			end,
		},
		require = function(n)
			return assert(mods[n], n)
		end,
		task = { spawn = function() end, wait = advance },
		getconnections = function(i)
			return {
				{
					Function = function()
						assert(not pending and not board.RevealedTiles[i])
						clicks += 1
						board.WaitingForResponse = true
						pending = { index = i, at = now + 0.5 }
					end,
				},
			}
		end,
	}, { __index = getfenv() })
)
assert(chunk()() and clicks == 2 and board.Finished and result:find("Wax"))
print("Delayed Night board, missing blacklist, pending response and confirmed pair passed")

local fs = require("@lune/fs")
local r = require("@lune/roblox")
local nodes = {}
local function create()
	local n = {}
	table.insert(nodes, n)
	return n
end
local f = assert(loadstring(fs.readFile("src/library/elements/boss_icon.luau")))
setfenv(f, setmetatable({ Instance = { new = create }, UDim2 = r.UDim2, Color3 = r.Color3 }, { __index = getfenv() }))
local draw = f()
local seen = {}
for i = 1, 5 do
	table.clear(nodes)
	local icon = draw({}, i, 11, 2)
	local signature = ""
	for _, node in nodes do
		if node == icon then
			continue
		end
		assert(node.Position.X.Offset + node.Size.X.Offset <= 14 and node.Position.Y.Offset < 12)
		signature ..= node.BackgroundColor3:ToHex()
	end
	assert(#signature > 0 and not seen[signature])
	seen[signature] = true
end
print("Five distinct boss sprites fit timer rows")

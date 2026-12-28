local fs = require("@lune/fs")
local V = require("@lune/roblox").Vector3
local chunk = assert(loadstring(fs.readFile("src/movement/steer.luau")))
setfenv(chunk,setmetatable({Vector3=V},{__index=getfenv()}))
local steer = chunk()
for _, fps in {15, 30, 60, 120} do
	local direction = V.xAxis
	for i=1,math.ceil(fps*0.2)+1 do
		direction = steer(direction,-V.xAxis,1/fps,200)
		assert(math.abs(direction.Magnitude-1)<0.001)
		if i == 1 then assert(direction.X>0) end
	end
	assert(direction == -V.xAxis)
end
print("180-degree movement reversal at 15-120 FPS passed")

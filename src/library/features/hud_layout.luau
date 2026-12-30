-- Positions are fractions of the space left after scaling the widget.
local function safe(value, fallback, low, high)
	if type(value) ~= "number" or value ~= value or math.abs(value) == math.huge then return fallback end
	return math.clamp(value,low,high)
end

local function read(data, start)
	if type(data) ~= "table" then data = {} end
	return {
		x=safe(data.x,start.x,0,1), y=safe(data.y,start.y,0,1),
		scale=safe(data.scale,100,70,160),
		shown=if type(data.shown)=="boolean" then data.shown else start.shown,
	}
end

local function fit(vw,vh,w,h,base,state)
	local margin = math.min(6,vw/4,vh/4)
	local scale = math.min(base*state.scale/100,(vw-2*margin)/w,(vh-2*margin)/h)
	local dx,dy = math.max(0,vw-w*scale-2*margin),math.max(0,vh-h*scale-2*margin)
	return scale,margin+state.x*dx,margin+state.y*dy,dx,dy
end

local function move(state,x,y,dx,dy)
	if dx>0 then state.x=math.clamp(x/dx,0,1) end
	if dy>0 then state.y=math.clamp(y/dy,0,1) end
end
return {Read=read,Fit=fit,Move=move}
local layout = require("../src/library/features/hud_layout")
local defaults = {x=0.5, y=0, shown=true}
local state = layout.Read({x=0/0, y="bad", scale=math.huge, shown=123},defaults)
assert(state.x==0.5 and state.y==0 and state.scale==100 and state.shown)
state = layout.Read({x=1.5, y=-1, scale=500, shown=false},defaults)
assert(state.x==1 and state.y==0 and state.scale==160 and not state.shown)
for _,size in {{320,240},{1920,1080},{260,600},{128,64}} do
	for _,widget in {{324,44},{206,76},{338,54}} do
		for _,factor in {0.6,1,1.6} do
			local vw,vh,w,h = size[1],size[2],widget[1],widget[2]
			for _,edge in {-20000,20000} do
				local _,_,_,dx,dy = layout.Fit(vw,vh,w,h,factor,state)
				layout.Move(state,edge,edge,dx,dy)
				local scale,x,y=layout.Fit(vw,vh,w,h,factor,state)
				assert(scale>0 and x>=0 and y>=0 and x+scale*w<=vw+0.001 and y+scale*h<=vh+0.001)
			end
		end
	end
end
print("Widget clamping, scale changes and corrupted saved positions passed")
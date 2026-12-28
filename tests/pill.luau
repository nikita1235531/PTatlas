const clamp = require("../src/library/elements/bounds")
const function check(x,y,w,h,expectedX,expectedY)
	const left,top = clamp(x,y,w,h,900,600)
	assert(left == expectedX and top == expectedY)
end
check(430,12,212,50,430,12)
check(850,599,212,50,688,550)
check(688,550,800,498,100,102)
check(-37,-31,212,50,0,0)
check(688,550,1200,900,0,0)
for screen = 320, 1920 do
	const width = math.min(screen - 16, 800)
	const height = math.min(screen - 16, 498)
	for _, edge in {-50, 0, 100, 2000} do
		const x, y = clamp(edge, edge, width, height, screen, screen, 8)
		assert(x >= 8 and y >= 8 and x + width <= screen - 8 and y + height <= screen - 8)
	end
end
print("Widget and panel bounds passed")

const layout = require("../src/library/features/home_layout")
for screen = 320, 1920 do
	const window = screen - 16
	const sidebar = if window < 540 then 50 else 154
	const width = window - sidebar - 32
	const dims = layout(width)
	const graph = width - dims.Right
	assert(dims.Left >= 220 and graph >= 220)
	assert(graph - 89 >= 12 + dims.ChartTitle + 5)
	assert(dims.StartX + dims.StartWidth < dims.TravelX)
	assert(dims.TravelX + 88 < dims.ResetX)
	assert(dims.ResetX + dims.ResetWidth <= width - 6)
	if dims.Bee then
		assert(width - 90 > (if dims.Wide then 282 + 166 else 258))
	end
	assert(sidebar + 14 + math.clamp(window - sidebar - 182, 0, 110) <= window - 163)
end
print("Layout checks passed")

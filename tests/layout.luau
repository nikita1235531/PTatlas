const layout = require("../src/library/features/home_layout")
for screen = 320, 1920 do
	const window = screen - 16
	const sidebar = if window < 540 then 50 else 154
	const width = window - sidebar - 34
	const dims = layout(width)
	const graph = width - dims.Right
	assert(dims.Left >= 220 and graph >= 220)
	assert(graph - 89 >= 12 + dims.ChartTitle + 5)
	assert(dims.StartX + dims.StartWidth < dims.TravelX)
	assert(dims.TravelX + 88 < dims.ResetX)
	assert(dims.ResetX + dims.ResetWidth <= width - 6)
	assert(dims.BeeHeight >= 20 and dims.BeeY + dims.BeeHeight / 2 <= dims.Height - 8)
	assert(dims.BeeY - dims.BeeHeight / 2 >= (if dims.BeeY > 50 then 96 else 8))
	local occupied = if dims.Wide then 448 elseif dims.BeeY > 50 then 182 else 278
	assert(width - 8 - dims.BeeWidth >= occupied)
	assert(sidebar + 14 + math.clamp(window - sidebar - 182, 0, 110) <= window - 163)
end
print("Layout checks passed")

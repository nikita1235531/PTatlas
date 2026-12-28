-- Available width excludes the sidebar, viewport gutter and page padding.
return function(width: number)
	const slim = width < 273
	const wide = width >= 522
	const left = if wide then math.floor((width - 10) * 0.52) else width
	const right = if wide then left + 10 else 0
	const lower = not wide and width < 368
	const space = width - (if wide then 458 elseif lower then 189 else 284)
	const beeHeight = math.max(0, math.min(if lower then 56 else 96, math.floor(space / 1.5)))
	const side = math.max(0, math.floor((width - 108) / 2))
	return {
		Wide = wide,
		Left = left,
		Right = right,
		Height = if wide then 100 else 154,
		Span = if slim then math.max(4, math.floor((width - 20) / 2)) else 131,
		Inset = if slim then 10 else 16,
		Font = if slim then 19 else 24,
		StartX = if slim then 6 else 16,
		StartWidth = if slim then side else 70,
		TravelX = if slim then 10 + side else 92,
		ResetX = if slim then 102 + side else 186,
		ResetWidth = if slim then side else 72,
		BeeWidth = math.floor(beeHeight * 1.5),
		BeeHeight = beeHeight,
		BeeY = if lower then 122 else 50,
		ChartTitle = math.clamp(width - right - 106, 0, 128),
	}
end

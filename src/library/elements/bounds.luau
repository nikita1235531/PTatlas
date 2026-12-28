return function(x: number, y: number, width: number, height: number, screenWidth: number, screenHeight: number, margin: number?)
	const dx = math.max(0, screenWidth - width)
	const dy = math.max(0, screenHeight - height)
	const mx = math.min(margin or 0, dx / 2)
	const my = math.min(margin or 0, dy / 2)
	return math.clamp(x, mx, dx - mx), math.clamp(y, my, dy - my)
end

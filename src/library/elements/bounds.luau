return function(x: number, y: number, width: number, height: number, screenWidth: number, screenHeight: number)
	return math.clamp(x, 0, math.max(0, screenWidth - width)), math.clamp(y, 0, math.max(0, screenHeight - height))
end

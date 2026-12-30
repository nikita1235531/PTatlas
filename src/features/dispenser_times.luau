local names = {
	"Blueberry",
	"Honey",
	"Strawberry",
	"Treat",
	"Coconut",
	"Free Ant Pass",
	"Free Robo Pass",
	"Free Royal Jelly",
	"Glue",
}
return function(folder, data, now, playtime, format, ready)
	local rows = {}
	for _, kind in names do
		local name = kind .. " Dispenser"
		local toy = folder:FindFirstChild(name)
		local cooldown = toy and toy:FindFirstChild("Cooldown")
		local play = toy and not cooldown and toy:FindFirstChild("PlaytimeCooldown")
		local left
		if cooldown and type(cooldown.Value) == "number" then
			left = cooldown.Value + (data.ToyTimes and data.ToyTimes[name] or 0) - now
		elseif play and playtime and type(play.Value) == "number" then
			left = play.Value + (data.ToyPlaytimes and data.ToyPlaytimes[name] or 0) - playtime
		end
		table.insert(
			rows,
			kind .. "  ·  " .. (if not left then "—" elseif left <= 0 then ready else format(math.ceil(left)))
		)
	end
	return table.concat(rows, "\n")
end

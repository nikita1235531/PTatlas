-- Thirty two-minute buckets, newest on the right. A purchase never counts as income.
return function()
	const values = table.create(30, 0)
	local last: number? = nil

	const function record(elapsed: number, delta: number)
		const bucket = math.floor(elapsed / 120)
		const steps = math.min(30, bucket - (last or bucket))
		if steps > 0 then
			table.move(values, steps + 1, 30, 1)
			for i = 31 - steps, 30 do values[i] = 0 end
		end
		last = bucket
		values[30] += math.max(0, delta)
		return values
	end

	const function reset()
		last = nil
		for i = 1, 30 do values[i] = 0 end
	end
	return {Record = record, Reset = reset}
end

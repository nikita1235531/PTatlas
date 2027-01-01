export type Entry = {
	read Pos: Vector3,
	read End: number,
	RetryAt: number,
	--- Something is between the player and the token, so it needs a route.
	Blocked: boolean,
}

export type Session = {
	read Center: Vector3,
	read Range: number,
	read Tokens: { [number]: Entry? },
	LastSpawn: number?,
	Collected: number,
	Missed: number,
}

local session: Session?

--- Remembers every token that appears near a point until the server says what happened to it.
const function Begin(center: Vector3, range: number): Session
	const new: Session = {
		Center = center,
		Range = range,
		Tokens = {},
		Collected = 0,
		Missed = 0,
	}
	session = new
	return new
end

const function Finish()
	session = nil
end

const function Spawned(id: number, pos: Vector3, seconds: number?)
	const current = session
	if not current then return end
	if (pos - current.Center).Magnitude > current.Range then
		current.Tokens[id] = nil
		return
	end

	const now = os.clock()
	current.LastSpawn = now
	current.Tokens[id] = {
		Pos = pos,
		End = if seconds then now + seconds else math.huge,
		RetryAt = 0,
		Blocked = false,
	}
end

const function Removed(id: number, collected: boolean)
	const current = session
	if not current or not current.Tokens[id] then
		return
	end

	current.Tokens[id] = nil
	if collected then
		current.Collected += 1
	else
		current.Missed += 1
	end
end

return {
	Begin = Begin,
	Finish = Finish,
	Spawned = Spawned,
	Removed = Removed,
}

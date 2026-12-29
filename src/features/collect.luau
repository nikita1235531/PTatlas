const Watch = require("@s/features/token_watch")
const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Context = State.Context

const Services = require("@s/services")
const Player = Services.LocalPlayer
const Heartbeat = Services.RunService.Heartbeat
const WaitWhile = Services.WaitWhile

const Remotes = require("@s/remotes")
const Movement = require("@s/movement")
const Jump = require("@s/movement/walk").Jump
const GetPath = require("@s/movement/pathfinding").GetPath

const FIRST_SECONDS = 8
const QUIET_SECONDS = 3
const ROUTE_DISTANCE = 30

const function retry_delay(): number
	return 0.5 + Player:GetNetworkPing() * 2
end

const function flat_distance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

--- Walks to a spot next to `pos`. Never resets the character when there is no way.
const function walk_near(pos: Vector3): boolean
	const path = GetPath(State.Root.Position, pos, StateConfig.cannon, StateConfig.jump_shortcuts)
	return path ~= nil and Movement.Move(pos, nil, path, true)
end

--- The closest place to stand for something at `pos`, nil when walking can't get there.
const function StandFor(pos: Vector3): Vector3?
	const path = GetPath(Player.SpawnPos.Value.Position, pos, StateConfig.cannon, StateConfig.jump_shortcuts)
	const node = if path then path[#path - 1] else nil
	return if node then node.Position else nil
end

const function All(session: Watch.Session, home: Vector3, max_seconds: number): boolean
	const start = os.clock()


	while os.clock() - start < max_seconds do
		if not State.Active or not StateConfig.autofarm then
			return false
		end

		if State.Humanoid.Health <= 0 or Context.Cancelled or Context.Cancelled2 then
			return false
		end
		const now = os.clock()
		const pos = State.Root.Position
		local id: number?, best: Watch.Entry?
		local best_distance = math.huge

		for token_id, entry in session.Tokens do
			if now >= entry.End then
				Watch.Removed(token_id, false)
				continue
			end

			const distance = (entry.Pos - pos).Magnitude
			if now >= entry.RetryAt and distance < best_distance then
				id, best, best_distance = token_id, entry, distance
			end
		end

		if not next(session.Tokens) then
			const last = session.LastSpawn
			if now - (last or start) > (if last then QUIET_SECONDS else FIRST_SECONDS) then
				break
			end
		end

		--a cutscene holds the player
		const target, target_id = best, id
		if not target or not target_id or Remotes.IsPlayerFrozen() then
			Heartbeat:Wait()
			continue
		end

		if target.Blocked or best_distance > ROUTE_DISTANCE then
			target.Blocked = false
			if not walk_near(target.Pos) then
				Heartbeat:Wait()
			end
		end

		if not Movement.FarmParticle(target.Pos, 3.5, session.Tokens :: any, target_id) and session.Tokens[target_id] then
			target.Blocked = not Context.Cancelled and not Context.Cancelled2
			if target.Blocked then
				Jump()
			end
			Heartbeat:Wait()
		else
			target.RetryAt = os.clock() + retry_delay()
		end
	end

	return not next(session.Tokens)
end

return {
	StandFor = StandFor,
	All = All,
}

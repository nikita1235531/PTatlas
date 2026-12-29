-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only
-- Adapted from Atlas BSS 3830876 for PTatlas.
const State = require("@s/state")
const Remotes = require("@s/remotes")
const FormatTime = require("@s/utils/format").FormatTime

const text = require("@s/library/preferences").Text
const NAME = "Gingerbread House"

--- Uses the same formula as the game, times are in playtime
return function()
	const notify = assert(State.Notify)
	const data = Remotes.Cache()

	const toy = workspace.Toys:FindFirstChild(NAME)
	const cooldown = if toy then toy:FindFirstChild("PlaytimeCooldown") else nil
	const reqs = if toy then toy:FindFirstChild("Requirements") else nil
	const playtime = Remotes.StatTools.GetTotalPlaytime(data, true)

	if not cooldown or not cooldown:IsA("NumberValue") or cooldown.Value <= 0 or not reqs or not playtime then
		notify(NAME, text("Could not be checked"), { Type = "error" })
		return
	end

	if not Remotes.StatTools.CheckReqs(data, require(reqs)) then
		notify(NAME, text("It is not built yet"))
		return
	end

	const elapsed = playtime - (if data.ToyPlaytimes then data.ToyPlaytimes[NAME] or 0 else 0)
	if elapsed < cooldown.Value then
		notify(NAME, `{text("Ready in")} {FormatTime(cooldown.Value - elapsed)}`)
		return
	end

	const last = (data.SystemTimes or {}).GingerbreadPlaytime or playtime
	const bears = (playtime - last + 10) / cooldown.Value + ((data.Totals or {}).GBCRem or 0)
	--it always gives at least one
	const ready = math.max(bears // 1, 1)
	const next_bear = FormatTime(math.ceil((ready + 1 - bears) * cooldown.Value - 1e-7))

	notify(NAME, `{text("Gingerbread Bears ready")}: {ready}\n{text("Next one in")} {next_bear}`)
end

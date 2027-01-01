const Manager = require("@s/core/manager")
const Session = require("@s/features/ai/session")
const Analytics = require("@s/features/ai/analytics")
const State = require("@s/state")
const Types = require("@s/types")
const StateConfig = require("@s/core/config").State

const Inside = require("@s/features/atlas/inside")
const CheckRange = require("@s/tasks/farm/check_range")
const FindField = require("@s/movement/field").Find

const StateHooks = require("@s/listeners/state")
const Hooks = StateHooks.List
const Items = StateHooks.Items

const Fields = Items.Field
const TokensIdMap = Items.TokensIdMap

const clock = os.clock
const Catalog = require("@s/utils/constants/priority_tokens")

const buff_tokens: { read [string]: string? } = {
	["rbxassetid://1629649299"] = "Focus",
	["rbxassetid://1472256444"] = "Baby Love",
	["rbxassetid://4097473201"] = "Dark Heat",
	["rbxassetid://253828517"] = "Melody",
	["rbxassetid://4528208186"] = "Flame Fuel",
	["rbxassetid://8173559749"] = "Precision",
	["rbxassetid://1442859163"] = "Red Boost",
	["rbxassetid://1442863423"] = "Blue Boost",
}

const Events = require("@s/remotes").Events
const Watch = require("@s/features/token_watch")
const Recorder = require("@s/features/recorder")
const func = getconnections(Events.CollectibleEvent.OnClientEvent)[1].Function
local original: (...unknown) -> ...unknown

const function removeToken(id)
	const token = TokensIdMap[id]
	if not token then return end
	TokensIdMap[id] = nil
	token.Bucket1[id] = nil
	const secondary = token.Bucket2
	if secondary then secondary[id] = nil end
end

const function on_event(name: string, t: unknown): ...unknown
	if name == "Spawn" then
		const data = t :: Types.TokenSpawnData
		const dur, pos, id = data.Dur, data.Pos, data.ID
		local icon = data.Icon
		const rainbow = data.Rainbow

		if not dur or not pos or not id or not icon then
			return original(name, data)
		end

		-- The same asset can arrive as an asset URL or an rbxassetid.
		const asset = icon:match("[?&]id=(%d+)") or icon:match("^(%d+)$")
		if asset then icon = "rbxassetid://" .. asset end
		const field = FindField(pos) or "None"
		Watch.Spawned(id,pos,dur)
		if field == State.FieldName then Recorder.TokenSpawned(id,icon,pos) end
		const field_bucket = Fields[field]

		-- An ID can be reused before Collect, even in the same bucket.
		removeToken(id)
		if field_bucket then
			const kind = Catalog.Discover(icon)
			const rare = kind and Catalog.Always[kind] ~= nil
			local bucket1: Types.TokenBucket
			local bucket2: Types.TokenBucket?

			if icon == "rbxassetid://1472135114" or icon == "rbxassetid://2028574353" then
				const target_bucket = field_bucket.TreatToken
				target_bucket[id] = pos
				bucket1 = target_bucket
			elseif icon == "rbxassetid://1629547638" then
				const target_bucket = field_bucket.TokenLink
				target_bucket[id] = pos
				bucket1 = target_bucket
			else
				const buff_name = buff_tokens[icon]
				if buff_name then
					const target_bucket = field_bucket.BuffToken
					target_bucket[id] = { Pos = pos, Name = buff_name }
					bucket1 = target_bucket
				else
					if rainbow or rare then
						const prio_bucket = field_bucket.PriorityToken
						const loot_bucket = field_bucket.PriorityTokenLoot
						prio_bucket[id] = pos
						loot_bucket[id] = pos
						bucket1 = prio_bucket
						bucket2 = loot_bucket
					else
						const token_bucket = field_bucket.Token
						token_bucket[id] = pos
						bucket1 = token_bucket
					end
				end
			end

			if field and StateConfig.ai_enabled and StateConfig.forecast_spawns and field==State.FieldName then
				Session.Observe(field,pos,clock())
			end
			TokensIdMap[id] = {
				Born = clock(),
				Field = field,
				Position = pos,
				Icon = icon,
				End = clock() + dur,
				PriorityName = kind,
				Rare = rare,
				Bucket1 = bucket1,
				Bucket2 = bucket2,
			}
			-- Interrupt only an idle field walk, never an active pickup or boss route.
			const context = State.Context
			if State.Task2 and State.Task2.Name == "flower" and State.FieldName == field
				and Inside(context, State, pos)
				and (not context.BalloonFarm or require("@s/features/ai/under")(pos))
				and (context.IgnoreHeight or State.Root and math.abs(State.Root.Position.Y - pos.Y) <= 6)
				and (not (context.CenterFarm or context.XFlame) or CheckRange(pos, context.Origin, context.Range))
				and (bucket1 ~= field_bucket.TreatToken or StateConfig.honey_tokens or State.Context.Loot2) then
				Manager.CancelTask2("token")
			end
		end

		if not StateConfig.hide_tokens or StateConfig.hide_honey_tokens and icon ~= "rbxassetid://1472135114" then
			return original(name, data)
		end
	elseif name == "Collect" then
		const data = t :: Types.TokenCollectData
		const id = data.ID
		if State.Night and TokensIdMap[id] then State.Night.tokens+=1 end
		Watch.Removed(id,true)
		if State.Root then Recorder.TokenGone(id,true,State.Root.Position) end
		const token = TokensIdMap[id]

		if token then
			token.Collected = true
			Session.Collect(token,os.time())
			if State.WrappedPickup then State.WrappedPickup(token) end
			if StateConfig.autofarm and token.Field and token.Field == State.FieldName then
				Analytics.Token(os.time(), token.Field, true)
			end
			removeToken(id)
		end
	elseif name == "Destroy" and type(t)=="number" then
		Watch.Removed(t,false)
		if State.Root then Recorder.TokenGone(t,false,State.Root.Position) end
		removeToken(t)
	end

	if name ~= "Spawn" then
		return original(name, t)
	end
end

if func then
	original = hookfunction(func, newcclosure(on_event))
	Hooks[func] = true
end
return true

const Listeners = require("@s/core/listeners")
const Services = require("@s/services")
const Runes = require("@s/features/runes")
const ReplicatedStorage: any = Services.ReplicatedStorage

--from pressing the rune until the minigame is there
const OWN_SECONDS = 300
const DEFAULT_SECONDS = 180

export type Pulse = { read Start: number, read End: number }
export type Wave = {
	read From: Vector3,
	read Dir: Vector3,
	read Dist: number,
	read Speed: number,
	read Start: number,
}

--- What the server tells about a minigame that can not be seen in the workspace.
export type Info = {
	read Field: string,
	Centre: Vector3?,
	End: number,
	Status: string?,
	TokenPos: Vector3?,
	TokenUp: boolean?,
	Pulses: { [number]: Pulse? },
	Waves: { [number]: Wave? },
}

const infos: { [string]: Info } = {}
const mine: { [string]: number? } = {}

const function new_info(field: string): Info
	const info: Info = {
		Field = field,
		End = workspace:GetServerTimeNow() + DEFAULT_SECONDS,
		Pulses = {},
		Waves = {},
	}
	infos[field] = info
	return info
end

const function Get(field: string): Info
	return infos[field] or new_info(field)
end

const function num(value: unknown, default: number): number
	return if type(value) == "number" then value else default
end

const function on_start(field: string, data: any): Info
	const info = new_info(field)
	const now = workspace:GetServerTimeNow()
	info.End = num(data.EndTime, now + num(data.TimeLeft, DEFAULT_SECONDS))
	if typeof(data.Centre) == "Vector3" then
		info.Centre = data.Centre
	end
	return info
end

const function on_bamboo(data: any)
	if type(data) ~= "table" then
		return
	end
	if data.Action == "Start" then
		const info = on_start("Bamboo Field", data)
		info.Status = if type(data.Status) == "string" then data.Status else "Locked"
		info.TokenUp = data.TokenUp ~= false
		const above = if info.Centre then info.Centre + Vector3.new(0, 31, 0) else nil
		info.TokenPos = if typeof(data.TokenPos) == "Vector3" then data.TokenPos else above
	elseif data.Action == "State" then
		const info = Get("Bamboo Field")
		if type(data.Status) == "string" then
			info.Status = data.Status
		end
		info.TokenUp = info.TokenUp or data.TokenUp == true
	end
end

const function on_bramble(data: any)
	if type(data) ~= "table" then
		return
	end
	const action = data.Action

	if action == "Start" then
		on_start("Rose Field", data)
	elseif action == "ThornPulse" and type(data.Bramble) == "number" and type(data.Start) == "number" then
		const length = num(data.Warn, 0.5) + num(data.Out, 0.1) + num(data.Hold, 0.2) + num(data.Back, 0.1)
		Get("Rose Field").Pulses[data.Bramble] = {
			Start = data.Start + num(data.Warn, 0.5),
			End = data.Start + length,
		}
	elseif action == "Wave" and type(data.ID) == "number" then
		if
			typeof(data.From) == "Vector3"
			and typeof(data.Dir) == "Vector3"
			and type(data.Dist) == "number"
			and type(data.Speed) == "number"
			and type(data.Start) == "number"
		then
			const dir = Vector3.new(data.Dir.X, 0, data.Dir.Z)
			if dir.Magnitude > 0.01 then
				Get("Rose Field").Waves[data.ID] = {
					From = data.From,
					Dir = dir.Unit,
					Dist = data.Dist,
					Speed = math.max(1, data.Speed),
					Start = data.Start,
				}
			end
		end
	end
end

const function on_sunflower(data: any)
	if type(data) == "table" and data.Action == "Start" then
		on_start("Sunflower Field", data)
	end
end

--- Remembers that the anomaly in this field was started by the player.
const function SetMine(field: string)
	mine[field] = os.clock()
end

--- Also counts runes that were opened by hand.
const function on_activated(data: any)
	if type(data) ~= "table" or data.UserId ~= Services.LocalPlayer.UserId then
		return
	end
	const pos = if typeof(data.Base) == "CFrame" then data.Base.Position else data.To
	const field = if typeof(pos) == "Vector3" then Runes.NearestField(pos) else nil
	if field then
		SetMine(field)
	end
end

const handlers: { [string]: (data: any) -> () } = {
	BambooMinigameEvent = on_bamboo,
	BrambleAnomalyEvent = on_bramble,
	SunflowerBeamsAnomalyEvent = on_sunflower,
	RuneActivatedEvent = on_activated,
}

const function Start()
	for name, fn in handlers do
		const event = ReplicatedStorage.Events:FindFirstChild(name)
		if event and not Listeners.Get(name) then
			Listeners.Add(name, event.OnClientEvent:Connect(fn))
		end
	end
end

const function IsMine(field: string): boolean
	const at = mine[field]
	return at ~= nil and os.clock() - at < OWN_SECONDS
end

return {
	Get = Get,
	Start = Start,
	SetMine = SetMine,
	IsMine = IsMine,
}

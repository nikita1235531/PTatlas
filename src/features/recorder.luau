--writes down what happens while testing, only on this computer. Everything here does nothing while it is off
const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer

const FOLDER = "Universe/test"
const WRITE_SECONDS = 20
const MAX_FILE_BYTES = 2e6
const MAX_FILES = 6
const TOKEN_REACH = 14

export type TokenCount = { Seen: number, Got: number, Missed: number }
type Token = { Icon: string, Pos: Vector3 }

const Data = {
	On = false,
	Start = 0,
	--- Tokens in the field that is farmed, by the number in their icon.
	Tokens = {} :: { [string]: TokenCount? },
	Effects = {} :: { [string]: number? },
	Events = {} :: { [string]: number? },
	--- The last warnings, with how often they came.
	Warnings = {} :: { [string]: number? },
}

const names = { Player.Name, Player.DisplayName }
local lines: { string } = {}
local file: string?
local file_bytes = 0
local next_write = 0
local tokens: { [number]: Token? } = {}

--- No file has the name of the player in it.
const function clean(text: string): string
	for _, name in names do
		if #name > 2 then
			text = string.gsub(text, (string.gsub(name, "%p", "%%%0")), "me")
		end
	end
	return text
end

const function new_file()
	if not isfolder("Universe") then
		makefolder("Universe")
	end
	if not isfolder(FOLDER) then
		makefolder(FOLDER)
	end

	--only ever deletes its own oldest files
	const own: { string } = {}
	for _, path in listfiles(FOLDER) do
		if string.match(path:gsub("\\", "/"), "/record_%d+%.jsonl$") then
			table.insert(own, path)
		end
	end
	table.sort(own)
	for i = 1, #own - MAX_FILES + 1 do
		delfile(own[i])
	end

	file = `{FOLDER}/record_{math.floor(workspace:GetServerTimeNow())}.jsonl`
	file_bytes = 0
end

const function Write()
	next_write = os.clock() + WRITE_SECONDS
	if #lines == 0 then
		return
	end
	const text = table.concat(lines, "\n") .. "\n"
	lines = {}
	pcall(function()
		if not file or file_bytes > MAX_FILE_BYTES then
			new_file()
		end
		const path = file :: string
		if isfile(path) then
			appendfile(path, text)
		else
			writefile(path, text)
		end
		file_bytes += #text
	end)
end

const function Event(kind: string, fields: { [string]: any }?)
	if not Data.On then
		return
	end
	Data.Events[kind] = (Data.Events[kind] or 0) + 1

	const line: { [string]: any } = fields or {} :: any
	line.K = kind
	line.T = math.floor((os.clock() - Data.Start) * 10) / 10
	const ok, text = pcall(HttpService.JSONEncode, HttpService, line)
	if ok then
		table.insert(lines, clean(text))
	end
	if os.clock() >= next_write then
		Write()
	end
end

--- A line of the console. Warnings are counted, the rest is only written down.
const function Line(text: string)
	if not Data.On then
		return
	end
	const kind, message = string.match(text, "%[(%a+)%] (.*)")
	if kind == "Warn" or kind == "Error" then
		const key = clean(string.sub(message or text, 1, 120))
		Data.Warnings[key] = (Data.Warnings[key] or 0) + 1
	end
	Event("console", { Text = string.sub(text, 1, 300) })
end

const function Effect(name: string)
	if Data.On then
		Data.Effects[name] = (Data.Effects[name] or 0) + 1
	end
end

const function TokenSpawned(id: number, icon: string, pos: Vector3)
	if not Data.On then
		return
	end
	const number = string.match(tostring(icon), "%d+") or tostring(icon)
	tokens[id] = { Icon = number, Pos = pos }
	const count = Data.Tokens[number] or { Seen = 0, Got = 0, Missed = 0 }
	count.Seen += 1
	Data.Tokens[number] = count
end

--- `at` is where the player is. One that is collected far away was not collected by walking to it.
const function TokenGone(id: number, collected: boolean, at: Vector3)
	const token = tokens[id]
	if not token then
		return
	end
	tokens[id] = nil
	const count = Data.Tokens[token.Icon]
	if not count then
		return
	end
	if collected and (token.Pos - at).Magnitude < TOKEN_REACH then
		count.Got += 1
	elseif not collected then
		count.Missed += 1
	end
end

const function Reset()
	Data.Start = os.clock()
	table.clear(Data.Tokens)
	table.clear(Data.Effects)
	table.clear(Data.Events)
	table.clear(Data.Warnings)
	tokens = {}
	lines = {}
	file = nil
end

return {
	Data = Data,
	Folder = FOLDER,
	Clean = clean,
	Event = Event,
	Line = Line,
	Effect = Effect,
	TokenSpawned = TokenSpawned,
	TokenGone = TokenGone,
	Write = Write,
	Reset = Reset,
}

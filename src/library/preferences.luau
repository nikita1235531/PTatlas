const Storage = require("@s/core/storage").Folder
-- Local display preferences stay separate from gameplay profiles and their exports.
const Http = require("@s/services").HttpService
const Ru = require("@s/library/ru")
const path = Storage .. "/_pt_ui.json"
const pins: {string} = {}
local extra = {}
local english = false
local windowSize: Vector2? = nil
const changed = Instance.new("BindableEvent")

pcall(function()
	if not isfile(path) then return end
	const data = Http:JSONDecode(readfile(path))
	if type(data.extra)=="table" then
		for key,value in data.extra do
			if type(key)~="string" then continue end
			if key=="mainPos" or key=="hudPos" or key=="mobilePos" or key:sub(1,7)=="window:" then
				if type(value)~="table" or #value~=4 then continue end
				local valid=true
				for i=1,4 do
					if type(value[i])~="number" or not (math.abs(value[i])<=1000000) then valid=false break end
				end
				if not valid then continue end
			end
			extra[key]=value
		end
	end
	english = data.english == true
	const w, h = data.width, data.height
	if type(w) == "number" and type(h) == "number" and w >= 1 and h >= 1 and w <= 1000000 and h <= 1000000 then
		windowSize = Vector2.new(math.round(w), math.round(h))
	end
	if type(data.pins) == "table" then
		for _, id in ipairs(data.pins) do
			if type(id) == "string" and not table.find(pins, id) then
				table.insert(pins, id)
				if #pins == 3 then break end
			end
		end
	end
end)

const function save(language: boolean?)
	if language ~= nil then changed:Fire(language) end
	const ok = pcall(function()
		if not isfolder(Storage) then makefolder(Storage) end
		const size = windowSize
		writefile(path, Http:JSONEncode({
			english = english,
			extra = extra,
			pins = pins,
			width = if size then size.X else nil,
			height = if size then size.Y else nil,
		}))
	end)
	if not ok then warn("Universe: UI preferences are available only for this session") end
end

const function translate(key: string): string
	return if english then key else Ru(key)
end

const function watch(owner: Instance, refresh: () -> (), includePins: boolean?)
	const connection = changed.Event:Connect(function(language)
		if language or includePins then refresh() end
	end)
	owner.Destroying:Once(function() connection:Disconnect() end)
	refresh()
end

const function bind(label: TextLabel | TextButton, key: string)
	watch(label, function() label.Text = translate(key) end)
end

return {
	Extra = extra, Save = function() save(nil) end,
	Text = translate,
	Bind = bind,
	Watch = watch,
	Pins = pins,
	WindowSize = function(): Vector2
		return windowSize or Vector2.new(800, 498)
	end,
	SetWindowSize = function(size: Vector2?)
		if size ~= windowSize then
			windowSize = size
			save(nil)
		end
	end,
	English = function() return english end,
	ToggleLanguage = function()
		english = not english
		save(true)
	end,
	TogglePin = function(id: string)
		const position = table.find(pins, id)
		if position then
			table.remove(pins, position)
		else
			if #pins == 3 then table.remove(pins, 1) end
			table.insert(pins, id)
		end
		save(false)
	end,
}

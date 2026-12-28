-- Local display preferences stay separate from gameplay profiles and their exports.
const Http = require("@s/services").HttpService
const Ru = require("@s/library/ru")
const path = "atlas/_pt_ui.json"
const pins: {string} = {}
local english = false
const changed = Instance.new("BindableEvent")

pcall(function()
	if not isfile(path) then return end
	const data = Http:JSONDecode(readfile(path))
	english = data.english == true
	if type(data.pins) == "table" then
		for _, id in ipairs(data.pins) do
			if type(id) == "string" and not table.find(pins, id) then
				table.insert(pins, id)
				if #pins == 3 then break end
			end
		end
	end
end)

const function save(language: boolean)
	changed:Fire(language)
	const ok = pcall(function()
		if not isfolder("atlas") then makefolder("atlas") end
		writefile(path, Http:JSONEncode({english = english, pins = pins}))
	end)
	if not ok then warn("PTatlas: UI preferences are available only for this session") end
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
	Text = translate,
	Bind = bind,
	Watch = watch,
	Pins = pins,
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

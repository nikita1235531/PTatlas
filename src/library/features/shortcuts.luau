local P = require("@s/library/preferences")
local C = require("@s/core/config")
local input = require("@s/services").UserInputService
local function notify(s)
	local send = require("@s/state").Notify
	if send then
		send("Studio", s)
	end
end
local active
local names = {}
local bindings = if type(P.Extra.keys) == "table" then P.Extra.keys else {}
P.Extra.keys = bindings
local function show(message)
	local update = C.GetUpdateEvent("studio_binding")
	if update then
		update(message)
	end
end
local function attach(row, id, title)
	names[id] = title
	row.InputBegan:Connect(function(event)
		if event.UserInputType ~= Enum.UserInputType.MouseButton2 then
			return
		end
		if
			(input:IsKeyDown(Enum.KeyCode.LeftAlt) or input:IsKeyDown(Enum.KeyCode.RightAlt))
			and type(C.Values[id]) == "boolean"
		then
			active = id
			notify(P.Text(title) .. "  ·  F1–F3, F5, F9–F12, Num 0–9")
			task.delay(8, function()
				if active == id then
					active = nil
				end
			end)
			return
		end
		P.TogglePin(id)
		notify((if table.find(P.Pins, id) then "★  " else "☆  ") .. P.Text(title))
	end)
end
local function init(ui)
	local function summary()
		local rows = {}
		for k, id in bindings do
			if names[id] then
				table.insert(rows, k .. "  ·  " .. P.Text(names[id]))
			end
		end
		table.sort(rows)
		show(if #rows > 0 then table.concat(rows, "\n") else "—")
	end

	C.OnChange("studio_unbind", function()
		table.clear(bindings)
		P.Save()
		summary()
	end)
	local conn = input.InputBegan:Connect(function(event, processed)
		if event.UserInputType ~= Enum.UserInputType.Keyboard or input:GetFocusedTextBox() then
			return
		end
		local key = event.KeyCode.Name
		if active then
			local id = active
			active = nil
			if key == "Escape" then
				return
			end
			if not (key:match("^F[12359]$") or key:match("^F1[012]$") or key:match("^Keypad%d$")) then
				notify("F1–F3, F5, F9–F12, Num 0–9")
				return
			end
			for k, v in bindings do
				if v == id then
					bindings[k] = nil
				end
			end
			bindings[key] = id
			P.Save()
			summary()
			notify(key .. "  ·  " .. P.Text(names[id]))
		elseif not processed and bindings[key] and names[bindings[key]] then
			local id = bindings[key]
			if type(C.Values[id]) == "boolean" then
				C.Set(id, not C.Values[id])
			end
		end
	end)
	ui.Screen.Destroying:Once(function()
		conn:Disconnect()
	end)
	summary()
end
return { Attach = attach, Init = init, Names = names }

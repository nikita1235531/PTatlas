local policy = require("@s/checks/key_policy")
local url = "https://raw.githubusercontent.com/nikita1235531/PTatlas/main/keys.json"
local messages = {
	account = "Ключ привязан к другому аккаунту Roblox",
	device = "Ключ привязан к другому устройству",
	unavailable = "Идентификатор устройства недоступен",
	invalid = "Ключ не совпадает. Скопируй его целиком",
	missing = "Ключ не найден в реестре или отозван",
	expired = "Срок действия ключа истёк",
	network = "Не удалось загрузить список. Повтори попытку",
	hash = "Для проверки нужен SHA-256 (crypt.hash)",
}

-- Some runtimes silently accept reversed arguments and hash the algorithm name.
-- Select a provider only after a SHA-256 known-answer check.
local provider
local function hexHash(fn, input)
	local ok, value = pcall(fn, input)
	if not ok or type(value) ~= "string" then return nil end
	if #value == 64 and value:match("^%x+$") then return value:lower() end
	if #value == 32 then
		return (value:gsub(".", function(c) return string.format("%02x", string.byte(c)) end))
	end
	return nil
end

local function digest(key)
	if provider then return hexHash(provider, key) end
	local api = crypt or (syn and syn.crypt)
	local candidates = {}
	if api and api.hash then
		for _, algo in {"sha256", "sha-256"} do
			table.insert(candidates, function(input) return api.hash(input, algo) end)
			table.insert(candidates, function(input) return api.hash(algo, input) end)
		end
	end
	table.insert(candidates, function(input)
		return game:GetService("EncodingService"):ComputeStringHash(input, Enum.HashAlgorithm.Sha256)
	end)
	for _, fn in candidates do
		if hexHash(fn, "abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" then
			provider = fn
			return hexHash(fn, key)
		end
	end
	return nil
end

-- Scope the device code to the supplied key. Never send or store the raw identifier.
local function deviceCode(key)
	local ok, raw = pcall(function()
		return gethwid()
	end)
	if not ok or type(raw) ~= "string" or not raw:match("%S") then
		ok, raw = pcall(function()
			return game:GetService("RbxAnalyticsService"):GetClientId()
		end)
	end
	if not ok or type(raw) ~= "string" or not raw:match("%S") then
		return nil
	end
	local value = digest("Universe/device/v1/" .. key .. "/" .. raw)
	return if value then value:sub(1, 24) else nil
end

local function binding(key, id)
	local code = deviceCode(key)
	if not code then
		return nil
	end
	return digest("UNI-device:" .. id .. ":" .. code)
end

local licenseEndpoint = ""
local function verify(input,userId)
	local key, id = policy.parse(input)
	if not key then
		return "invalid"
	end
	local hash = digest(key)
	if not hash then
		return "hash"
	end
	local function accountCode()
		if type(userId)~="number" or userId<=0 or userId%1~=0 then return nil end
		return digest("UNI-account:" .. id .. ":" .. string.format("%.0f",userId))
	end
	if licenseEndpoint ~= "" then
		local send = request or http_request
		if not send or not licenseEndpoint:match("^https://") then
			return "network"
		end
		local http = game:GetService("HttpService")
		local response = send({
			Url = licenseEndpoint,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = http:JSONEncode({ id = id, digest = hash, device = binding(key, id), account = accountCode() }),
		})
		if response.StatusCode ~= 200 then
			return "network"
		end
		local data = http:JSONDecode(response.Body)
		if
			data.status == "expired"
			or data.status == "invalid"
			or data.status == "account"
			or data.status == "device"
			or data.status == "unavailable"
		then
			return data.status
		end
		if data.status == "ok" and type(data.expires) == "number" and data.expires >= 0 then
			return "ok", data.expires
		end
		return "network"
	end
	local function readRegistry(version)
		local raw = game:HttpGet(url .. "?v=" .. version, true)
		return game:GetService("HttpService"):JSONDecode(raw)
	end
	local records = readRegistry(tostring(math.floor(os.time() / 60)))
	if type(records) == "table" and records[id] == nil then
		-- A key issued this minute may be missing from the shared cached response.
		-- Do not put the key, ID or account in the request URL.
		records = readRegistry(tostring(os.time()) .. "-" .. tostring(math.random(100000, 999999)))
	end
	if type(records) ~= "table" then return "network" end
	local entry = records[id]
	if entry == nil then return "missing" end
	local device = if type(entry) == "table" and entry.device ~= nil then binding(key, id) else nil
	local account = if type(entry)=="table" and entry.account ~= nil then accountCode() else nil
	if type(entry)=="table" and entry.account ~= nil and not account then return "hash" end
	local result = policy.check(records, id, hash, os.time(), device, account)
	return result, if result == "ok" then records[id].expires else nil
end

return function(player)
	local tweens = game:GetService("TweenService")
	local rgb = Color3.fromRGB
	local white, muted, accent = rgb(245, 247, 255), rgb(167, 178, 205), rgb(151, 165, 255)
	local function animate(object, props, duration)
		tweens
			:Create(object, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
			:Play()
	end
	local function box(parent, class, name, x, y, w, h, color, radius)
		local obj = Instance.new(class)
		obj.Name = name
		obj.Position = UDim2.fromOffset(x, y)
		obj.Size = UDim2.fromOffset(w, h)
		obj.BorderSizePixel = 0
		obj.BackgroundTransparency = color and 0 or 1
		if color then
			obj.BackgroundColor3 = color
		end
		if radius then
			Instance.new("UICorner", obj).CornerRadius = UDim.new(0, radius)
		end
		obj.Parent = parent
		return obj
	end
	local function text(parent, class, name, x, y, w, h, value, size, color, bg)
		local item = box(parent, class, name, x, y, w, h, bg, bg and 11)
		item.Text = value
		item.TextColor3 = color
		item.TextSize = size
		item.Font = Enum.Font.GothamMedium
		if class ~= "TextButton" then
			item.TextXAlignment = Enum.TextXAlignment.Left
		end
		return item
	end
	local function gradient(obj, a, b, angle)
		local g = Instance.new("UIGradient", obj)
		g.Color = ColorSequence.new(a, b)
		g.Rotation = angle
	end
	local gui = Instance.new("ScreenGui")
	gui.Name = "UniverseAccess"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 10000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	local shade = box(gui, "Frame", "Backdrop", 0, 0, 0, 0, rgb(4, 7, 18))
	shade.Size = UDim2.fromScale(1, 1)
	shade.BackgroundTransparency = 1
	shade.Active = true
	local panel = box(shade, "Frame", "Card", 0, 0, 420, 342, white, 22)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 16)
	local scale = Instance.new("UIScale", panel)
	gradient(panel, rgb(33, 39, 70), rgb(12, 16, 30), 65)
	Instance.new("UIStroke", panel).Color = rgb(74, 83, 128)
	local random = Random.new(124)
	for i = 1, 16 do
		local star = box(
			panel,
			"Frame",
			"Star",
			random:NextInteger(210, 344),
			random:NextInteger(10, 78),
			i % 3 + 1,
			i % 3 + 1,
			white,
			3
		)
		star.BackgroundTransparency = 0.4 + i % 5 * 0.1
		if i <= 4 and not game:GetService("GuiService").ReducedMotionEnabled then
			tweens
				:Create(
					star,
					TweenInfo.new(1 + i * 0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
					{ BackgroundTransparency = 0.95 }
				)
				:Play()
		end
	end
	local logo = require("@s/library/elements/logo")(panel, 40)
	logo.Position = UDim2.fromOffset(24, 22)
	local title = text(panel, "TextLabel", "Title", 76, 21, 230, 42, "Universe · K4", 23, white)
	title.Font = Enum.Font.GothamBold
	local cancel = text(panel, "TextButton", "Close", 356, 22, 40, 40, "×", 25, muted, rgb(42, 49, 78))
	text(panel, "TextLabel", "Label", 24, 80, 240, 22, "Roblox ID · " .. tostring(player.UserId), 14, white)
	local copyDevice = text(panel, "TextButton", "DeviceCode", 267, 72, 129, 36, "Код HWID", 14, accent)
	local field = box(panel, "Frame", "Key", 24, 110, 372, 48, rgb(12, 16, 31), 12)
	local outline = Instance.new("UIStroke", field)
	local border = rgb(61, 72, 109)
	outline.Color = border
	local input = text(field, "TextBox", "Input", 14, 0, 258, 48, "", 14, white)
	input.ClearTextOnFocus = false
	input.ClipsDescendants = true
	input.TextTransparency = 1
	local mask = text(field, "TextLabel", "Mask", 14, 0, 258, 48, "UNI-…", 14, muted)
	mask.Active = false
	local toggle = text(field, "TextButton", "Reveal", 276, 0, 96, 48, "Показать", 14, accent)
	local hint = "Вставь ключ целиком, включая UNI-"
	local status = text(panel, "TextLabel", "Status", 25, 162, 370, 42, hint, 13, muted)
	status.TextWrapped = true
	local path = "Universe_" .. tostring(player.UserId) .. "_" .. require("@s/core/storage").Slot .. ".key"
	local available = type(readfile) == "function" and type(writefile) == "function"
	local saved, remember = false, false
	local option = text(panel, "TextButton", "Remember", 24, 209, 272, 35, "", 14, accent)
	option.TextXAlignment = Enum.TextXAlignment.Left
	local clear = text(panel, "TextButton", "Forget", 297, 209, 99, 35, "Удалить", 13, muted)
	text(
		panel,
		"TextLabel",
		"Privacy",
		24,
		242,
		372,
		20,
		if available
			then "Ключ сохраняется открытым текстом на устройстве"
			else "Сохранение на устройстве недоступно",
		12,
		muted
	)
	local function sync()
		option.Visible = available
		option.Text = (if remember then "●  " else "○  ") .. "Запомнить и входить автоматически"
		clear.Visible = saved
	end
	local function erase()
		local ok = pcall(function()
			if delfile then
				delfile(path)
			else
				writefile(path, "")
			end
		end)
		if ok then
			saved, remember = false, false
		end
		sync()
		return ok
	end
	local button = box(panel, "Frame", "Action", 24, 270, 372, 50, white, 11)
	local submit = text(button, "TextButton", "Submit", 0, 0, 372, 50, "Активировать", 16, white)
	submit.Font = Enum.Font.GothamBold
	gradient(button, rgb(77, 110, 241), rgb(115, 76, 237), 15)
	local done = Instance.new("BindableEvent")
	local closed, busy, revealed = false, false, false
	local attempt = 0
	local function finish(result)
		if closed then
			return
		end
		closed = true
		input.Text = ""
		done:Fire(result)
	end
	local function refresh()
		input.TextTransparency = revealed and 0 or 1
		mask.Visible = not revealed or input.Text == ""
		local _, id = policy.parse(input.Text)
		mask.Text = if id then "UNI-" .. id .. "-••••••" elseif input.Text == "" then "UNI-…" else string.rep("•", math.min(22, #input.Text))
		toggle.Text = revealed and "Скрыть" or "Показать"
	end
	input:GetPropertyChangedSignal("Text"):Connect(function()
		refresh()
		if not busy then
			status.Text, status.TextColor3 = hint, muted
		end
	end)
	if available then
		local ok, value = pcall(readfile, path)
		if ok and type(value) == "string" and policy.parse(value) then
			saved, remember = true, true
			input.Text = value
			refresh()
			status.Text = "Автовход через 2 с · коснись поля для отмены"
		end
	end
	sync()
	option.Activated:Connect(function()
		if busy then
			return
		end
		if remember and saved then
			if not erase() then
				status.Text = "Не удалось удалить файл"
			end
		else
			remember = not remember
			sync()
		end
	end)
	clear.Activated:Connect(function()
		if busy then
			return
		end
		if erase() then
			input.Text = ""
		else
			status.Text = "Не удалось удалить файл"
		end
	end)
	copyDevice.Activated:Connect(function()
		if closed or busy then
			return
		end
		local key, id = policy.parse(input.Text)
		if not key then
			status.Text = "Сначала вставь свой ключ"
			return
		end
		local code = deviceCode(key)
		if not code then
			status.Text = messages.unavailable
			return
		end
		local token = id .. "-" .. code
		local copied = type(setclipboard) == "function" and pcall(setclipboard, token)
		status.TextColor3 = accent
		status.Text = if copied
			then "Код HWID скопирован · передай его владельцу"
			else token
	end)
	toggle.Activated:Connect(function()
		if busy then
			return
		end
		revealed = not revealed
		refresh()
	end)
	local auto = saved
	input.Focused:Connect(function()
		auto = false
		if not busy then status.Text = hint end
		animate(outline, { Color = accent })
	end)
	local function activate()
		auto = false
		if closed or busy then
			return
		end
		local value = policy.parse(input.Text)
		if not value then
			status.Text, status.TextColor3 =
				"Проверь формат ключа. Он должен начинаться с UNI-.",
				rgb(255, 154, 165)
			return
		end
		busy = true
		revealed = false
		refresh()
		input.TextEditable = false
		submit.Text = "Проверка…"
		status.Text, status.TextColor3 = "Проверяем срок действия ключа", accent
		attempt += 1
		local current = attempt
		local function complete(result, expires)
			if closed or current ~= attempt then
				return
			end
			attempt += 1
			if result == "ok" then
				policy.Expires = expires
				local info = "Ключ · " .. policy.countdown(expires, os.time(), true)
				local stored = not remember or pcall(writefile, path, value)
				status.Text, status.TextColor3 =
					if stored then info else "Ключ принят, запись в файл не удалась",
					rgb(124, 239, 196)
				submit.Text = "Запускаем Universe…"
				task.delay(1, function()
					finish(true)
				end)
				return
			end
			status.Text, status.TextColor3 = messages[result] or messages.network, rgb(255, 154, 165)
			submit.Text = "Повторить"
			input.TextEditable = true
			busy = false
		end
		task.delay(12, function()
			complete("network")
		end)
		local ok, result, expires = pcall(verify, value, player.UserId)
		complete(ok and result or "network", expires)
	end
	submit.Activated:Connect(activate)
	input.FocusLost:Connect(function(enter)
		animate(outline, { Color = border })
		if enter then
			activate()
		end
	end)
	cancel.Activated:Connect(function()
		finish(false)
	end)
	gui.Destroying:Connect(function()
		finish(false)
	end)
	-- The activation panel appears before the profile and main UI are loaded.
	local preferredScale = 1
	pcall(function()
		local prefsPath = require("@s/core/storage").Folder .. "/_pt_ui.json"
		if isfile(prefsPath) then
			local prefs = game:GetService("HttpService"):JSONDecode(readfile(prefsPath))
			preferredScale = math.clamp(tonumber(prefs.extra.ui_scale) or 100,60,160)/100
		end
	end)
	local function resize()
		local size = shade.AbsoluteSize
		scale.Scale = math.max(0.01, math.min(preferredScale, (size.X - 20) / 420, (size.Y - 16) / 342))
	end
	shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	gui.Parent = player:WaitForChild("PlayerGui")
	resize()
	animate(shade, { BackgroundTransparency = 0.38 }, 0.3)
	animate(panel, { Position = UDim2.fromScale(0.5, 0.5) }, 0.34)
	if auto then
		local original = input.Text
		task.delay(2, function()
			if auto and not closed and saved and remember and not busy and not revealed and input.Text == original then
				activate()
			end
		end)
	end
	local accepted = done.Event:Wait()
	gui:Destroy()
	done:Destroy()
	return accepted
end

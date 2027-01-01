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

local digest = require("@s/utils/digest")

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

-- Configure only after deploying the private Worker. Public licenses stay on main.
local studioOrigin = ""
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
	if studioOrigin~="" and id:sub(1,4)=="c10d" then
		local send=request or http_request
		if not send or not studioOrigin:match("^https://[%w%.%-]+$") then return "network" end
		local proof=digest("Universe/private/v2/"..key)
		if not proof then return "hash" end
		local device=binding(key,id)
		local http=game:GetService("HttpService")
		local function cloud(action,profile)
			local response=send({
				Url=studioOrigin.."/v2/"..action,
				Method="POST",Headers={["Content-Type"]="application/json"},
				Body=http:JSONEncode({id=id,proof=proof,device=device,profile=profile}),
			})
			if response.StatusCode~=200 then return {status="network"} end
			return http:JSONDecode(response.Body)
		end
		local data=cloud("verify")
		if data.status=="ok" and type(data.expires)=="number" and data.expires>=0 then
			return "ok",data.expires,cloud
		end
		return if data.status~="ok" and messages[data.status] then data.status else "network"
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
	if type(records) == "table" and records[id] == nil then
		-- A second raw URL may still hit the same cached branch. Read the current
		-- branch through the contents API without sending any license or player data.
		local ok, fresh = pcall(function()
			local send = request or http_request
			if type(send) ~= "function" then return nil end
			local response = send({
				Url = "https://api.github.com/repos/nikita1235531/PTatlas/contents/keys.json?ref=main",
				Method = "GET",
				Headers = { Accept = "application/vnd.github.raw+json", ["Cache-Control"] = "no-cache" },
			})
			if response.StatusCode ~= 200 then return nil end
			local data = game:GetService("HttpService"):JSONDecode(response.Body)
			if type(data) == "table" and not data.encoding and not data.message then return data end
			return nil
		end)
		if ok and fresh then records = fresh end
	end
	if type(records) ~= "table" then return "network" end
	local entry = records[id]
	if entry == nil then return "missing" end
	local device = if type(entry) == "table" and entry.device ~= nil then binding(key, id) else nil
	local account = if type(entry)=="table" and entry.account ~= nil then accountCode() else nil
	if type(entry)=="table" and entry.account ~= nil and not account then return "hash" end
	local result = policy.check(records, id, hash, policy.now(), device, account)
	return result, if result == "ok" then records[id].expires else nil
end

return function(player)
	local tweens = game:GetService("TweenService")
	local rgb = Color3.fromRGB
	local white, muted, accent = rgb(245, 247, 255), rgb(167, 178, 205), rgb(183, 182, 255)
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
		item.Font = Enum.Font.BuilderSansMedium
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
	local panel = box(shade, "Frame", "Card", 0, 0, 440, 392, white, 24)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 16)
	local scale = Instance.new("UIScale", panel)
	gradient(panel, rgb(27, 33, 59), rgb(11, 14, 27), 70)
	Instance.new("UIStroke", panel).Color = rgb(67, 80, 120)
	local banner=box(panel,"Frame","Header",12,12,416,82,white,16)
	gradient(banner,rgb(51,46,124),rgb(23,66,119),12)
	local rand=Random.new(124)
	local motion=not game:GetService("GuiService").ReducedMotionEnabled
	for i=1,18 do
		local size=if i%5==0 then 3 else 2
		local star=box(banner,"Frame","Star",rand:NextInteger(224,356),rand:NextInteger(8,73),size,size,white,2)
		star.BackgroundTransparency=0.25+i%5*0.13
		if motion and i<=4 then
			tweens:Create(star,TweenInfo.new(1+i*0.25,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{BackgroundTransparency=0.95}):Play()
		end
	end
	local logo=require("@s/library/elements/logo")(banner,48)
	logo.Position=UDim2.fromOffset(16,17)
	if motion then
		logo.Rotation=-15
		animate(logo,{Rotation=0},0.55)
	end
	local title=text(banner,"TextLabel","Title",76,11,220,34,"Universe",25,white)
	title.Font=Enum.Font.BuilderSansBold
	text(banner,"TextLabel","Account",77,44,260,22,"Roblox ID  ·  "..tostring(player.UserId),13,rgb(195,216,255))
	local cancel=text(banner,"TextButton","Close",366,20,38,38,"×",24,white,rgb(51,78,133))
	local label=text(panel,"TextLabel","Label",24,108,136,30,"Ключ доступа",17,white)
	label.Font=Enum.Font.BuilderSansBold
	local copyDevice=text(panel,"TextButton","DeviceCode",268,104,148,36,"Копировать HWID",13,accent)
	local field = box(panel, "Frame", "Key", 24, 144, 392, 50, rgb(12, 16, 31), 12)
	local outline = Instance.new("UIStroke", field)
	local border = rgb(61, 72, 109)
	outline.Color = border
	local input = text(field, "TextBox", "Input", 14, 0, 277, 50, "", 14, white)
	input.ClearTextOnFocus = false
	input.ClipsDescendants = true
	input.TextTransparency = 1
	local mask = text(field, "TextLabel", "Mask", 14, 0, 277, 50, "UNI-••••••••••••-••••••••", 14, muted)
	mask.Active = false
	mask.ClipsDescendants = true
	local track=box(panel,"Frame","Progress",24,305,392,3,rgb(43,51,78),2)
	local progress=box(track,"Frame","Fill",0,0,0,3,accent,2)
	gradient(progress,rgb(194,168,255),rgb(118,227,255),0)
	local toggle = text(field, "TextButton", "Reveal", 294, 0, 98, 50, "Показать", 14, accent)
	local paste=text(panel,"TextButton","Paste",159,104,104,36,"Вставить",13,accent)
	paste.Visible=type(getclipboard)=="function"
	local hint = "Вставь ключ полностью, включая UNI-"
	local status = text(panel, "TextLabel", "Status", 25, 196, 390, 40, hint, 13, muted)
	status.TextWrapped = true
	local path = "Universe_" .. tostring(player.UserId) .. "_" .. require("@s/core/storage").Slot .. ".key"
	local available = type(readfile) == "function" and type(writefile) == "function"
	local saved, remember = false, false
	local option = text(panel, "TextButton", "Remember", 24, 240, 278, 36, "", 14, accent)
	option.TextXAlignment = Enum.TextXAlignment.Left
	local clear = text(panel, "TextButton", "Forget", 316, 240, 100, 36, "Удалить", 13, muted)
	text(
		panel,
		"TextLabel",
		"Privacy",
		24,
		277,
		392,
		20,
		if available
			then "Ключ сохраняется открытым текстом на устройстве"
			else "Сохранение на устройстве недоступно",
		12,
		muted
	)
	local function sync()
		option.Visible = available
		option.Text = (if remember then "●  " else "○  ") .. "Автовход на этом устройстве"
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
	local button = box(panel, "Frame", "Action", 24, 318, 392, 50, white, 11)
	local submit = text(button, "TextButton", "Submit", 0, 0, 392, 50, "Войти в Universe", 16, white)
	submit.Font = Enum.Font.BuilderSansBold
	gradient(button, rgb(103, 77, 228), rgb(38, 111, 209), 15)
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
		mask.Text = if id then "UNI-" .. id .. "-••••••" elseif input.Text == "" then "UNI-••••••••••••-••••••••" else string.rep("•", math.min(22, #input.Text))
		local count=#input.Text:gsub("%s+","")
		progress.Size=UDim2.new(if id then 1 else math.min(count/49,0.96),0,1,0)
		toggle.Text = revealed and "Скрыть" or "Показать"
	end
	input:GetPropertyChangedSignal("Text"):Connect(function()
		refresh()
		if not busy then
			local valid=policy.parse(input.Text)
			status.Text=if valid then "Формат верный · нажми Enter для входа" else hint
			status.TextColor3=if valid then rgb(130,224,201) else muted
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
	paste.Activated:Connect(function()
		if busy or closed then return end
		local ok,content=pcall(getclipboard)
		if ok and type(content)=="string" and policy.parse(content) then
			input.Text=policy.parse(content)
		else
			status.Text="В буфере нет ключа Universe"
			status.TextColor3=rgb(255,154,165)
		end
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
		local function complete(result, expires, cloud)
			if closed or current ~= attempt then
				return
			end
			attempt += 1
			if result == "ok" then
				policy.Expires = expires
				policy.Cloud = cloud
				policy.ID = select(2,policy.parse(value))
				local info = "Ключ · " .. policy.countdown(expires, policy.now(), true)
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
		local ok, result, expires, cloud = pcall(verify, value, player.UserId)
		complete(ok and result or "network", expires, cloud)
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
		scale.Scale = math.max(0.01, math.min(preferredScale, (size.X - 20) / 440, (size.Y - 16) / 392))
	end
	shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	gui.Parent = player:WaitForChild("PlayerGui")
	resize()
	animate(shade, { BackgroundTransparency = 0.32 }, if motion then 0.3 else 0)
	animate(panel, { Position = UDim2.fromScale(0.5, 0.5) }, if motion then 0.34 else 0)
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

local policy = require("@s/checks/key_policy")
local url = "https://raw.githubusercontent.com/nikita1235531/PTatlas/main/keys.json"
local messages = {
	invalid = "Ключ неверный или отозван",
	expired = "Срок действия ключа истёк",
	network = "Не удалось загрузить список. Повтори попытку",
	hash = "Для проверки нужен SHA-256 (crypt.hash)",
}

local function digest(key)
	local api = crypt or (syn and syn.crypt)
	if api and api.hash then
		for _, args in ipairs({ { key, "sha256" }, { "sha256", key }, { key, "sha-256" } }) do
			local ok, value = pcall(api.hash, table.unpack(args))
			if ok and type(value) == "string" and #value == 64 and value:match("^%x+$") then
				return value:lower()
			end
		end
	end
	local ok, value = pcall(function()
		return game:GetService("EncodingService"):ComputeStringHash(key, Enum.HashAlgorithm.Sha256)
	end)
	if ok and type(value) == "string" then
		if #value == 64 then
			return value:lower()
		end
		if #value == 32 then
			return (value:gsub(".", function(c)
				return string.format("%02x", string.byte(c))
			end))
		end
	end
end

local function verify(input)
	local key, id = policy.parse(input)
	if not key then
		return "invalid"
	end
	local hash = digest(key)
	if not hash then
		return "hash"
	end
	local raw = game:HttpGet(url .. "?v=" .. tostring(math.floor(os.time() / 60)))
	return policy.check(game:GetService("HttpService"):JSONDecode(raw), id, hash, os.time())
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
	local panel = box(shade, "Frame", "Card", 0, 0, 420, 294, white, 22)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 16)
	local scale = Instance.new("UIScale", panel)
	gradient(panel, rgb(33, 39, 70), rgb(12, 16, 30), 65)
	Instance.new("UIStroke", panel).Color = rgb(74, 83, 128)
	local logo = box(panel, "Frame", "Logo", 24, 22, 40, 40, white, 11)
	local letter = text(logo, "TextLabel", "Letter", 0, 0, 40, 40, "U", 24, white)
	letter.TextXAlignment = Enum.TextXAlignment.Center
	letter.Font = Enum.Font.GothamBold
	gradient(logo, rgb(126, 149, 255), rgb(103, 64, 234), 45)
	local star = box(logo, "Frame", "Star", 31, 4, 6, 6, white, 1)
	star.Rotation = 45
	local title = text(panel, "TextLabel", "Title", 76, 21, 230, 42, "Universe", 23, white)
	title.Font = Enum.Font.GothamBold
	local cancel = text(panel, "TextButton", "Close", 356, 22, 40, 40, "×", 25, muted, rgb(42, 49, 78))
	text(panel, "TextLabel", "Label", 24, 80, 360, 22, "Ключ доступа", 15, white)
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
	local button = box(panel, "Frame", "Action", 24, 218, 372, 50, white, 11)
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
		mask.Text = input.Text == "" and "UNI-…" or string.rep("•", math.min(22, #input.Text))
		toggle.Text = revealed and "Скрыть" or "Показать"
	end
	input:GetPropertyChangedSignal("Text"):Connect(function()
		refresh()
		if not busy then
			status.Text, status.TextColor3 = hint, muted
		end
	end)
	toggle.Activated:Connect(function()
		if busy then
			return
		end
		revealed = not revealed
		refresh()
	end)
	input.Focused:Connect(function()
		animate(outline, { Color = accent })
	end)
	local function activate()
		if closed or busy then
			return
		end
		local value = input.Text
		if not policy.parse(value) then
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
		local function complete(result)
			if closed or current ~= attempt then
				return
			end
			attempt += 1
			if result == "ok" then
				status.Text, status.TextColor3 = "Доступ открыт", rgb(124, 239, 196)
				submit.Text = "Запускаем Universe…"
				task.delay(0.4, function()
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
		local ok, result = pcall(verify, value)
		complete(ok and result or "network")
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
	local function resize()
		local size = shade.AbsoluteSize
		scale.Scale = math.max(0.01, math.min(1, (size.X - 20) / 420, (size.Y - 16) / 294))
	end
	shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	gui.Parent = player:WaitForChild("PlayerGui")
	resize()
	animate(shade, { BackgroundTransparency = 0.38 }, 0.3)
	animate(panel, { Position = UDim2.fromScale(0.5, 0.5) }, 0.34)
	local accepted = done.Event:Wait()
	gui:Destroy()
	done:Destroy()
	return accepted
end

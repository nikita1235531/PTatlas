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
	local gui = Instance.new("ScreenGui")
	gui.Name = "UniverseAccess"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 10000
	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.new(0.94, 0, 0, 224)
	Instance.new("UISizeConstraint", panel).MaxSize = Vector2.new(392, 224)
	panel.BackgroundColor3 = Color3.fromRGB(15, 19, 34)
	panel.Parent = gui
	Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)
	Instance.new("UIStroke", panel).Color = Color3.fromRGB(65, 77, 122)
	local function row(class, y, height, text, size, color)
		local item = Instance.new(class)
		item.Position = UDim2.fromOffset(18, y)
		item.Size = UDim2.new(1, -36, 0, height)
		item.Text = text
		item.TextSize = size
		item.Font = Enum.Font.GothamMedium
		item.TextColor3 = Color3.fromRGB(237, 241, 255)
		item.BackgroundTransparency = color and 0 or 1
		item.BackgroundColor3 = color or panel.BackgroundColor3
		Instance.new("UICorner", item)
		item.Parent = panel
		return item
	end
	row("TextLabel", 12, 32, "Universe", 21)
	local status = row("TextLabel", 44, 36, "Введи ключ доступа", 13)
	status.TextWrapped = true
	local input = row("TextBox", 86, 42, "", 12, Color3.fromRGB(32, 40, 65))
	input.PlaceholderText = "UNI-…"
	input.ClearTextOnFocus = false
	input.ClipsDescendants = true
	local submit = row("TextButton", 140, 40, "Активировать", 15, Color3.fromRGB(83, 83, 205))
	local cancel = row("TextButton", 182, 36, "Закрыть", 13)
	local done = Instance.new("BindableEvent")
	local closed, busy = false, false
	local function finish(result)
		if closed then
			return
		end
		closed = true
		done:Fire(result)
	end
	local function activate()
		if closed or busy then
			return
		end
		busy = true
		local value = input.Text
		input.Text = ""
		status.Text = "Проверка…"
		local ok, result = pcall(verify, value)
		if closed then
			return
		end
		if ok and result == "ok" then
			finish(true)
			return
		end
		status.Text = (ok and messages[result]) or messages.network
		busy = false
	end
	submit.Activated:Connect(activate)
	input.FocusLost:Connect(function(enter)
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
	gui.Parent = player:WaitForChild("PlayerGui")
	local accepted = done.Event:Wait()
	gui:Destroy()
	done:Destroy()
	return accepted
end

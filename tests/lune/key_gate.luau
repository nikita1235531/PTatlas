local fs = require("@lune/fs")
local policy = require("../../src/checks/key_policy")
local function signal()
	return {
		Connect = function(self, f)
			self.fire = f
		end,
	}
end
local function run(cancel, userId, reverse, stale, auto)
	local ui, timers = {}, {}
	local requests, apiCalls = 0, 0
	local clipboard
	local file = if auto then "UNI-abcdef123456-" .. string.rep("1", 32) else ""
	local function new(class)
		local item = {
			AbsoluteSize = { X = 320, Y = 300 },
			Activated = signal(),
			Focused = signal(),
			FocusLost = signal(),
			Destroying = signal(),
			GetPropertyChangedSignal = function()
				return signal()
			end,
			Destroy = function() end,
			Event = { Wait = coroutine.yield },
			Fire = function(self, value)
				self.result = value
			end,
		}
		ui[class] = item
		return setmetatable(item, {
			__newindex = function(self, k, v)
				if k == "Name" then
					ui[v] = self
				end
				rawset(self, k, v)
			end,
		})
	end
	local function noop() end
	local service = {
		Create = function()
			return { Play = noop }
		end,
		JSONDecode = function(_,body)
			if stale=="both" and body~="live" then return {} end
			if stale==true and requests==2 then return {} end
			if userId then
				return { abcdef123456 = { accountDigest=string.rep("a",64), account=string.rep("b",64), expires=0 } }
			end
			return { abcdef123456 = { digest = string.rep("a", 64), expires = 0 } }
		end,
	}
	local gate = assert(loadstring(fs.readFile("src/checks/key_gate.luau")))
	setfenv(
		gate,
		setmetatable({
			require = function(path)
				if path == "@s/utils/digest" then
					return setfenv(assert(loadstring(fs.readFile("src/utils/digest.luau"))),getfenv(gate))()
				end
				if path == "@s/core/storage" then
					return { Slot = "" }
				end
				if path == "@s/library/elements/logo" then
					return function()
						return {}
					end
				end
				return policy
			end,
			game = {
				GetService = function()
					return service
				end,
				HttpGet = function()
					requests += 1
					if requests == 1 and not auto then
						coroutine.yield()
					end
					return "{}"
				end,
			},
			task = {
				delay = function(_, f)
					table.insert(timers, f)
				end,
			},
			Random = {
				new = function()
					return {
						NextInteger = function()
							return 20
						end,
					}
				end,
			},
			request = function(options)
				assert(options.Method=="GET" and not options.Body)
				assert(options.Url=="https://api.github.com/repos/nikita1235531/PTatlas/contents/keys.json?ref=main")
				apiCalls+=1
				return {StatusCode=200,Body="live"}
			end,
			readfile = function()
				return file
			end,
			writefile = function(_, v)
				file = v
			end,
			gethwid = function()
				return "mock-device"
			end,
			setclipboard = function(value)
				clipboard = value
			end,
			crypt = {
				hash = function(input, second)
					if reverse then input=second end
					if input=="abc" then return "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" end
					if input=="UNI-account:abcdef123456:12345678901" then return string.rep("b",64) end
					return string.rep("a", 64)
				end,
			},
			Instance = { new = new },
			Color3 = { fromRGB = noop },
			ColorSequence = { new = noop },
			TweenInfo = { new = noop },
			UDim2 = { new = noop, fromOffset = noop, fromScale = noop },
			UDim = { new = noop },
			Vector2 = { new = noop },
			Enum = setmetatable({}, {
				__index = function()
					return {}
				end,
			}),
		}, { __index = getfenv() })
	)
	local main = coroutine.create(gate())
	assert(coroutine.resume(main, { WaitForChild = noop, UserId=userId }))
	assert(ui.UIScale.Scale < 1 and ui.Input.TextTransparency == 1)
	if auto then
		if cancel then ui.Input.Focused.fire() end
		timers[1]()
		if cancel or userId==42 then
			assert(requests==(if cancel then 0 elseif stale=="both" then 2 else 1) and not ui.BindableEvent.result)
			ui.Close.Activated.fire()
		else
			assert(requests==(if stale=="both" then 2 else 1) and #timers==3)
			timers[3]()
			assert(ui.BindableEvent.result==true)
		end
		assert(apiCalls==(if stale=="both" then 1 else 0))
		assert(coroutine.resume(main,ui.BindableEvent.result))
		return
	end
	ui.Submit.Activated.fire()
	assert(requests == 0)
	ui.Input.Text = "UNI-abcdef123456-" .. string.rep("1", 32)
	ui.DeviceCode.Activated.fire()
	assert(clipboard == "abcdef123456-" .. string.rep("a", 24))
	ui.Remember.Activated.fire()
	ui.Reveal.Activated.fire()
	assert(ui.Input.TextTransparency == 0)
	local pending = coroutine.create(ui.Submit.Activated.fire)
	assert(coroutine.resume(pending))
	assert(ui.Input.TextTransparency == 1 and not ui.Input.TextEditable)
	ui.Submit.Activated.fire()
	assert(requests == 1)
	timers[1]()
	assert(ui.Input.TextEditable and ui.Input.Text ~= "")
	if cancel then
		ui.Close.Activated.fire()
	else
		ui.Input.FocusLost.fire(true)
		if userId==42 then
			assert(ui.Status.Text=="Ключ привязан к другому аккаунту Roblox" and file=="")
			ui.Close.Activated.fire()
			assert(coroutine.resume(pending))
			assert(ui.BindableEvent.result==false)
			assert(coroutine.resume(main,false))
			return
		end
	end
	assert(coroutine.resume(pending))
	if stale then assert(requests==3) end
	assert(#timers == (cancel and 1 or 3))
	if not cancel then
		timers[3]()
	end
	assert((file == "") == cancel)
	assert(ui.BindableEvent.result == not cancel and ui.Input.Text == "")
	assert(coroutine.resume(main, ui.BindableEvent.result))
end
run(true)
run(false)

run(false,12345678901)
run(false,42)

run(false,12345678901,true,true)

run(false,12345678901,false,false,true)
run(false,42,false,false,true)
run(true,12345678901,false,false,true)

run(false,nil,false,"both",true)
run(false,42,false,"both",true)

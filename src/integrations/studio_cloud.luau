local C = require("@s/core/config")
local policy = require("@s/checks/key_policy")
local T = require("@s/library/features/panel_kit").T
local D = require("@s/library/features/studio_data")
local function appearance(code)
	local cfg = C.State
	return {
		palette = code(),
		theme = cfg.theme,
		scale = cfg.ui_scale,
		hud = cfg.hud_scale,
		opacity = cfg.hud_opacity,
		motion = cfg.reduce_motion,
	}
end
return function(show, code, apply)
	local offline = T("Облако не подключено", "Cloud not connected")
	local busy = false
	local function sync(action)
		local output = if action == "account" then "account" else "cloud"
		if not policy.Cloud then
			show(output, offline)
			return
		end
		if busy then
			return
		end
		busy = true
		show(output, "…")
		local ok, data = pcall(policy.Cloud, action, if action == "upload" then appearance(code) else nil)
		busy = false
		if not ok or not data or data.status ~= "ok" then
			show(output, T("Ошибка запроса", "Request failed"))
			return
		end
		if action == "account" then
			show(
				output,
				T("Устройство", "Device")
					.. "  ·  "
					.. (data.device or "—")
					.. "\n"
					.. T("Входы", "Logins")
					.. "  ·  "
					.. tostring(data.logins)
			)
			return
		elseif action == "download" then
			local p = data.profile
			if type(p) ~= "table" or not D.palette(p.palette) or not C.Choices.theme[p.theme] then
				show(output, T("Нет подходящей копии", "No compatible backup"))
				return
			end
			apply(p.palette)
			C.Set("theme", p.theme)
			for id, v in { ui_scale = p.scale, hud_scale = p.hud, hud_opacity = p.opacity } do
				local slider = C.Sliders[id]
				if type(v) == "number" and slider then
					C.Set(id, math.clamp(v, slider.Min, slider.Max))
				end
			end
			if type(p.motion) == "boolean" then
				C.Set("reduce_motion", p.motion)
			end
		end
		show(output, T("Готово", "Done"))
	end
	if not policy.Cloud then
		show("cloud", offline)
	end
	for _, action in { "upload", "download", "account" } do
		C.OnChange("studio_" .. action, function()
			sync(action)
		end)
	end
end

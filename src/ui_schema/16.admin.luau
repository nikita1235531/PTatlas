local UI = require("@s/ui_schema/builder")
return UI.Tab("Admin", "rbxassetid://10734949856", {
	UI.Folder("Storm Shadow", {
		UI.Label("Local effects only"),
		UI.Button("Storm flyby", "fun_fly"),
		UI.Button("Orbit and roll", "fun_orbit"),
		UI.Button("Landing burst", "fun_burst"),
		UI.Button("Stop show", "fun_stop"),
	}, { Enabled = true }),
})

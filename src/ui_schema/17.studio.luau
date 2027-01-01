local UI = require("@s/ui_schema/builder")
local function line(id)
	return UI.Label("—", "studio_" .. id)
end
return UI.Tab("Studio", "rbxassetid://10709790644", {
	UI.NavBar("Passport", {
		UI.Folder("Universe Passport", {
			line("profile"),
			line("badges"),
			UI.Button("Copy player card", "passport_copy"),
		}, { Enabled = true }),
		UI.Folder("Session comparison", {
			line("compare"),
			line("sessions"),
			UI.Slider("Forecast hours", "studio_hours", 1, 24, 8),
			UI.TextBox("Purchase cost (honey)", "studio_goal", "0"),
			line("forecast"),
			line("advice"),
			UI.Button("Replay last five minutes", "studio_replay"),
		}, { Enabled = true }),
		UI.Folder("Access and devices", {
			line("access"),
			line("logins"),
			UI.Button("Forget saved key", "studio_forget"),
			UI.Button("Refresh cloud account", "studio_account"),
			line("account"),
		}, { Right = true, Enabled = true }),
		UI.Folder("Performance monitor", {
			line("perf"),
			line("job"),
			UI.Button("Light BlueStacks layout", "studio_light"),
			UI.Button("Restore previous layout", "studio_restore"),
			line("device"),
		}, { Right = true, Enabled = true }),
	}),
	UI.NavBar("Workshop", {
		UI.Folder("Theme Workshop", {
			UI.ColorPicker("Canvas color", "studio_canvas", "#080A14"),
			UI.ColorPicker("Panel color", "studio_surface", "#181D32"),
			UI.ColorPicker("Accent color", "studio_accent", "#7264ED"),
			UI.ColorPicker("Text color", "studio_text", "#FAFCFF"),
			UI.Button("Apply palette", "studio_apply"),
			UI.Button("Copy theme code", "studio_copy"),
			UI.TextBox("Paste theme code", "studio_code", ""),
			UI.Button("Import palette", "studio_import"),
			line("theme"),
		}, { Enabled = true }),
		UI.Folder("Universe Cloud", {
			UI.Label("UI preferences only"),
			UI.Button("Upload appearance", "studio_upload"),
			UI.Button("Restore appearance", "studio_download"),
			line("cloud"),
		}, { Enabled = true }),
		UI.Folder("Controls", {
			UI.Switch("Expand Island on events", "island_events", true),
			UI.Switch("Edit Home cards", "studio_edit", false),
			UI.Button("Reset Home cards", "studio_home"),
			UI.Label("Right-click to pin · Alt + right-click to bind"),
			line("binding"),
			UI.Button("Clear custom shortcuts", "studio_unbind"),
		}, { Right = true, Enabled = true }),
		UI.Folder("Recent changes", {
			line("changes"),
			UI.Button("Undo last change", "studio_undo"),
		}, { Right = true, Enabled = true }),
	}),
})

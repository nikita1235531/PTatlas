const UI = require("@s/ui_schema/builder")
local entries = {UI.Button("Clear log", "diag_clear")}
for i = 1, 30 do
	table.insert(entries, UI.Label("", "diag_row_" .. i))
end
return UI.Tab("Diagnostics", "rbxassetid://10734949856", {
	UI.Folder("Runtime", {
		UI.Label("", "diag_status"),
		UI.Label("", "diag_stats"),
	}, { Enabled = true }),
	UI.Folder("Error log", entries, { Enabled = true }),
})

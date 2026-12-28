const UI = require("@s/ui_schema/builder")

return UI.Tab("Token Priority", "", {
	UI.Folder("Tokens", {
		UI.Dropdown("Token Priority", "priority_tokens", {}, nil, { Multiple = true }),
	}),
})

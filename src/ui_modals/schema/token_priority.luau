const UI = require("@s/ui_schema/builder")

return UI.Tab("Token Priority", "", {
	UI.Folder("Tokens", {
		UI.TextBox("Farm Order", "farm_order", ""),
		UI.TextBox("Token Order", "token_order", ""),
		UI.Dropdown("Token Priority", "priority_tokens", {}, nil, { Multiple = true }),
	}),
})

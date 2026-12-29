const UI = require("@s/ui_schema/builder")

return UI.Tab("Webhook", "rbxassetid://10723426722", {
	UI.Folder("Universe · Discord", {
		UI.Label("Digital Bee · Direct to Discord"),
		UI.TextBox("Paste Discord webhook URL", "discord_address", nil, {Clear=true}),
		UI.Label("", "discord_status"),
		UI.Button("Preview report", "discord_preview"),
		UI.Button("Send Test", "webhook_test"),
		UI.Button("Forget webhook", "discord_forget"),
		UI.Switch("Automatic notifications", "universe_discord", false),
	}, {Enabled=true}),
	UI.Folder("Farm report", {
		UI.Switch("Periodic reports", "discord_periodic", true),
		UI.Slider("Webhook Interval (minutes)", "webhook_interval", 1, 60, 15),
		UI.Switch("Honey graph", "discord_graph", false),
		UI.Switch("Send Balloon Pollen", "webhook_balloon", true),
		UI.Switch("Send Nectars", "webhook_nectars", true),
		UI.Switch("Send Planters", "webhook_planters", true),
		UI.Switch("Send Digital Bee Drives", "webhook_drives", true),
		UI.Switch("Send Dapper Bear Shop", "webhook_dapper", true),
		UI.Switch("Top pickups", "webhook_items", true),
	}, {Enabled=true,Right=true}),
	UI.Folder("Event alerts", {
		UI.Switch("Boss defeated", "discord_boss", true),
		UI.Switch("Planter collected", "discord_pot", true),
		UI.Switch("Send Disconnect", "webhook_disconnect", true),
		UI.Label("Night alerts in Settings"),
	}, {Enabled=true,Right=true}),
})

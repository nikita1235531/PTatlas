const Prefs = require("@s/library/preferences")
const Config = require("@s/core/config")
const State = require("@s/state")
const GetUrl = require("@s/integrations").GetUrl

const function copy(title: string, url: string)
	const notify = assert(State.Notify)
	if setclipboard then
		setclipboard(url)
		notify(title, Prefs.Text("Copied") .. " " .. url)
	else
		notify(title, url)
	end
end

Config.OnChange("discord_copy", function()
	copy("Discord", "https://discord.gg/QgFSG6E9Jp")
end)

Config.OnChange("dashboard_copy", function()
	copy("Dashboard", GetUrl("", "dashboard"))
end)

return nil

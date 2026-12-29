-- Per-amulet controls reflect the same keys used by the challenge task.
-- Replacement is a shared setting and can only be enabled via its confirmation dialog.
return function(config, list, text: (string) -> string, library)
	local cfg = config.State
	local function toggle(id: string, title: string)
		local active = cfg[id] == true
		return {
			Text = text(title) .. " · " .. text(if active then "On" else "Off"),
			Button = text(if active then "Turn off" else "Turn on"),
			Click = function()
				config.Set(id, not active)
			end,
		}
	end
	local names: { [string]: string } =
		{ kb = "King Beetle", snail = "Stump Snail", ant = "Ant Challenge", cog = "Robo Bear Challenge" }
	for suffix, title in names do
		local id = "amulet_" .. suffix
		config.OnChange(id .. "_open", function()
			local function rows()
				return {
					toggle(id, "Compare amulets"),
					toggle(id .. "_old", "Auto Keep Old"),
					{
						Text = text("Replace only strict upgrades") .. " · " .. text(
							if cfg.amulet_replace then "On" else "Off"
						),
					},
					{ Text = text("Shared replacement setting in Combat → Bosses → Additional targets") },
				}
			end
			list(library, text(title) .. " · " .. text("Amulet"), rows, function()
				return tostring(cfg[id]) .. tostring(cfg[id .. "_old"]) .. tostring(cfg.amulet_replace)
			end)
		end)
	end
end

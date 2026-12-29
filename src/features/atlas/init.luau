-- Loaded after task setup. Each job has a single priority and a single owner.
local callbacks = {
	tokenlink = require("@s/features/atlas/tokenlink"),
	prioritytoken = require("@s/features/atlas/prioritytoken"),
	token = require("@s/features/atlas/token"),
	bubbles = require("@s/features/atlas/bubbles"),
	flames = require("@s/features/atlas/flames"),
	flower = require("@s/features/atlas/flower"),
}
local original = {
	tokenlink = require("@s/features/atlas/original/tokenlink"),
	prioritytoken = require("@s/features/atlas/original/prioritytoken"),
	token = require("@s/features/atlas/original/token"),
	bubbles = require("@s/features/atlas/original/bubbles"),
	flames = require("@s/features/atlas/original/flames"),
	flower = require("@s/features/atlas/original/flower"),
}
local cfg = require("@s/core/config").State
local state = require("@s/state")

return function(name, enabled, custom)
	if enabled ~= false or not original[name] then
		return custom
	end
	-- Retain Universe constraints when the original task cannot enforce them.
	if (name == "prioritytoken" or name == "tokenlink") and cfg.priority_tokens and next(cfg.priority_tokens) then
		return custom
	end
	if cfg.atlas_extended or cfg.center_only or state.FarmArea then
		return callbacks[name]
	end
	return original[name]
end

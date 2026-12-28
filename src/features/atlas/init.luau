-- Loaded after task setup. Each job has a single priority and a single owner.
local callbacks = {
	tokenlink = require("@s/features/atlas/tokenlink"),
	prioritytoken = require("@s/features/atlas/prioritytoken"),
	token = require("@s/features/atlas/token"),
	bubbles = require("@s/features/atlas/bubbles"),
	flames = require("@s/features/atlas/flames"),
	flower = require("@s/features/atlas/flower"),
}
return function(name, enabled, custom)
	if enabled == false and callbacks[name] then return callbacks[name] end
	return custom
end

-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only
-- Atlas BSS 5577091, src/tasks/farm/avoid/35.flower.luau
-- Share the field sweep and safety checks without AI predictions.
const walk = require("@s/tasks/farm/avoid/35.flower")
return function(context)
	return walk(context, true)
end

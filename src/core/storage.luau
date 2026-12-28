-- Select the namespace before autoload, independently in each emulator.
local env = if getgenv then getgenv() else _G
local slot = tostring(env.PTatlasInstance or "")
if #slot > 24 or not slot:match("^[%w_%-]+$") then slot = "" end
return { Folder = if slot == "" then "atlas" else "atlas_" .. slot, Slot = slot }

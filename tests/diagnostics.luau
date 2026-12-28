local log = require("../src/core/diagnostics")
for i = 1, 45 do log.Record("boss", i) end
log.Record("boss", 45)
assert(log.Count() == 46 and log.Line(1):find("×2  45"))
assert(log.Line(30):find(" 16$") and log.Line(31) == "")
log.Clear()
assert(log.Count() == 0 and log.Line(1) == "")
print("Diagnostics OK")

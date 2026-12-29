local policy = require("../src/checks/key_policy")
local key, id = policy.parse("  uni-abcdef123456-" .. string.rep("A", 32) .. "\n")
assert(key == "UNI-abcdef123456-" .. string.rep("a", 32))
assert(not policy.parse("UNI-abcdef123456-ab"))
local h = string.rep("a", 64)
local entries = { [id] = { digest = h, expires = 100 } }
assert(policy.check(entries, id, h, 99) == "ok")
assert(policy.check(entries, id, h, 100) == "expired")
entries[id].expires = 0
assert(policy.check(entries, id, h, 101) == "ok")
assert(policy.check(entries, id, string.rep("b", 64), 99) == "invalid")
assert(policy.check({}, id, h, 99) == "invalid")
assert(policy.check(nil, id, h, 99) == "network")

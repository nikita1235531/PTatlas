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
assert(policy.countdown(0, 123, true) == "Бессрочно")
assert(policy.countdown(0, 123, false) == "Permanent")
assert(policy.countdown(86401, 1, true) == "1д 00:00:00")
assert(policy.countdown(86401, 2, false) == "23:59:59")
assert(policy.countdown(2 * 86400 + 3662, 1, false) == "2d 01:01:01")
assert(policy.countdown(100, 99, true) == "00:00:01")
assert(policy.countdown(100, 100, true) == "Срок истёк")
assert(policy.countdown(100, 101, false) == "Expired")
entries[id].device = string.rep("b", 64)
assert(policy.check(entries, id, h, 100) == "unavailable")
assert(policy.check(entries, id, h, 100, h) == "device")
assert(policy.check(entries, id, h, 100, entries[id].device) == "ok")
entries[id].device = ""
assert(policy.check(entries, id, h, 100, "") == "invalid")
local owner = string.rep("c",64)
local device = string.rep("d",64)
entries[id] = {accountDigest=h, expires=0, account=owner, device=device}
assert(policy.check(entries,id,h,100,device,owner)=="ok")
assert(policy.check(entries,id,h,100,device,string.rep("e",64))=="account")
assert(policy.check(entries,id,h,100,device)=="account")
assert(policy.check(entries,id,h,100,h,owner)=="device")
entries[id].expires=100
assert(policy.check(entries,id,h,100,device,owner)=="expired")
entries[id].expires=0
entries[id].account=nil
assert(policy.check(entries,id,h,100,device,owner)=="invalid")

assert(policy.parse("\239\187\191" .. key:sub(1,17) .. "\n\226\128\139" .. key:sub(18)) == key)
assert(not policy.parse(key .. key))

package.path = "tests/?.lua;" .. package.path
local W = require("mock_wow")
W.install()
GetSubZoneText = function() return "Trade District" end
W.zone = "Stormwind City"
local ns = W.loadAddon(".", "NeutralFlip")
W.fire("AUCTION_HOUSE_SHOW")
W.runTimers()
local house = KennyNeutralFlip.HouseData("Alliance")
local scan = SlashCmdList.KENNYNEUTRALFLIP
local original = ns.Compat.AHReplicate
ns.Compat.AHReplicate = function() return false end
scan("scan")
W.check(ns.Hub.lastScan == 0, "unsent request releases claim")
ns.Compat.AHReplicate = original
scan("scan")
scan("scan")
W.check(W.replicateRequested == 1, "immediate retry, duplicate blocked")
-- Isolate remaining checks even on the old code.
W.now, W.clock = W.now + 901, W.clock + 901
W.runTimers()
scan("scan")
local pending = {}
C_Timer.After = function(delay, fn) pending[#pending+1] = { delay, fn } end
for i = 1, 10001 do W.replicate[i] = { 2447, 1, 100 } end
local function update() W.fire("REPLICATE_ITEM_LIST_UPDATE") end
update()
local first = table.remove(pending)[2]
for _ = 1, 20 do update() end
W.check(#pending == 0, "one scheduled start despite repeated updates")
first()
scan("status")
W.check(table.concat(W.prints):find("500/10001",1,true), "first batch visible")
W.check(house.lastScan == 0 and not house.items[2447], "no partial publication")
local function drain()
  for _ = 1, 100 do
    if #pending == 0 then return end
    local task = table.remove(pending, 1)
    if task[1] <= 1 then task[2]() end
  end
end
drain()
W.check(house.items[2447] and house.items[2447].n == 10001, "entire dump committed once")
W.fire("AUCTION_HOUSE_CLOSED")
W.fire("AUCTION_HOUSE_SHOW")
drain()
W.now, W.clock = W.now + 901, W.clock + 901
scan("scan")
local expiry = pending[#pending]
W.clock, W.now = W.clock + 121, W.now + 121
if expiry then expiry[2]() end
local count = W.replicateRequested
scan("scan")
W.check(expiry and W.replicateRequested == count, "sent request retains cooldown after timeout")
scan("status")
W.check(table.concat(W.prints):find("shared cooldown: NeutralFlip",1,true), "cooldown owner visible")
local prior = house.items[2447]
W.now, W.clock = W.now + 901, W.clock + 901
scan("scan")
update()
table.remove(pending)[2]()
for i = 1, 10001 do W.replicate[i] = { 785, 1, 200 } end
update()
table.remove(pending)[2]()
drain()
W.check(house.items[785] and house.items[785].n == 10001 and house.items[2447] == prior,
  "same-size replacement cannot mix rows")
W.done("Dump lifecycle")

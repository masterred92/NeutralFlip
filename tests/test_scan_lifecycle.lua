package.path = "tests/?.lua;" .. package.path
local W = require("mock_wow"); W.install()
local check = W.check
local timers = {}
C_Timer.After = function(delay, fn) timers[#timers + 1] = { at = W.clock + delay, fn = fn } end
local function advance(seconds)
  W.clock = W.clock + seconds
  local ready, later = {}, {}
  for _, t in ipairs(timers) do
    local dest = t.at <= W.clock and ready or later
    dest[#dest + 1] = t
  end
  timers = later
  for _, t in ipairs(ready) do t.fn() end
end
local function printed(needle)
  for _, line in ipairs(W.prints) do if line:find(needle, 1, true) then return true end end
  return false
end
GetSubZoneText = function() return W.subzone end
C_Map = { GetBestMapForUnit = function() return W.mapID end }
C_AuctionHouse.CalculateCommodityDeposit = function(id, _, q)
  return math.floor(W.items[id][4] * q * W.rate)
end
W.bags[0] = { [1] = { 249427, 5 } }
W.rate = 0.3
local ns = W.loadAddon(".", "NeutralFlip"); W.fire("PLAYER_LOGIN")
local NF, db = KennyNeutralFlip, KennyNeutralFlipDB
local function open(zone, sub, rate)
  W.zone, W.subzone, W.rate = zone, sub, rate
  W.fire("AUCTION_HOUSE_SHOW")
end
local function close() W.fire("AUCTION_HOUSE_CLOSED") end
local function update(rows)
  W.replicate = rows
  W.fire("REPLICATE_ITEM_LIST_UPDATE")
end
local function many()
  local rows = {}
  for i = 1, 501 do rows[i] = { 2447, 1, 100 } end
  return rows
end
open("Stormwind City", "Trade District", 0.3); advance(1)
local home = db.houses["TestRealm-Alliance"]
check(db.rates.faction == 0.3, "known faction deposit")
update(many()); advance(2) -- first batch staged, not committed
check(home.lastScan == 0 and next(home.items) == nil, "batch is atomic before completion")
close(); open("Tanaris", "Gadgetzan", 1.5); advance(1)
local neutral = db.houses["TestRealm-Neutral"]
check(home.lastScan == 0 and next(home.items) == nil and next(neutral.items) == nil, "closing cancels staged scan")
check(db.rates.neutral == 1.5 and db.rates.faction == 0.3, "reopen kept rate buckets separate")
update(many()); advance(2)
update({ { 2318, 1, 777 } }); advance(0); advance(2)
check(neutral.items[2447] == nil and neutral.items[2318].p == 777 and neutral.lastScan == W.now, "new replicate event replaces old generation")
local prior = neutral.lastScan
W.now = W.now + 10
update({}); advance(2)
check(neutral.lastScan == prior and printed("no usable rows"), "empty scan leaves success timestamp unchanged")
update({ { 2447, 1, 0 } }); advance(2)
check(neutral.lastScan == prior and printed("no usable buyouts"), "bid-only results cannot count as success")
local normalRow = C_AuctionHouse.GetReplicateItemInfo
C_AuctionHouse.GetReplicateItemInfo = function(i)
  if i == 1 then return nil end
  return normalRow(i)
end
update({ { 2447, 1, 10 }, { 2318, 1, 100 } }); advance(2)
check(neutral.lastScan == prior and neutral.items[2447] == nil and printed("incomplete row"), "incomplete row rolls back whole scan")
C_AuctionHouse.GetReplicateItemInfo = normalRow
update({ { 2447, 1, 0 }, { 2318, 1, 900 } }); advance(2)
check(neutral.lastScan == W.now and neutral.items[2447] == nil and neutral.items[2318].p == 900, "valid bid-only row skipped in valid scan")
prior = neutral.lastScan
update(many()); advance(2); W.replicate[501] = nil; advance(0)
check(neutral.lastScan == prior and neutral.items[2447] == nil and printed("row count changed"), "changing row count cancels scan")
update(many()); advance(2); W.combat = true; advance(0); advance(120); W.combat = false
check(neutral.lastScan == prior and printed("timed out"), "processing deadline cancels combat-deferred work")
close(); W.mapID = 1446; open("Ironforge", "The Commons", 0.3); advance(1)
check(NF.CurrentKind() == nil, "contradictory map and faction city do not choose a market")
close(); W.mapID = nil; open("Unknown Place", "Unknown", 1.5); advance(1)
check(NF.CurrentKind() == nil and printed("market unknown"), "unrecognized location does not default to faction")
W.browse = { { itemKey = { itemID = 2447 }, minPrice = 42, totalQuantity = 1 } }
W.fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED"); update({ { 2447, 1, 9 } }); advance(2)
check(home.items[2447] == nil and neutral.items[2447] == nil, "unknown market blocks browse and replicate")
SlashCmdList.KENNYNEUTRALFLIP("scan")
check(not W.replicateRequested, "unknown market blocks manual request")
SlashCmdList.KENNYNEUTRALFLIP("here neutral"); advance(1)
W.fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
check(neutral.items[2447].p == 42 and home.items[2447] == nil, "explicit override enables correct bucket")
close(); open("Stormwind City", "Trade District", 0.3)
close(); open("Tanaris", "Gadgetzan", 1.5); advance(1)
check(db.rates.faction == 0.3 and db.rates.neutral == 1.5, "stale AH deposit callback cannot overwrite faction rate")
close(); open("Stormwind City", "Trade District", 1.5)
W.fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED"); advance(1)
W.fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
check(home.items[2447] == nil and db.rates.faction == 0.3, "deposit mismatch pauses recording before and after check")
SlashCmdList.KENNYNEUTRALFLIP("status")
check(printed("deposit mismatch") and printed("recording paused"), "status exposes classification conflict")
SlashCmdList.KENNYNEUTRALFLIP("here neutral"); advance(1)
W.fire("AUCTION_HOUSE_BROWSE_RESULTS_UPDATED")
check(neutral.items[2447].p == 42 and home.items[2447] == nil, "market correction does not write into wrong bucket")
close(); open("Ironforge", "The Commons", 0.3); advance(1)
SlashCmdList.KENNYNEUTRALFLIP("scan")
check(W.replicateRequested == 1, "valid manual scan request")
advance(120)
check(home.lastScan == 0 and printed("timed out (waiting for results)"), "missing event times out and never records a scan")
update(many()); advance(2)
SlashCmdList.KENNYNEUTRALFLIP("wipe"); advance(0)
check(next(db.houses["TestRealm-Alliance"].items) == nil and db.houses["TestRealm-Alliance"].lastScan == 0, "wipe cancels staged scan")
SlashCmdList.KENNYNEUTRALFLIP("status")
check(printed("last result: cancelled: prices wiped"), "status reports cancellation")
local report
ns.Core.ShowReport = function(lines) report = table.concat(lines, "\n") end
SlashCmdList.KENNYNEUTRALFLIP("report")
check(report and report:find("classification", 1, true) and report:find("last scan result", 1, true)
  and report:find("deposit rates", 1, true), "report provides actionable diagnostics")
W.done("NeutralFlip scan lifecycle")

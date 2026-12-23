-- Classic Era: NeutralFlip_Vanilla.toc with the older auction-house calls (no C_AuctionHouse).
package.path = "tests/?.lua;" .. package.path
local W = require("mock_wow"); W.install()
local check = W.check
-- Era client: no C_AuctionHouse, and it knows only these auction-house events.
C_AuctionHouse = nil
local ERA_EVENTS = { ADDON_LOADED = true, PLAYER_LOGIN = true, AUCTION_HOUSE_SHOW = true, AUCTION_HOUSE_CLOSED = true,
  AUCTION_ITEM_LIST_UPDATE = true, BAG_UPDATE = true }
local baseCreate = CreateFrame
CreateFrame = function(...)
  local fr = baseCreate(...)
  fr.RegisterEvent = function(_, e) if not ERA_EVENTS[e] then error("unknown event " .. e) end fr.events[e] = true end
  return fr
end
GetSubZoneText = function() return "" end
W.rows, W.canQuery, W.queries = {}, true, {}
CanSendAuctionQuery = function() return W.canQuery, W.canQuery end
QueryAuctionItems = function(...) W.queries[#W.queries + 1] = { ... } end
GetNumAuctionItems = function() return #W.rows, #W.rows end
GetAuctionItemInfo = function(_, i) local r = W.rows[i]; if not r then return end
  return "x", 0, r[2], 1, true, 1, "", 0, 0, r[3], 0, nil, nil, nil, nil, 0, r[1], true end
W.items[785] = { "Mageroyal", 7, 9, 5 }

-- Load the Era TOC the way the client does.
local ns = {}
local toc = io.open("NeutralFlip_Vanilla.toc"):read("*a")
check(toc:find("## Interface: 11509", 1, true), "Era TOC interface")
for line in toc:gmatch("[^\r\n]+") do
  line = line:gsub("\\", "/")
  if line:match("%.lua$") then assert(loadfile(line))("NeutralFlip", ns) end
end
W.fire("ADDON_LOADED", "NeutralFlip")
W.fire("PLAYER_LOGIN"); W.runTimers()
local NF, db = KennyNeutralFlip, KennyNeutralFlipDB
check(NF and db, "addon loaded on Era")

W.prints = {}
check(#ns.Core.Startup() == 0, "no missing-API warning on Era")
W.zone = "Stormwind City"
W.fire("AUCTION_HOUSE_SHOW"); W.runTimers()
check(NF.CurrentKind() == "Alliance", "faction AH detected")

-- ordinary search page: lowest unit buyout per item, quantity summed, buyout 0 (bid only) skipped
W.rows = { { 785, 10, 3000 }, { 785, 5, 1000 }, { 785, 4, 0 }, { 2447, 1, 50 } }
W.fire("AUCTION_ITEM_LIST_UPDATE")
local m = db.houses["TestRealm-Alliance"].items[785]
check(m and m.p == 200 and m.n == 15, "search page: min unit price 200, qty 15")
check(db.houses["TestRealm-Alliance"].items[2447].p == 50, "second item recorded")

-- full scan: the update after our getAll query is the scan, not a page
check(ns.Compat.AHReady(), "AH ready on Era")
SlashCmdList["KENNYNEUTRALFLIP"]("scan")
check(#W.queries == 1 and W.queries[1][7] == true, "getAll query sent")
W.rows = { { 2318, 2, 800 }, { 2318, 1, 300 } }
W.fire("AUCTION_ITEM_LIST_UPDATE"); W.runTimers()
local s = db.houses["TestRealm-Alliance"].items[2318]
check(s and s.p == 300 and s.q == 1 and s.n == 3, "getAll scan processed: min 300, qmin 1, total 3")
check(db.houses["TestRealm-Alliance"].lastScan > 0, "scan time stored")

-- the next update is a page again
W.rows = { { 2589, 20, 400 } }
W.fire("AUCTION_ITEM_LIST_UPDATE")
check(db.houses["TestRealm-Alliance"].items[2589].p == 20, "page after scan handled as page")

-- neutral house + flip works with legacy data
W.zone = "Stranglethorn Vale"; W.subzone = "Booty Bay"
GetSubZoneText = function() return "Booty Bay" end
W.fire("AUCTION_HOUSE_SHOW"); W.runTimers()
check(NF.CurrentKind() == "Neutral", "neutral AH detected")
W.rows = { { 785, 30, 57000 } }
W.fire("AUCTION_ITEM_LIST_UPDATE")
local o = NF.Opportunities()[1]
check(o and o.itemID == 785 and o.from == "Alliance" and o.to == "Neutral", "flip found from legacy data")
check(o and o.deposit == nil and NF.FormatLine(1, o):find("deposit unknown", 1, true), "Era lists unknown deposit without inventing cash recovery")
check(NF.ProbeDepositRate() == nil, "no deposit probe without C_AuctionHouse")
-- An abandoned getAll must not promote the next ordinary page to a full scan.
W.now, W.clock = W.now + 901, W.clock + 901
SlashCmdList.KENNYNEUTRALFLIP("scan")
check(#W.queries == 2, "second getAll started")
W.fire("AUCTION_HOUSE_CLOSED")
W.fire("AUCTION_HOUSE_SHOW"); W.runTimers()
W.fire("AUCTION_ITEM_LIST_UPDATE"); W.runTimers()
check(db.houses["TestRealm-Neutral"].lastScan == 0, "cancelled getAll cannot consume search page")
W.done("NeutralFlip Era")

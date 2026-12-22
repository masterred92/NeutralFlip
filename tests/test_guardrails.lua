-- Hardcore-safe UI guards and context-aware sample/cut flags.
package.path = "tests/?.lua;" .. package.path
local W = require("mock_wow"); W.install()
local check = W.check
GetSubZoneText = function() return W.subzone end
C_Map = { GetBestMapForUnit = function() return W.mapID end }
C_AuctionHouse.CalculateCommodityDeposit = function(id, _, q)
  local i = W.items[id]; return i and math.floor(i[4] * q * (W.depositRate or 0.3)) end
W.items[785] = { "Mageroyal", 7, 9, 5 }
W.items[2589] = { "Linen Cloth", 7, 5, 13 }

local shown = 0
local origCreate = CreateFrame
CreateFrame = function(...)
  local fr = origCreate(...)
  local show = fr.Show
  fr.Show = function(self, ...) shown = shown + 1; return show(self, ...) end
  return fr
end

W.loadAddon(".", "NeutralFlip")
W.prints = {}
W.fire("PLAYER_LOGIN"); W.runTimers()
local first = table.concat(W.prints, "\n")
check(first:find("Type /nflip", 1, true), "first install prints one guide line")
W.prints = {}
W.fire("PLAYER_LOGIN"); W.runTimers()
check(#W.prints == 0, "reload/login after first run stays quiet")

local NF, db = KennyNeutralFlip, KennyNeutralFlipDB
check(db.schema == 2, "schema stays 2")
local function nsHubFlip(id)
  return KennyAddonsHub and KennyAddonsHub.Ask and KennyAddonsHub.Ask("flip", id)
end

-- High-confidence commodity sample on both houses
W.zone, W.subzone, W.depositRate = "Stormwind City", "Trade District", 0.3
W.bags[0] = { [1] = { 2447, 5 } }
W.fire("AUCTION_HOUSE_SHOW"); W.runTimers()
W.commodity[785] = { { unitPrice = 100, quantity = 40 }, { unitPrice = 150, quantity = 10 } }
W.fire("COMMODITY_SEARCH_RESULTS_UPDATED", 785)
W.fire("AUCTION_HOUSE_CLOSED")
W.zone, W.subzone, W.depositRate = "Stranglethorn Vale", "Booty Bay", 1.5
W.fire("AUCTION_HOUSE_SHOW"); W.runTimers()
W.commodity[785] = { { unitPrice = 1900, quantity = 30 } }
W.fire("COMMODITY_SEARCH_RESULTS_UPDATED", 785)

local o = NF.Opportunities()[1]
check(o and o.itemID == 785 and NF.Confident(o), "deep fresh sample is high confidence")
check(o and o.cut == 0.15, "neutral listing uses the 15% cut")
local line = NF.FormatLine(1, o)
check(line:find("after 15% cut", 1, true), "list line names the destination cut")
check(line:find("confidence high", 1, true), "high confidence labelled")
check(line:find("deposit at risk", 1, true), "known deposit shown")
check(W.tooltip(785):find("buy at Alliance, list at neutral", 1, true), "tooltip recommends a high-confidence flip")
check(nsHubFlip(785), "hub flip offered for a high-confidence sample")

-- Thin sample: one unit at the lowest buy price
db.houses["TestRealm-Alliance"].items[2589] = { p = 100, q = 1, n = 1, t = W.now }
db.houses["TestRealm-Neutral"].items[2589] = { p = 400, q = 8, n = 8, t = W.now }
local thin
for _, x in ipairs(NF.Opportunities()) do if x.itemID == 2589 then thin = x end end
check(thin and thin.thinSample and thin.lowConfidence, "one-unit buy sample flagged thin")
check(NF.FormatLine(1, thin):find("THIN SAMPLE", 1, true), "thin sample named on the list")
check(not W.tooltip(2589):find("buy at Alliance", 1, true), "tooltip does not recommend a thin sample")
check(W.tooltip(2589):find("low confidence", 1, true), "tooltip flags a thin sample")
check(not nsHubFlip(2589), "hub flip withheld for a thin sample")

-- Stale but still inside the 24h compare window
db.houses["TestRealm-Alliance"].items[2318] = { p = 50, q = 20, n = 20, t = W.now - 7 * 3600 }
db.houses["TestRealm-Neutral"].items[2318] = { p = 400, q = 20, n = 20, t = W.now }
local stale
for _, x in ipairs(NF.Opportunities()) do if x.itemID == 2318 then stale = x end end
check(stale and stale.stale and stale.lowConfidence, "7h-old price flagged stale")
check(NF.FormatLine(1, stale):find("STALE SAMPLE", 1, true), "stale sample named on the list")
check(NF.ListText():find("Low-confidence routes appear last", 1, true), "list header explains sort")
local list = NF.Opportunities()
check(list[#list].lowConfidence, "low-confidence routes sort last")

-- Unknown deposit: cash recovery stays unestimated
local saved = db.rates.neutral
db.rates.neutral = nil
local unknown = NF.ItemRoutes(785, W.now, {})[1]
check(unknown and unknown.deposit == nil, "missing rate leaves deposit unknown")
check(NF.FormatLine(1, unknown):find("deposit unknown; cash recovery not estimated", 1, true), "unknown deposit named")
check(NF.RecoveryUnits(unknown) == nil, "no cash recovery without a deposit")
db.rates.neutral = saved

-- Combat: no copyable window, no scan, tooltip still works, no AH writes
W.combat = true
shown = 0
W.prints = {}
SlashCmdList.KENNYNEUTRALFLIP("")
check(shown == 0 and W.prints[#W.prints]:find("not in combat", 1, true), "list window stays closed in combat")
SlashCmdList.KENNYNEUTRALFLIP("report")
check(shown == 0, "report window stays closed in combat")
W.replicateRequested = nil
SlashCmdList.KENNYNEUTRALFLIP("scan")
check(not W.replicateRequested, "scan refused in combat")
W.commodity[2447] = { { unitPrice = 80, quantity = 10 } }
W.fire("COMMODITY_SEARCH_RESULTS_UPDATED", 2447)
check(db.houses["TestRealm-Neutral"].items[2447] == nil, "commodity search ignored in combat")
local tt = W.tooltip(785)
check(tt:find("NeutralFlip", 1, true), "tooltip still adds lines in combat")
W.combat = false
shown = 0
SlashCmdList.KENNYNEUTRALFLIP("")
check(shown >= 1, "list window opens out of combat")

W.done("NeutralFlip guardrails")

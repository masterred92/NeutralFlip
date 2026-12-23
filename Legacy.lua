-- Classic Era only (loaded by NeutralFlip_Vanilla.toc). Era has no C_AuctionHouse: it uses the older
-- QueryAuctionItems / GetAuctionItemInfo calls. This file swaps the five auction-house reads in
-- ns.Compat for versions of them that use those calls. It reads only what the AH already shows you.
local _, ns = ...
local C = ns.Compat
if C_AuctionHouse ~= nil or not GetNumAuctionItems then return end -- Forever/Retail: nothing to do

local scanRequested = false
C.LEGACY_AH = true
function ns.ClearLegacyRequest() scanRequested = false end

function C.AHReady()
  if not CanSendAuctionQuery then return false end
  local canQuery, canQueryAll = CanSendAuctionQuery()
  return canQuery == true and canQueryAll == true
end

-- One whole-house query ("getAll"); the client allows it about once every 15 minutes.
function C.AHReplicate()
  if not (QueryAuctionItems and C.AHReady()) then return false end
  scanRequested = true
  QueryAuctionItems("", nil, nil, 0, false, 0, true, false, nil)
  return true
end

function C.AHNumReplicate()
  local shown = GetNumAuctionItems("list")
  return C.SafeNumber(shown) or 0
end

-- itemID, name, count, buyout for one row (0-based index, same as the Forever call), or nil.
function C.AHReplicateRow(i)
  local name, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, itemID = GetAuctionItemInfo("list", i + 1)
  itemID, count, buyout = C.SafeNumber(itemID), C.SafeNumber(count), C.SafeNumber(buyout)
  if not (itemID and count and count > 0 and buyout and buyout > 0) then return nil end
  return itemID, C.Safe(name), count, buyout
end

-- { { itemID, price (lowest unit buyout), quantity } } from the page of results on screen.
function C.AHBrowse()
  local by, out = {}, {}
  for i = 0, C.AHNumReplicate() - 1 do
    local itemID, _, count, buyout = C.AHReplicateRow(i)
    if itemID then
      local unit = math.floor(buyout / count)
      local r = by[itemID]
      if not r then r = { itemID = itemID, price = unit, quantity = 0 }; by[itemID] = r; out[#out + 1] = r end
      if unit < r.price then r.price = unit end
      r.quantity = r.quantity + count
    end
  end
  return out
end

-- Era has no commodity search; ordinary searches arrive through AHBrowse.
function C.AHCommodity() return {} end

-- AUCTION_ITEM_LIST_UPDATE fires for both kinds of query. "replicate" when it answers our getAll.
function C.AHListKind()
  if scanRequested then scanRequested = false return "replicate" end
  return "browse"
end

-- Same return positions as C_AuctionHouse.GetReplicateItemInfo (itemID 17th, "all data loaded" 18th).
-- NeutralFlip.lua's row check uses this instead of the Forever call when it is present.
function ns.LegacyRawRow(i)
  local a, b, c, d, e, f, g, h, j, k, l, m, n, o, p, q, itemID = GetAuctionItemInfo("list", i + 1)
  return a, b, c, d, e, f, g, h, j, k, l, m, n, o, p, q, itemID, itemID ~= nil
end

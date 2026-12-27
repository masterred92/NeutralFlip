# Changelog

## 0.4.5
- Repeated auction house updates no longer restart the wait for a full scan. If the results change during processing, NeutralFlip discards the partial count and reads the new results.
- If NeutralFlip fails to send a request, you can retry without an extra 15-minute addon cooldown. Requests already sent still respect the cooldown.
- Chat confirms when the full auction list arrives. Use `/nflip status` or `/nflip report` to see rows processed, elapsed time and which addon holds the shared cooldown when idle.
- Classic Era now clears cancelled full-scan requests so your next ordinary search stays a search.
- Supports WoW: Forever 1.60.1 and 1.60.2.

## 0.4.4
- Combat: `/nflip`, `/nflip report` and `/nflip way` wait until combat ends so the copyable window cannot steal movement keys. Auction reads still pause in combat. Login and `/reload` stay quiet after the one-line first-run guide.
- Routes flag stale samples (either price older than 6 hours), thin samples (few units listed or unknown quantity at the lowest buy price) and thin markets. Those routes sort last. The tooltip recommends a buy only when the sample is high confidence.
- Each listed route shows the destination cut, both price ages, and whether the deposit and cash recovery are known. Unknown deposits stay unknown.
- Saved data schema, Forever (16001) and Classic Era (11509) paths, and existing settings are unchanged.

## 0.4.3
- KennyShared 2.0.1: settings load safely after going back to an older version of the addon; saved data from a newer version no longer causes a Lua error on login.

## 0.4.2
- Find the ranked list with /nflip from the welcome message, auction house and price tooltip. Empty results explain missing or stale prices, unmatched items or insufficient margins.
- Added: WoW Classic Era (1.15.9) support through `NeutralFlip_Vanilla.toc` and `Legacy.lua`, using the older Era auction-house calls. No deposit-at-risk figure on Era. Forever is unchanged.

## 0.4.1
- Cancel pending and chunked scans on a new result, AH close, market correction or price wipe; never mark empty, incomplete or timed-out snapshots successful.
- Keep known faction and neutral price buckets isolated; pause recording at unknown locations or deposit-rate conflicts until confirmed.
- Bind delayed deposit checks to their own AH session, and show generation-safe scan status and market diagnostics in /nflip status and /nflip report.
- Preserve saved data, settings, integrations and packaging. Add mock regressions for scan and market lifecycle.

## 0.4.0
- Adds conditional cash recovery: minimum units that must sell at the observed listing price to recover acquisition outlay and one failed posting's estimated deposit on unsold units. Unsold stock is assigned no cash proceeds, not zero asset value.
- Unknown deposits remain unknown; listing quantity is not demand.

## 0.3.4
- Rejects malformed, undated, future-dated and stale comparison records.
- Estimated profit is conditional on selling the listed quantity; unknown deposits and buy quantities are labelled.
- No change to saved data schema or manual auction controls.

## 0.3.3
- Fixed: the deposit-rate check could measure the minimum deposit or copper rounding instead of the auction house's rate when the item it tried was cheap (Blizzard announced the minimum deposit drops from 1 silver to 1 copper with the November 17 maintenance, and deposits are whole copper). It now tries your highest vendor-price items first and only keeps a deposit above 20 copper that also doubles when the stack doubles, so no minimum deposit is mistaken for the rate; with only cheap items in your bags it skips the check instead of storing a wrong rate.
- Deposit rates saved by earlier versions are cleared once (they may be the old 1 silver minimum); your next auction house visit learns them again. Prices and /nflip here settings are kept.

## 0.3.2
- Quieter: the first-login welcome is one line instead of four.
- Quieter: the 'this is the ... auction house' line shows once per auction house per session (or when there are flips), not on every visit.

## 0.3.1
- `/nflip wipe` at an open auction house no longer stops later searches there from being recorded.
- Cut percentages show exactly (7.5% instead of 7%).
- `/nflip status` says so when no prices are recorded yet.

## 0.3.0
- One scan feeds every addon: when PriceLog, MatTooltip or GoldPerSpot is installed, an AH scan is shared, never repeated within 15 minutes.
- Each side's price now shows its own age, and an empty list says when you last scanned.
- A short guide on first login.
- Tooltip: one block shared with MatTooltip, so the AH price is never shown twice.
- Shows as one entry in the shared "Kenny's addons" display-bar menu.
- `/nflip debug` checks your setup: client version, every game API the addon needs, and which of Kenny's other addons it is working with.
- A loud chat warning if this client is missing an API the addon needs, instead of failing silently.
- English text now lives in `Locales/enUS.lua`, ready for translations.
- Shared code (KennyShared) is identical in every addon of the family and checked in CI, along with every Blizzard API call (against the Forever UI source) and every DBM/BigWigs/Questie API call (against their source).

## 0.2.0
- `/nflip way [bootybay|gadgetzan|everlook]`: a TomTom arrow to a neutral AH (needs TomTom). The spots are approximate and get you to the town.
- LibDataBroker display (Titan Panel, ChocolateBar, Bazooka...): flip count, top five in the tooltip, left-click opens the list, right-click sets the TomTom arrow.
- Tests now fail CI on any luacheck warning, and the API check also covers TomTom and LibDataBroker calls.

## 0.1.0 (first public release)
- Added the CurseForge project ID to the TOC for automatic packaging, and an icon for the AddOns list (`media/icon.tga`).
- First version. Keeps faction and neutral AH prices apart, detected by zone or map, with a deposit-rate cross-check and a manual override.
- Lists flips in both directions, net of the 5%/15% cut, with deposit at risk, freshness and quantity caps, and a thin-market flag.
- Tooltip shows both prices and the flip. Uses your own searches and full scans, including scans started by PriceLog or MatTooltip.
- Game version: WoW: Forever 1.60.1 (Interface 16001).

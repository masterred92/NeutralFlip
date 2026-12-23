<p align="center"><img src="media/logo.png" alt="NeutralFlip logo" width="200"></p>

# NeutralFlip (WoW: Forever) v0.4.5

**Type `/nflip` to open the ranked flip list.** Search for the same item at your faction auction house and a neutral auction house (Booty Bay, Gadgetzan or Everlook), or run `/nflip scan` at each. Open `/nflip` again to compare both directions. By default, both prices must be from the last 24 hours.

Routes are ranked by estimated total profit after the auction cut if all units sell. Low-confidence routes (thin market, thin sample, or a price older than 6 hours) appear last and are flagged. If the list is empty, it explains which market needs prices, whether the item records overlap, or whether the margins are too small.

The list includes conditional cash recovery when the deposit is known: how many units need to sell to recover acquisition outlay and one failed posting on unsold units. This is not a probability of sale.

[![MasterRed](https://img.shields.io/badge/MasterRed-Play%20smarter%20%7C%20Know%20more-DB353A?labelColor=141416)](https://github.com/masterred92) ![Independent developer](https://img.shields.io/badge/Independent-Developer-E7E7EA?labelColor=141416)

**Compare faction and neutral auction house prices; identify potential opportunities, not guaranteed profits.**

[Explore the MasterRed addon collection](https://github.com/masterred92)


[![Tests](https://github.com/masterred92/NeutralFlip/actions/workflows/tests.yml/badge.svg)](https://github.com/masterred92/NeutralFlip/actions/workflows/tests.yml) [![WoW: Forever](https://img.shields.io/badge/WoW%3A%20Forever-Interface%2016001-c8a165)](https://github.com/masterred92/NeutralFlip/blob/main/NeutralFlip.toc) [![Release](https://img.shields.io/github/v/release/masterred92/NeutralFlip?label=release)](https://github.com/masterred92/NeutralFlip/releases) [![License: MIT](https://img.shields.io/github/license/masterred92/NeutralFlip)](https://github.com/masterred92/NeutralFlip/blob/main/LICENSE) [![CurseForge](https://img.shields.io/badge/CurseForge-NeutralFlip-f16436)](https://www.curseforge.com/wow/addons/neutralflip)

In WoW: Forever each faction has its own auction house. The goblin auctioneers in **Booty Bay, Gadgetzan and Everlook** run the only cross-faction market. Prices there often differ a lot from your faction's house (see [auctionhouse.fyi Horde vs Alliance](https://auctionhouse.fyi/horde-vs-alliance)).

NeutralFlip keeps **separate prices for your faction AH and the neutral AH**. It then tells you which items are worth carrying across, after the cut:

```
1. Mageroyal: BUY at Alliance AH at 1s or less (x30) -> LIST at neutral AH at 18s 99c -> +15s 14c each, about 4g 54s total [data 2h old, deposit at risk 2s 25c]
```

- **Both directions:** faction to neutral, and neutral to faction.
- **Net of the cut:** each listing is priced 1c under the lowest one you saw, and the profit shown is after the 5% faction or 15% neutral cut.
- **Filters:** a flip only shows if its profit is at least 20% of the buy price and at least 50c a unit. Prices older than 24 hours are ignored.
- **Quantity:** capped at what's listed at the lowest price and at what the other house lists.
- **Deposit at risk:** you get the deposit back if the item sells. The rate is checked with `C_AuctionHouse.CalculateCommodityDeposit` shortly after opening a recognized AH, when suitable item data is available. If the deposit is unknown, cash recovery is not estimated.
- **Thin-market flag:** shown when the gap is 20x or more, because that's usually a troll listing.
- **Thin-sample flag:** shown when the buy side has fewer than 2 units at the lowest price, the quantity at that price is unknown, or either house lists fewer than 3 units.
- **Stale-sample flag:** shown when either price is older than 6 hours. The route stays listed until 24 hours, with the age of each side.
- **Tooltip:** adds one or two lines: both prices, plus the flip if it is high confidence. Low-confidence routes point you to `/nflip` instead of a buy line.
- **Combat:** `/nflip`, `/nflip report` and `/nflip way` wait until you leave combat so the copyable window cannot steal movement keys. Tooltips still add their lines.

**WoW Classic Era (1.15.9):** `NeutralFlip_Vanilla.toc` (Interface 11509) loads `Legacy.lua`, which reads the older Era auction-house calls (search pages and one full scan with `/nflip scan`). Prices, flips, tooltip and `/nflip` work the same. There is no deposit-at-risk figure on Era, so cash recovery stays unestimated. Report anything odd with `/nflip report`. Retail is not supported: Retail has one cross-faction auction house, so there is nothing to compare.

**It never buys, posts or clicks anything.** It only records prices the AH already shows you, from your own searches or a full scan you start yourself. It also picks up full scans started by PriceLog or MatTooltip. You make every purchase and post.

**Good to know:** the 5% faction / 15% neutral cuts come from [AHledger](https://ahledger.com/wow-forever/auction-house), and you can change them with `/nflip cut`. Unknown or conflicting locations pause recording; a deposit-rate conflict also pauses automatic recording until you explicitly confirm the market. If a spot is detected as the wrong auction house, `/nflip here neutral` or `/nflip here faction` fixes it for that spot.

Full scans are committed only after all rows have been inspected. Empty, incomplete, interrupted and timed-out scans do not update the last successful scan. `/nflip status` and `/nflip report` show the market classification and scan outcome.

**Extras**
- **TomTom arrow:** `/nflip way` points a TomTom arrow at the nearest neutral AH (Gadgetzan on Kalimdor, Booty Bay in the Eastern Kingdoms), or `/nflip way everlook`. Only if TomTom is installed. It sets a waypoint; you do the walking.
- **LDB display:** with Titan Panel, ChocolateBar, Bazooka or another LibDataBroker display, NeutralFlip shows the number of flips, the top five in its tooltip, opens the list on left-click and sets the TomTom arrow on right-click.

**Works with:** PriceLog (uses its saved prices; one scan feeds both), MatTooltip (one tooltip block, no repeated AH price), GoldPerSpot (shows the flip value of farmed items). Works fully on its own.

Estimated profit is conditional on all units selling; listed quantity is not measured demand.

## Download
- **CurseForge:** https://www.curseforge.com/wow/addons/neutralflip. Author: [MasterRed92](https://www.curseforge.com/members/masterred/projects).
- **GitHub:** [Releases](https://github.com/masterred92/NeutralFlip/releases) · [Issues](https://github.com/masterred92/NeutralFlip/issues)
- **Companion addons** (optional, they share AH scans): [PriceLog](https://github.com/masterred92/PriceLog) · [MatTooltip](https://github.com/masterred92/MatTooltip) · [GoldPerSpot](https://github.com/masterred92/GoldPerSpot) · [Dwarf Explorer's Bible](https://www.curseforge.com/wow/addons/dwarf-explorers-bible)

## Commands
`/nflip` lists flips (copyable) · `scan` (at an open AH, out of combat, about every 15 min) · `here neutral|faction|auto` · `status` · `cut faction 0.05` · `cut neutral 0.15` · `age 24` · `margin 0.2` · `tooltip` · `report` · `wipe`

## Install
Put the `NeutralFlip` folder in `World of Warcraft\_forever_\Interface\AddOns\` and restart the game or `/reload`.

## In-game test checklist (launch day)
1. NeutralFlip appears in the AddOns list and isn't marked "out of date". `/nflip` opens the window, which says "Nothing worth carrying yet".
2. **Faction AH** (e.g. Stormwind or Orgrimmar): chat says "this is the Alliance/Horde auction house". It must NOT say neutral.
3. Search for a herb, e.g. Peacebloom. `/nflip status` shows prices for `<realm>-<faction>`.
4. Wait about 2 seconds with something sellable in your bags. `/nflip status` should show a learned faction deposit rate, not "?".
5. **Neutral AH** (Booty Bay, Gadgetzan or Everlook): chat says "this is the neutral auction house". If it doesn't, type `/nflip here neutral` and note the zone/subzone from `/nflip report` for a bug report.
6. Search the same herb there. `/nflip status` should show a separate `<realm>-Neutral` bucket, and the faction price must be unchanged.
7. Check that the neutral deposit rate differs from the faction one, which confirms the deposit cross-check works. Also check whether the 15% cut matches a real sale mail, and fix it with `/nflip cut neutral` if not.
8. `/nflip` lists flips with sensible numbers. Spot-check one by hand: listAt × (1 − cut) − buy.
9. Hover the item. The NeutralFlip line shows both prices. Polestar, MatTooltip and other tooltip addons' lines must still show.
10. Optional: `/nflip scan` at an AH reports "saved N prices" within about a minute, with no lag spike or Lua error. Run it again straight away and it should refuse with a cooldown message.
11. Hover items during combat: no errors, no "action blocked" messages.
12. `/reload` keeps everything. `/nflip report` opens a copyable window.
13. In the AddOns list (character select or Esc > AddOns), NeutralFlip shows its icon. If it shows a blank or green square, report it; the addon still works.
14. With TomTom: `/nflip way` in Kalimdor sets an arrow to Gadgetzan, in the Eastern Kingdoms to Booty Bay. If the arrow points somewhere odd, the Forever map IDs differ (report `/nflip report`).
15. With Titan Panel or ChocolateBar: the NeutralFlip display shows the flip count; hover and click work.

## Licence
MIT. Written from scratch; no code copied from other addons.

## Development
`tests/run.sh [path-to-wow-ui-source-forever]` runs `luac -p`, luacheck, the mock-client tests and (with a path) the API check against Blizzard's UI source. GitHub Actions runs the same on every push. Releases are packaged by [BigWigsMods/packager](https://github.com/BigWigsMods/packager) only when a `v*` tag is pushed.

## More from MasterRed

- [Price Log](https://github.com/masterred92/PriceLog)
- [GoldPerSpot](https://github.com/masterred92/GoldPerSpot)

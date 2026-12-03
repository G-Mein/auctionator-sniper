# AuctionatorSniperBuyout

Companion addon for **Auctionator** on **WoW Forever (`1.60.1.71037`, `## Interface: 16001`)**.
After every Auctionator Full Scan (standard Incremental Scan, Replicate Scan, or existing Auctionator database), it finds all vendorable items whose Auction House buyout price is below their NPC vendor sell value and lets you buy them safely via hardware click.

- **Repository:** https://github.com/G-Mein/auctionator-sniper
- **Required Dependency:** **Auctionator** (`## Dependencies: Auctionator` / `## RequiredDeps: Auctionator` - this addon will not load without Auctionator installed)
- **Languages (5 Locales):** English (`enUS`/`enGB`, default), German (`deDE`), Spanish (`esES`/`esMX`), French (`frFR`), and Russian (`ruRU`)

## Installation
- **CurseForge:** Install directly via the CurseForge App (requires **Auctionator** as a required dependency).
- **Manual:** Copy the `AuctionatorSniperBuyout` folder into `<WoW>\_forever_\Interface\AddOns\AuctionatorSniperBuyout\` alongside **Auctionator**.

## Features
- **Native AH Tab `Sniper`:** Integrates as the 5th Auctionator tab in the Auction House (existing tabs 1..4 remain untouched) and shows the current hit count `Sniper (N)` in the tab label.
- **Automatic Scan Analysis:** Automatically reacts to Auctionator Full Scans (`IncrementalScan` & `ReplicateScan`) as well as manual buttons in the tab (`Full Scan`, `Replicate`, `Check DB`).
- **Exact Vendor Profit Calculation:** Filters for `sellPrice > 0`, excludes Battle Pets, WoW Tokens, non-vendorable items, and bid-only auctions without buyout, calculating in exact 1c copper granularity.
- **Flexible Sorting & Live Filters:**
  - Quick toggles: **By Profit** (`totalProfit` descending) and **By Item (A-Z)** (`name` ascending)
  - Clickable column headers for Item Name, Qty, Buyout, Vendor, Profit/pc, and Total Profit
  - Live filters: search box, minimum profit presets (`All`, `1s`, `10s`, `1g`), minimum margin (%), and hide own auctions
- **Safe Live Direct-Buy:**
  - Clicking an item first verifies live Auction House listings (with reload protection and filtering of own/account auctions).
  - **Single Items:** `Buy Now` via `PlaceBid` (optional double-click safety confirmation).
  - **Commodities:** Selectable quantity (`Qty` field + `Max`), Click 1 locks live price (`StartCommoditiesPurchase`), hard profit guard automatically cancels if the price rises above vendor/limit, Click 2 purchases (`ConfirmCommoditiesPurchase`).
  - **Session Counter:** Tracks total bought quantity and realized net profit.

## Slash Commands
- `/asb` or `/sniper` -> Open the Sniper tab (when AH is open) or settings
- `/asb scan` -> Start Auctionator Full Scan
- `/asb replicate` -> Start Replicate Scan
- `/asb db` -> Immediately scan the stored Auctionator database
- `/asb options` -> Open Blizzard addon settings
- `/asb status` -> Print current scan and session status in chat

## In-Game Verification Checklist (WoW Forever 16001)
Statically verified against Auctionator v352 and `Wow.exe`. After first login, quickly verify:
1. Open the Auction House -> `Sniper` tab appears without Lua errors; tabs 1..4 remain unchanged.
2. Run Full Scan / Replicate -> result table populates; sorting (`By Profit` & `By Item (A-Z)`) works cleanly.
3. Click an item & test: live verification, single-item purchase (`PlaceBid`), and 2-click purchase + cancel on a commodity listing.

# Changelog - AuctionatorSniperBuyout

## v1.1.1 (2026-12-03)
- Changed: Translated `README.md` and `CHANGELOG.md` to English as the primary documentation language.

## v1.1.0 (2026-12-03)
- Added: Full 5-language localization (`Locale.lua`: `enUS`/`enGB` default + `deDE`, `esES`/`esMX`, `frFR`, `ruRU`) for the UI tab, tooltips, scanner, buyer, options, slash commands, and TOC `Notes-*`.
- Added: CurseForge packaging via `.pkgmeta` (`package-as: AuctionatorSniperBuyout`, `manual-changelog: CHANGELOG.md`, `ignore` list), `512x512` `AuctionatorSniperBuyout.png` logo, and `## X-Website` (`https://github.com/G-Mein/auctionator-sniper`).
- Changed: Declared explicit required dependency on **Auctionator** via `## Dependencies: Auctionator` and `## RequiredDeps: Auctionator` in `.toc` and `README.md`, and adjusted UI button widths and summary anchor for localized labels.

## v1.0.0 (2026-11-24)
- Added: Companion addon `AuctionatorSniperBuyout` for WoW Forever `16001` (`Dependencies: Auctionator` v352).
- Added: Native 5th AH tab `Sniper` via `Auctionator.Tabs.Register` + `LibAHTab-1-0` with custom `256x256` medallion artwork `logo.tga`.
- Added: Automatic analysis after Auctionator Full Scan (`IncrementalScan` + `ReplicateScan`) plus manual DB analysis with time-sliced batches and asynchronous item data resolution.
- Added: Sorting by total/unit profit, item name (A-Z), buyout, vendor value, and quantity, plus text search and minimum profit/margin filters.
- Added: Safe hardware-click direct-buy state machine for non-commodities (`PlaceBid`) and commodities (`StartCommoditiesPurchase` -> hard vendor-price guard -> 2-arg `ConfirmCommoditiesPurchase`) including browse fallback for Replicate gear.
- Added: Blizzard Settings integration (`/asb`, `/sniper`, Addon Compartment, Reset).

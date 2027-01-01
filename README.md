# RepFarmer

**Version:** 0.1.2

<p align="center">
  <img src="assets/logo.png" alt="RepFarmer logo" width="200" />
</p>

**Farm reputation and Merchant's Favor without burning through your gold.**

RepFarmer is a World of Warcraft Forever addon that helps you spot profitable **Craftsman's Writs**, fill **Waylaid Crates** for less, bulk-shop at the Auction House, and plan grouped deliveries across Azeroth.

## Why use RepFarmer?

- **Earn reputation and keep your gold** — See estimated profit and cost per reputation point across all 150 Craftsman's Writs.
- **Pay less for Merchant's Favor** — Compare all 30 Waylaid Crates and every fill option side by side.
- **Shop entire zones in one click** — Select profitable zones and build a single Auctionator shopping list that skips what you already carry.
- **Put your professions to work** — Automatically compares crafting a supply yourself against buying it off the Auction House.
- **Spend less time travelling** — Tracks your active writs and crates, combines missing items, and sorts turn-ins from nearest to farthest.

---

## Make gold while farming reputation

Open the **Explore → Writs** tab to compare all 150 Craftsman's Writs, grouped by delivery zone and color-coded by tier: **green** for Journeyman, **blue** for Expert, and **purple** for Artisan.

- **Zone summaries at a glance:** Every zone header shows **Net profit** and **Total cost** for its unfinished profitable writs—even while collapsed—so you can tell immediately if a trip is worth your time.
- **Clear profit and cost breakdowns:** Each writ displays its estimated gain (**+**) or loss (**−**) alongside profit per reputation point. Click any row to expand its **Costs** and **Rewards** inline.
- **Never re-buy completed writs:** Writs you have already turned in are hidden automatically. Click **Show done** if you want to see completed orders listed at the bottom of each zone.
- **Sort and filter your way:**
  - **Value** — Best cost per reputation point.
  - **Zone** — Alphabetical zones, sorted by Value inside each zone.
  - **Proximity** — Nearest turn-ins first, with live distances in yards as you move.
  - **Price** — Cheapest writ first.
  - **Name** — Alphabetical by item name.
  - Type in the search box to filter by item, customer, zone, or tier—or click any blue zone name on a writ to focus on just that zone (click it again or click **×** to clear).

---

## Get more Merchant's Favor for your gold

Switch to **Explore → Merchant's Favor** to compare all 30 Waylaid Crates.

- **Cheapest fill first:** Each crate displays the lowest-cost complete bundle with known prices, its total cost, and the cost per Favor in parentheses.
- **Compare every option:** Click any crate to view its Favor under **Rewards** and every fill option under **Costs**. Alternative bundles appear in gray with their stored Auction House cost so you can spot backups when stock is low.
- **Search by material:** Filter by crate name or bundle item to see the best use for materials you want to farm or buy.
- **Smart bundle shopping:** When you click **Shop...** at the Auction House, RepFarmer can favor another fill bundle if you already carry some of its materials.

---

## Spend less time at the Auction House

When **Auctionator** is installed and the Auction House is open, RepFarmer turns your research directly into ready-to-buy shopping lists.

### Shop whole zones at once

Check one or more zone headers on the **Writs** tab (you don't even need to expand them), then click **Shop** beside **Tracking**.

RepFarmer builds a single Auctionator search for **all unfinished profitable writs and their missing supplies** across your selected zones—even if those zones are collapsed or filtered out. Shared materials are combined and items already in your bags are counted only once. A checked, disabled box means you have already finished every profitable writ in that zone.

### Protection against stale prices

After **Shop...** or **Shop** finishes scanning, RepFarmer refreshes its prices. If live listings mean a writ is no longer profitable, RepFarmer automatically trims the temporary Auctionator list down to the writs that still qualify (or clears it if none remain).

### Automatic profession comparisons

Open your character's profession windows once and RepFarmer saves your known recipes per character. It compares crafting whole batches (at minimum yield, using Auctionator's auction and vendor prices) against buying the finished item. When crafting is cheaper, **Shop...** searches for the missing reagents instead.

### Inventory-aware and safe

- Skips items already in your bags and vendor-sold items.
- Uses exact searches except for **Green Lens** and **Orcish War Leggings**, so variants like *Green Lens of Healing* still match.
- **Never buys automatically.** You always review live listings and confirm every purchase in Auctionator.

---

## Plan your supplies and deliveries

Once you have writs or crates in your bags (or an active writ quest), switch to **Tracking**. The plan updates automatically as you loot items, collect mail, accept writs, and turn in quests.

1. **Get missing items** — Combines everything you still need after subtracting what is in your bags (bank and mail do not count). Click **Buy...** for a single item, **Buy All** on a section or grouped turn-in, or **Shop missing** to search for every shortage at once. *(In Tracking, **Buy...** searches for the finished item even if crafting it is cheaper.)*
2. **Fill your Waylaid Crates** — Writs get first claim on carried supplies. Each crate then chooses the cheapest remaining fill, preferring complete bundles you already have on hand. Hover a shortage to see alternative fills.
3. **Travel** — Groups your turn-ins by zone and customer, ordered nearest first with live distances in yards. Hover any stop for the full list. Sealed crates automatically route to your faction hub: **Marcy Baker** in Redridge Mountains (Alliance) or **Dokimi** in The Barrens (Horde).

> **Tip:** Open sealed writs to reveal their orders. Right-click any writ marked **(accept)** before heading out, and keep the writ item itself in your bags for turn-in.

**Example:** Carrying writs for *Elixir of Lesser Agility*, *Heavy Quiver*, and *Red Woolen Boots* while already holding the elixir and quiver creates one shopping step for the boots and one combined trip to **Ziz Fizziks** in Stonetalon Mountains.

---

## Getting started

1. Install **RepFarmer** (and **Auctionator** for prices and Auction House shopping).
2. Update your prices in **Auctionator** at the Auction House.
3. Open each of your character's **profession windows** once so RepFarmer can price your recipes.
4. Click the **scroll icon** on the minimap or type **`/repfarmer`** or **`/rpf`** in chat to open RepFarmer.
5. Check **Explore** for profitable zones or cheap crates, shop at the Auction House, then follow **Tracking** to turn everything in.

### Quick controls

- **Minimap scroll icon**, **`/repfarmer`**, or **`/rpf`** — Open or close the window.
- **`/rpf explore`** / **`/rpf track`** — Jump straight to a tab.
- **Click any row** — Expand or collapse its **Costs** and **Rewards** inline.
- **Refresh** — Re-read Auctionator's stored prices from anywhere.
- **Drag title bar** to move, **mouse wheel** or **Prev / Next** to scroll, and **Escape** to close.

---

## Understanding prices and rewards

| Term | What it means |
| --- | --- |
| **Profit** | Estimated Coin Pouch payout minus the cost of buying the writ and its supplies from scratch (**+** gain, **−** loss). |
| **Value** | Effective cost per point of reputation (after subtracting the estimated Coin Pouch) or per point of Merchant's Favor. |
| **Price** | Stored cost of the writ or empty crate itself. |
| **Fill only** | Partial estimate shown when the writ or empty crate price is unknown—assumes you already own it. |
| **Remaining cost** | Shown in **Tracking**. Excludes items already in your bags, so an estimated gain in Tracking does not reflect earlier spending. |

### Worked example

Suppose an **Expert** writ costs **30s** and its required supplies cost **1g 20s** (total cost **1g 50s**). With an estimated Coin Pouch reward of **2g**, turning it in earns an estimated **+50s profit** along with **225 reputation**.

### Writ reward estimates

| Writ tier | Level | Base rep | Max Coin Pouch | Estimated pouch (80%) |
| --- | ---: | ---: | ---: | ---: |
| Journeyman | 10 | 175 | 1g | 80s |
| Expert | 20 | 225 | 2g 50s | 2g |
| Artisan | 35 | 300 | 6g | 4g 80s |

### Waylaid Crate Favor

Crates use player-reported Favor values from Apprentice through Artisan: **5, 10, 15, and 20 Favor** for gathered goods, and **10, 20, 30, and 40 Favor** for crafted goods.

*All prices come from Auctionator's stored data. Actual Coin Pouch payouts vary, and estimates cannot guarantee live Auction House stock, quantity pricing, or availability.*

---

## Frequently asked questions

**Do I need Auctionator?**
Auctionator is optional, but strongly recommended. Inventory tracking, crate planning, and delivery routes work without it; price estimates and Auction House shopping require Auctionator.

**Does RepFarmer scan the Auction House or buy items automatically?**
No. RepFarmer never starts an Auction House scan and never buys anything on its own. It reads Auctionator's stored data and opens temporary shopping lists so you can review live listings and buy what you want.

**Does it work for both Alliance and Horde?**
Yes. RepFarmer detects your character's faction automatically, showing the right reputation faction (*Azeroth Commerce Authority* or *Durotar Supply and Logistics*) and routing sealed crates to your faction's turn-in hub.

**Does it know which writs I have already completed?**
Yes. Completed writs are hidden by default on the **Writs** tab and excluded from zone profit totals and bulk shopping. Use **Show done** if you want to view them.

**Does Tracking check my bank or mailbox?**
No—only items currently in your bags are counted. Collect purchases from the mailbox and grab supplies from your bank to update your plan automatically.

**Why do some rows show `?` or `Fill only`?**
A **`?`** means Auctionator does not have a stored price for that item (or one of its reagents) yet. **`Fill only`** means the supply cost is known, but the writ or empty crate itself has no stored price. Run an Auctionator scan and click **Refresh** to fill in missing prices.

**What if I learn new recipes or switch professions?**
Open your profession window again so RepFarmer updates your saved recipe list for that character.

**What languages are supported?**
The RepFarmer interface and catalog filters are in English. Auction House shopping uses localized item names from your WoW client where available.

---

## Credits and data sources

- Reward rules and one-time completions follow [Blizzard's WoW Forever hotfixes](https://worldofwarcraft.blizzard.com/en-us/news/24315281/wow-forever-hotfixes-december-15-2026).
- Faction crate hubs reference [Method's Waylaid Crates & Merchant's Favor guide](https://www.method.gg/wow-forever/how-to-get-waylaid-crates-and-merchants-favor-in-wow-forever).
- Comparison features and reward estimates were inspired by [Auctionator Profiteer](https://www.curseforge.com/wow/addons/auctionator-vendor-sniper-crafting).
- Writ, quest, objective, destination IDs, and coordinates were cross-checked with Forever data from **QuestieDB**; crate contents and sealed item IDs come from Forever item data in **KeepOrToss**. Neither addon is required to use RepFarmer.

Interested in local testing or contributing? See [DEVELOPMENT.md](DEVELOPMENT.md).

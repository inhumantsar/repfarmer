# RepFarmer

A standalone WoW Forever window for comparing Craftsman's Writs and Waylaid Crates, then planning supplies and turn-ins. Targets interface `16001` and Lua 5.1.

## Local testing

Run `./scripts/link-addon.sh` from the repository root. It links the checkout’s `RepFarmer/` directory into the local Steam WoW Forever installation alongside StackChat and Sniper. For another installation, pass the full path to its `_forever_/Interface/AddOns` directory as the first argument. The script leaves existing files and unrelated links intact.

Restart WoW after creating the link and enable RepFarmer. Use `/reload` after Lua edits. Install Auctionator for prices and shopping. Inventory and quest tracking work without it.

Do not create local zip files. GitHub Actions will package public releases when release automation is added.

Use **/repfarmer** or **/rpf** to toggle the window. **/rpf explore** and **/rpf track** go straight to a tab. Drag the title bar to move the window. Scroll with the mouse wheel or use **Prev** and **Next**. Press Escape to close.

Click an order, crate or tracking step to expand its costs and rewards inline. Click it again or click its breakdown to collapse it. Opening another row closes the first one. Long breakdowns scroll with the rest of the list. The shopping buttons work independently.

## Explore

- **Writs** compares 150 orders grouped by delivery zone. Title colors indicate the tier: green for Journeyman, blue for Expert and purple for Artisan. Filter by item, customer, zone or tier. **Show done** puts completed orders last within each zone.
- **Sort** ranks zones by their best matching writ, then sorts the writs inside each zone. **Value** uses cost per reputation point, **Price** uses the writ price and **Name** uses the item name. **Zone** lists zones alphabetically and sorts their writs by Value.
- **Proximity** ranks zones by their nearest turn-in, then orders each zone's deliveries by straight-line distance in yards. Distances update as you move. Unmeasurable distances come last, with Value breaking ties. If your position is unavailable, the list falls back to Value.
- Zone groups start collapsed. Click a header to expand or collapse just that zone. Its checkbox selects the zone without expanding it. To filter instead, click a blue zone name on an individual writ. Click the blue name again or use the **×** above the list to clear the filter.
- **Merchant's Favor** compares 30 crates. Filter by crate or bundle material. Each row shows the cheapest complete bundle with known prices, the total cost and the cost per Favor in parentheses. Expand **Rewards** to see the Favor amount. Expand the crate to see all fill options under **Costs**. Only the first bundle counts toward the total. Gray alternatives show the full bundle’s stored Auction House cost in muted red, with **?** for missing prices. **Price** sorts by the empty crate's price. Crates share one faction hub, so this tab omits Zone and Proximity.
- Expand a row to see **Costs** and **Rewards** with totals above the individual items. Indented reagents are included in the craft price. Writ rows show estimated profit for the entire delivery using WoW coin icons. A green **+** indicates a gain and a red **−** indicates a loss. The amount in parentheses is profit per reputation point. Mixed deliveries show only the combined profit. When the Auction House is open, the shopping button appears to the left of the amount. **Refresh** rereads Auctionator's stored data anywhere. For newer prices, update Auctionator first. RepFarmer never starts a scan. A **?** means there is no usable estimate.
- At the Auction House, **Shop...** searches Auctionator for the order and missing supplies. Searches are exact except for Green Lens and Orcish War Leggings, so variants such as Green Lens of Healing can match. It skips items already in your bags and vendor purchases. When a learned craft wins, it searches for missing auction materials. A crate search can favor another bundle if you already own some of its contents.
- Select one or more zones, then click **Shop** beside **Tracking** at the Auction House. This searches for all profitable, unfinished writs in the selected zones and their missing supplies, even when collapsed or filtered out. Shared supplies are counted together and items in your bags are allocated only once. Selections reset when you close the window.
- A checked, disabled box means all known profitable writs in that zone are complete. It adds nothing to the search. **Shop** is disabled when there is nothing to buy or the Auction House is unavailable.
- Each zone header shows **Net profit** above **Total cost**, even when collapsed. Both figures include only unfinished profitable writs in that zone. Net profit is the estimated Coin Pouch payout minus the total cost of those writs and their supplies, using Explore prices before subtracting supplies in your bags.
- After **Shop...** or **Shop** finishes, RepFarmer refreshes prices. If a previously profitable writ no longer qualifies, RepFarmer replaces the temporary Auctionator list with just the remaining selections and their supplies. If none remain, the list is cleared. Starting another search or closing the Auction House cancels pending replacements.

Explore compares the cost of starting from scratch. **Costs** includes the order or empty crate price plus the fill. **Fill only** assumes you already have the order when its price is unknown. These partial estimates for unowned crates follow fully priced options. Writ cost per reputation subtracts an estimated Coin Pouch before dividing by base reputation. Sorting by **Value** still compares costs per point. Actual coin varies.

| Writ | Level | Base rep | Maximum pouch | Estimated pouch |
| --- | ---: | ---: | ---: | ---: |
| Journeyman | 10 | 175 | 1g | 80s |
| Expert | 20 | 225 | 2g 50s | 2g |
| Artisan | 35 | 300 | 6g | 4g 80s |

The estimate uses 80% of the maximum. Crates use player-reported Favor amounts of 5, 10, 15 and 20 for gathered goods and twice those amounts for crafted goods from Apprentice through Artisan.

Open your character's profession windows to learn recipe costs. RepFarmer saves the recipes per character and compares whole batches at minimum yield against buying the finished item. It uses the first basic reagent option, pricing each material directly from Auctionator's auction and merchant caches. Missing reagent prices exclude that craft. Check the recipe again if you change professions. Estimates cannot guarantee current stock, quantity pricing or availability.

## Tracking

Expand a supply, crate or turn-in row to see the remaining costs and rewards for its deliveries. Grouped stops combine the rewards of all their orders. Tracking excludes carried goods from the remaining cost, so an estimated gain here does not account for earlier spending.

At the Auction House, **Buy All** on a section heading or grouped turn-in searches Auctionator for only that group's missing items. It combines quantities across the group and disappears when you have all the supplies. You still choose and confirm purchases in Auctionator.

Carry a writ or accept its quest. Bag and quest updates refresh the plan automatically. Sealed writs must be opened to reveal their orders. Right-click each writ marked **(accept)** before delivery. Keep the writ itself for turn-in.

1. **Get missing items** combines quantities after subtracting carried supplies. Bank and mail contents do not count. **Buy...** searches for the missing finished item, even if making it is cheaper. **Shop missing** searches for all shortages together. Review live listings and confirm purchases in Auctionator. Collect purchases from the mailbox.
2. **Fill your Waylaid Crates** lists the selected bundles and the quantity per crate. Writs have first claim on supplies. Each crate then gets the cheapest known remaining fill, preferring complete bundles on hand. Hover a crate shortage for alternatives.
3. **Travel** groups deliveries by zone and customer. Zones are ordered by the nearest turn-in, and stops within each zone are nearest first. Distances update as you move. Unmeasurable zones come last, with fully supplied zones first and names breaking ties. Hover a stop for the full list. Supplied counts refer to carried items. Sealed crates go to Marcy Baker in Redridge Mountains or Dokimi in The Barrens.

For example, carrying the Elixir of Lesser Agility, Heavy Quiver and Red Woolen Boots writs with only the elixir and quiver produces one shopping step for the boots and one trip to Ziz Fizziks in Stonetalon Mountains.

## Data and development

The catalog contains English game data for Forever. Writ, quest, objective and destination IDs and coordinates were cross-checked using QuestieDB's Forever data. Crate contents and sealed item IDs come from Forever item data in KeepOrToss. Neither addon is required. Shopping uses localized item names from the client where available. The interface and catalog filter are in English.

See [Blizzard's Forever hotfixes](https://worldofwarcraft.blizzard.com/en-us/news/24315281/wow-forever-hotfixes-december-15-2026) for one-time completions and rewards, [Method's crate guide](https://www.method.gg/wow-forever/how-to-get-waylaid-crates-and-merchants-favor-in-wow-forever) for the faction hubs, and [Auctionator Profiteer](https://www.curseforge.com/wow/addons/auctionator-vendor-sniper-crafting) for the comparison features and reward estimates that inspired this project.

Run from the repository root with Lua 5.1 or enter the development shell with `nix develop`.

```sh
luac -p RepFarmer/*.lua tests/*.lua
lua tests/run.lua
```

The tests load the TOC in a mock client. In game, verify the window with and without the Auction House, compare a known recipe after opening a profession, and check that collecting mail and turning in a quest update the route.

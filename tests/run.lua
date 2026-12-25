local c = dofile("tests/client.lua")
local R = c.R
local passed = 0
local function test(name, run)
    c.reset()
    run()
    passed = passed + 1
    print("ok " .. passed .. " - " .. name)
end

local function plan() return R.Plan(R.State()) end
local function explore(favor, filter, sort, done)
    return R.Explore(R.State(), favor, sort or "Value", filter or "", not done)
end

test("catalog integrity, rewards and unique quest starters", function()
    local ids, quests, levels = {}, {}, { [10] = 0, [20] = 0, [35] = 0 }
    assert(#R.writs == 150 and #R.crates == 30)
    for _, w in ipairs(R.writs) do
        assert(not ids[w.id] and not quests[w.quest])
        ids[w.id], quests[w.quest] = true, true
        levels[w.level] = levels[w.level] + 1
        assert(R.names[w.item] == w.name and w.zone and w.customer and type(w.mapID) == 'number')
        assert(w.x > 0 and w.x < 100 and w.y > 0 and w.y < 100)
        assert(w.count == (w.item == 8069 and 200 or 1))
    end
    assert(levels[10] == 45 and levels[20] == 60 and levels[35] == 45)
    for _, crate in ipairs(R.crates) do
        assert(not ids[crate.id] and #crate.bundles > 1 and crate.favor > 0)
        ids[crate.id] = true
        for _, b in ipairs(crate.bundles) do assert(b[2] > 0 and b[3] == R.names[b[1]]) end
    end
end)

local function three()
    c.bags = { [264016] = 1, [264043] = 1, [264052] = 1, [3390] = 1, [7371] = 1 }
end

test("three writs, one shortage and one trip to Ziz Fizziks", function()
    three()
    local p = plan()
    assert(p.writs == 3 and #p.missing == 1 and p.missing[1].id == 4313)
    assert(#p.zones == 1 and p.zones[1].name == "Stonetalon Mountains")
    local stops = p.zones[1].stops
    assert(#stops == 1 and #stops[1].items == 3 and stops[1].entry.customer == "Ziz Fizziks")
    assert(p.zones[1].ready == 2 and not stops[1].ready)
    c.bags[4313] = 1
    assert(#plan().missing == 0 and plan().zones[1].ready == 3)
end)

test("partial stack, quest and bag deduplication, one-time completion", function()
    c.bags = { [264037] = 2, [8069] = 123 }
    c.quests[94237] = true
    local p = plan()
    assert(p.writs == 1 and p.accept == 0 and p.missing[1].count == 77)
    c.bags[264037] = nil
    assert(#plan().missing == 2 and plan().missing[1].id == 264037)
    c.done[94237] = true
    assert(plan().writs == 0 and #explore(false) == 149)
    assert(explore(false, "", "Name", true)[150].done)
end)

test("different customers in one zone, object delivery, level and sealed reminders", function()
    c.bags = { [264014] = 1, [264023] = 1, [262888] = 1, [264140] = 1 }
    c.level = 20
    local p = plan()
    assert(#p.prepare == 2 and #p.zones == 2)
    assert(p.zones[1].name == "Duskwood" and #p.zones[1].stops == 2)
    assert(p.zones[1].stops[1].entry.customer == "Battered Trunk")
end)

test("estimated net cost, unknown prices, filters and sorting", function()
    c.prices = { [264016] = 3000, [3390] = 1000, [264037] = 2000, [8069] = 55 }
    local rows = explore(false)
    assert(rows[1].rate == -4000 / 175 and rows[2].total == 13000)
    assert(rows[3].rate == nil and explore(false, "", "Price")[1].entry.id == 264037)
    assert(#explore(false, "zIZ fizziks") == 5 and #explore(false, "artisan") == 45)
    assert(#explore(false, "%[") == 0)
    assert(explore(false, "", "Zone")[1].entry.zone == "Alterac Mountains")
end)

test("crate alternatives, vendor price and fill-only cost", function()
    c.prices = { [2770] = 200, [2771] = 100 }
    c.vendor[2770] = 80
    local row = explore(true, "Copper Ore")[1]
    assert(row.fill.source == "Vendor" and row.rate == 1600 / 5 and #row.options == 2)
    c.prices[248683] = 400
    assert(explore(true, "Apprentice Ore")[1].rate == 400)
    assert(#R.ShoppingList(row, R.State()) == 1)
end)

test("allocate existing goods once, aggregate stacks and route by faction", function()
    c.bags = { [264085] = 1, [10560] = 13, [248710] = 3, [248765] = 2 }
    c.prices[10560] = 10
    local p = plan()
    assert(#p.missing == 1 and p.missing[1].count == 24)
    assert(#p.pack == 1 and p.pack[1].copies == 3)
    assert(p.zones[2].stops[1].entry.customer == "Dokimi" and p.zones[2].count == 5)
    c.faction = "Alliance"
    c.bags = { [248683] = 2, [2770] = 20, [2771] = 20 }
    p = plan()
    assert(#p.pack == 2 and #p.missing == 0 and p.zones[1].stops[1].entry.customer == "Marcy Baker")
end)

test("known crafts use whole batches, complete reagent prices and exact shopping quantities", function()
    c.prices = { [8069] = 100, [123] = 500 }
    c.vendor[124] = 10
    local recipes = { [8069] = { yield = 100, parts = { { id = 123, count = 2 }, { id = 124, count = 1 } } } }
    local offer = R.Market(recipes).quote(8069, 101)
    assert(offer.cost == 2020 and offer.source == "Craft")
    c.bags = { [264037] = 1, [8069] = 99, [123] = 1 }
    local state = R.State()
    state.market = R.Market(recipes)
    local list = R.ShoppingList(R.Explore(state, false, "Name", "Solid Shot", true)[1], state)
    assert(#list == 1 and list[1].count == 3)
    c.vendor = {}
    assert(R.Market(recipes).quote(8069, 101).cost == 10100)
end)

test("tracking works without Auctionator and never searches while closed", function()
    local saved = Auctionator
    Auctionator = nil
    three()
    assert(#plan().missing == 1 and #explore(true) == 30 and #explore(false) == 150)
    assert(not R.Shop({ { id = 4313, count = 1 } }))
    Auctionator = saved
    assert(not R.Shop({ { id = 4313, count = 1 } }))
    assert(not c.search)
end)

test("window actions, live bag updates and AH handoff", function()
    three()
    SlashCmdList.REPFARMER("track")
    assert(c.find("Get 1 x Red Woolen Boots") and c.find("Travel to Stonetalon Mountains"))
    assert(not c.find("Buy..."))
    c.open = true
    c.fire("AUCTION_HOUSE_SHOW")
    c.flush()
    assert(not c.search)
    c.find("Buy..."):Click()
    assert(#c.search == 1 and c.search[1].searchString == "Red Woolen Boots")
    assert(c.search[1].quantity == 1 and c.search[1].isExact)
    c.bags[4313] = 1
    c.fire("BAG_UPDATE_DELAYED")
    c.fire("QUEST_LOG_UPDATE")
    assert(#c.timers == 1)
    c.flush()
    assert(not c.find("Buy...") and c.find("3 / 3 supplied"))
    c.open = false
    c.fire("AUCTION_HOUSE_CLOSED")
    c.flush()
    c.find("Explore"):Click()
    c.find("Next"):Click()
    assert(c.find("10 - 18 / 150"))
    c.find("Merchant's Favor"):Click()
    assert(c.find("1 - 9 / 30"))
    SlashCmdList.REPFARMER("")
    assert(not RepFarmerFrame:IsShown())
end)

test("partial estimates do not undercut known crate prices", function()
    c.prices = { [2770] = 1, [248684] = 5000, [2589] = 10 }
    local rows = explore(true)
    assert(rows[1].entry.id == 248684 and rows[2].entry.id == 248683)
    c.bags[248683] = 1
    assert(explore(true)[1].entry.id == 248683)
end)

test("profession events only import usable learned recipes for this character", function()
    local function no() return false end
    Enum = { CraftingReagentType = { Basic = 1 } }
    C_TradeSkillUI = {
        IsTradeSkillReady = function() return true end,
        IsDataSourceChanging = no, IsTradeSkillLinked = function() return true end,
        IsTradeSkillGuild = no, IsTradeSkillGuildMember = no, IsNPCCrafting = no,
        GetAllRecipeIDs = function() return { 1, 2, 3 } end,
        GetRecipeInfo = function(id) return { learned = id ~= 2 } end,
        GetRecipeSchematic = function(id)
            return { outputItemID = ({ 4313, 7371, 3390 })[id], quantityMin = 1,
                reagentSlotSchematics = {
                    { reagentType = 1, quantityRequired = 2, reagents = { { itemID = 2997 } } },
                    { reagentType = 2, required = id == 3 },
                } }
        end,
    }
    c.fire("TRADE_SKILL_SHOW")
    c.flush()
    assert(not next(RepFarmerDB.recipes))
    C_TradeSkillUI.IsTradeSkillLinked = no
    c.fire("TRADE_SKILL_LIST_UPDATE")
    c.flush()
    c.fire("TRADE_SKILL_CLOSE")
    c.flush()
    assert(RepFarmerDB.recipes[4313] and not RepFarmerDB.recipes[7371] and not RepFarmerDB.recipes[3390])
    c.prices = { [2997] = 25, [4313] = 1000 }
    assert(explore(false, "Red Woolen Boots")[1].fill.cost == 50)
end)

test("mixed shopping list uses remaining quantities and localized names", function()
    c.bags = { [264037] = 1, [8069] = 123, [264016] = 1 }
    c.localized = { [8069] = "Gefertigtes robustes Geschoss" }
    c.open = true
    SlashCmdList.REPFARMER("track")
    c.find("Shop missing"):Click()
    assert(#c.search == 2 and c.search[1].quantity == 1 and c.search[2].quantity == 77)
    assert(c.search[2].searchString == c.localized[8069])
    c.localized = nil
    c.open = false
    c.fire("AUCTION_HOUSE_CLOSED")
    c.flush()
    assert(not c.find("Shop missing") and not c.find("Buy..."))
    c.done[94216], c.done[94237] = true, true
    c.fire("QUEST_TURNED_IN")
    c.flush()
    assert(c.find("No outstanding deliveries"))
    SlashCmdList.REPFARMER("")
end)

test("entire catalog can be tracked together without losing a destination", function()
    for _, w in ipairs(R.writs) do c.bags[w.id], c.bags[w.item] = 1, w.count end
    for _, crate in ipairs(R.crates) do c.bags[crate.id] = 1 end
    local p = plan()
    assert(p.writs == 150 and p.crates == 30 and #p.zones == 31 and #p.pack == 30)
    local seen, count = {}, 0
    for _, zone in ipairs(p.zones) do
        assert(not seen[zone.name])
        seen[zone.name] = true
        count = count + zone.count
    end
    assert(count == 180)
    for _, need in ipairs(p.missing) do
        c.bags[need.id] = (c.bags[need.id] or 0) + need.count
    end
    assert(#plan().missing == 0)
end)

local function visibleRow(key)
    for _, widget in ipairs(c.frames) do
        local line = widget.line
        if widget:IsVisible() and line and not line.part and line.key == key then
            return widget
        end
    end
end

-- Keep monetary expectations legible while checking the exact WoW textures.
local function icons(text)
    local names = { g = "Gold", s = "Silver", c = "Copper" }
    return (text:gsub("(%d)([gsc])", function(digit, unit)
        return digit .. "|TInterface\\MoneyFrame\\UI-" .. names[unit] .. "Icon:12:12:1:0|t"
    end))
end

local function checkAmount(key, value)
    local row = assert(visibleRow(key))
    local amount = row.amount:GetText():gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    assert(amount == icons(value), amount .. " expected " .. value)
    assert(not row.note:GetText():find("Total") and not row.note:GetText():find("AH"))
end

local function checkDetail(label, value)
    value = icons(value)
    for _, widget in ipairs(c.frames) do
        local line = widget.line
        if widget:IsVisible() and line and line.part then
            for _, pair in ipairs({ line.top, line.bottom }) do
                if pair[1] and pair[1]:find(label, 1, true) then
                    assert((pair[2] or ""):find(value, 1, true), label .. " got " .. tostring(pair[2]))
                    return
                end
            end
        end
    end
    error("missing expanded detail " .. label)
end

test("click reveals writ costs, pouch, reputation, profit and shopping remains independent", function()
    c.prices = { [264016] = 3000, [3390] = 1000, [264037] = 2000, [8069] = 55 }
    c.open = true
    SlashCmdList.REPFARMER("explore")
    if c.find("Writs").enabled then c.find("Writs"):Click() end
    visibleRow(264016):Click()
    assert(not c.search)
    checkDetail("Craftsman's Writ: Elixir of Lesser Agility", "30s")
    checkDetail("1x Elixir of Lesser Agility", "10s")
    checkDetail("Costs", "40s")
    checkDetail("Durotar Supply and Logistics", "175 rep")
    checkDetail("1x Coin Pouch", "80s")
    checkDetail("Rewards", "80s · 175 rep")
    checkAmount(264016, "+40s (+23c / rep)")
    visibleRow(264016).buy:Click()
    assert(#c.search == 2 and c.find("Costs"))
    visibleRow(264037):Click()
    assert(not c.find("1x Elixir of Lesser Agility"))
    checkDetail("200x Crafted Solid Shot", "1g 10s")
    checkAmount(264037, "-50s (-29c / rep)")
    visibleRow(264037):Click()
    assert(not c.find("1x Coin Pouch") and c.find("1 - 9 / 150"))
end)

test("expanded recipe follows its order across refresh and repricing", function()
    c.prices = { [264052] = 200, [4313] = 1000, [2997] = 25 }
    c.faction = "Alliance"
    R.Refresh(true)
    visibleRow(264052):Click()
    checkDetail("1x Red Woolen Boots", "50c")
    checkDetail("2x Bolt of Woolen Cloth", "50c")
    checkDetail("Azeroth Commerce Authority", "175 rep")
    for i = 1, 15 do
        local w = R.writs[i]
        c.prices[w.id], c.prices[w.item] = 1, 1
    end
    c.prices[2997] = 60
    c.fire("BAG_UPDATE_DELAYED")
    c.flush()
    assert(visibleRow(264052))
    checkDetail("2x Bolt of Woolen Cloth", "1s 20c")
    checkDetail("Costs", "3s 20c")
    visibleRow(264052):Click()
end)

test("bottom row reveals unknowns, pagination and tab changes clear unrelated details", function()
    R.Refresh(true)
    local ninth = explore(false)[9].entry.id
    visibleRow(ninth):Click()
    checkDetail("Costs", "?")
    checkAmount(ninth, "? (? / rep)")
    assert(visibleRow(ninth))
    c.find("Next"):Click()
    assert(not c.find("1x Coin Pouch"))
    c.find("Prev"):Click()
    assert(c.find("1x Coin Pouch"))
    c.find("Merchant's Favor"):Click()
    assert(not c.find("1x Coin Pouch"))
end)

test("crate breakdown separates the chosen bundle from alternatives and fill-only estimates", function()
    c.prices = { [2770] = 200, [2771] = 100 }
    c.vendor[2770] = 80
    R.Refresh(true)
    visibleRow(248683):Click()
    checkDetail("1x Waylaid Crate: Apprentice Ore", "Assumed owned")
    checkDetail("20x Copper Ore", "16s")
    checkDetail("Costs", "16s")
    checkDetail("Rewards", "5 Favor")
    checkAmount(248683, "16s (3s 20c / Favor)")
    checkDetail("or 20x Tin Ore", "AH  20s")
    local alternative = c.find("or 20x Tin Ore")
    assert(alternative.text:find("|cff939b9f", 1, true))
    assert(alternative.parent.note.text == "|cffcb8585AH  " .. icons("20s"))
    c.prices[248683] = 400
    R.Refresh()
    checkDetail("Costs", "20s")
    checkAmount(248683, "20s (4s / Favor)")
    c.find("Rewards").parent:Click()
    assert(not c.find("Rewards"))
end)

test("tracking shows remaining costs and grouped rewards, then drops fulfilled shopping rows", function()
    three()
    c.prices[4313] = 1250
    SlashCmdList.REPFARMER("track")
    visibleRow("need4313"):Click()
    checkDetail("Costs", "12s 50c")
    checkAmount("need4313", "+67s 50c (+39c / rep)")
    local key = "Stonetalon Mountains/Ziz Fizziks"
    visibleRow(key):Click()
    checkDetail("Rewards", "2g 40s · 525 rep")
    checkDetail("Heavy Quiver", "80s · 175 rep")
    checkDetail("Costs", "12s 50c")
    c.bags[4313] = 1
    c.fire("BAG_UPDATE_DELAYED")
    c.flush()
    assert(not visibleRow("need4313"))
    checkDetail("Costs", "0c")
    checkAmount(key, "+2g 40s (+46c / rep)")
end)

test("tracked crate quantities and mixed missing items count each reward once", function()
    c.bags = { [264085] = 1, [248710] = 2, [248765] = 1 }
    c.prices[10560] = 50
    R.Refresh(true)
    visibleRow("need10560"):Click()
    checkDetail("Costs", "12s 50c")
    checkDetail("Rewards", "2g · 225 rep · 60 Favor")
    checkDetail("2x Expert Parts", "60 Favor")
    visibleRow("need10560"):Click()
    visibleRow("pack248710/10560"):Click()
    checkDetail("Costs", "12s")
    checkAmount("pack248710/10560", "12s (20c / Favor)")
    visibleRow("pack248710/10560"):Click()
    visibleRow("The Barrens/Dokimi"):Click()
    checkDetail("1x Sealed Crate", "? Favor")
    checkDetail("2x Expert Parts", "60 Favor")
    SlashCmdList.REPFARMER("")
end)

test("long breakdown scrolls through all costs and collapses from the last detail", function()
    for _, crate in ipairs(R.crates) do c.bags[crate.id] = 1 end
    SlashCmdList.REPFARMER("track")
    local key = "The Barrens/Dokimi"
    local function advance()
        local nextButton = c.find("Next")
        assert(nextButton.enabled)
        nextButton:Click()
    end
    for _ = 1, 12 do
        if visibleRow(key) then break end
        advance()
    end
    visibleRow(key):Click()
    assert(visibleRow(key))
    for _ = 1, 12 do
        if not c.find("Next").enabled then break end
        advance()
    end
    checkDetail("1x Artisan Parts", "40 Favor")
    c.find("1x Artisan Parts").parent:Click()
    assert(visibleRow(key) and not c.find("Rewards"))
end)

test("sealed writ and completed order cannot promise a repeat reward", function()
    c.bags[262888] = 1
    R.Refresh(true)
    visibleRow("prepare262888"):Click()
    checkDetail("Open to identify", "?")
    c.done[94216] = true
    c.prices = { [264016] = 3000, [3390] = 1000 }
    c.find("Explore"):Click()
    c.find("Writs"):Click()
    c.find("Show done"):Click()
    RepFarmerFrame.scripts.OnMouseWheel(RepFarmerFrame, -200)
    visibleRow(264016):Click()
    checkDetail("Already completed", "No repeat reward")
    SlashCmdList.REPFARMER("")
end)

test("two continuous sections with signed profit on the parent", function()
    c.prices = { [264119] = 10000, [9233] = 525 }
    local row = explore(false, "Draught of Detect Demon")[1]
    local lines = R.ExploreBreakdown(row, "Alliance")
    assert(#lines == 6)
    local expected = {
        { "Costs", "1g 5s 25c", true },
        { "1x |cffa335eeCraftsman's Writ: Draught of Detect Demon|r", "1g" },
        { "1x Draught of Detect Demon", "5s 25c" },
        { "Rewards", "4g 80s · 300 rep", true },
        { "1x Coin Pouch", "4g 80s" },
        { "Azeroth Commerce Authority", "300 rep" },
    }
    for i, line in ipairs(lines) do
        assert(line[1] == expected[i][1] and line[2] == icons(expected[i][2]) and line.heading == expected[i][3])
    end
    SlashCmdList.REPFARMER("explore")
    visibleRow(264119):Click()
    assert(c.find(icons("4g 80s · 300 rep")).font == "GameFontHighlight")
    assert(c.find("1x Draught of Detect Demon").font == "GameFontHighlightSmall")
    checkAmount(264119, "+3g 74s 75c (+1s 25c / rep)")
    assert(not c.find("Profit"))
    local costs = c.find("Costs").parent
    local middle = c.find("1x Draught of Detect Demon").parent
    local last = c.find("1x Coin Pouch").parent
    assert(costs.y - costs.height == middle.y and middle.y - middle.height == last.y)
    assert(last.height == 44)
    local parent = visibleRow(264119)
    assert(parent.amount.x + parent.amount.width == parent.width - 10)
    visibleRow(264119):Click()
    assert(not c.find(icons("4g 80s · 300 rep")))
end)

test("writ titles use distinct tier colors, with tier names kept only for filtering", function()
    local colors = {}
    for level, tier in pairs(R.tiers) do
        local w = explore(false, tier.name)[1].entry
        assert(w.level == level and not colors[tier.color])
        colors[tier.color] = true
        c.prices = { [w.id] = 100, [w.item] = 100 }
        R.Refresh(true)
        local row = visibleRow(w.id)
        assert(row.title:GetText():find(tier.color .. w.name, 1, true))
        assert(not table.concat(row.line.tip):find(tier.name, 1, true))
        row:Click()
        for _, widget in ipairs(c.frames) do
            if widget:IsVisible() and widget.text then assert(not widget.text:find(tier.name, 1, true)) end
        end
        row:Click()
    end
    SlashCmdList.REPFARMER("")
end)

test("native currency icons handle zero, mixed amounts and unknown prices", function()
    assert(R.Money(0) == icons("0c"))
    assert(R.Money(10005) == icons("1g 5c"))
    assert(R.Money(50123456) == icons("5012g 34s 56c"))
    assert(R.DeliveryAmount(12345, 12345) == icons("0c"))
    assert(R.DeliveryAmount(nil, 12345) == "?")
    assert(R.DeliveryAmount(525, 48000) == "|cff77e3ad" .. icons("+4g 74s 75c") .. "|r")
    assert(R.DeliveryAmount(10001, 10000) == "|cffff9285" .. icons("-1c") .. "|r")
end)

test("price sort and tracked shortages keep purchase prices off the parent", function()
    c.prices = { [264119] = 2500, [9233] = 525 }
    SlashCmdList.REPFARMER("explore")
    c.find("Value"):Choose("Price")
    checkAmount(264119, "+4g 49s 75c (+1s 50c / rep)")
    assert(visibleRow(264119).note:GetText() == "")
    c.bags[264119] = 1
    c.find("Tracking"):Click()
    checkAmount("need9233", "+4g 74s 75c (+1s 58c / rep)")
    assert(visibleRow("need9233").note:GetText() == "")
    SlashCmdList.REPFARMER("")
end)

test("shopping sits between the title and right-aligned profit without moving it", function()
    c.prices = { [264119] = 2500, [9233] = 525 }
    SlashCmdList.REPFARMER("explore")
    local row = visibleRow(264119)
    local function rightEdge()
        return row.amount.x + row.amount.width
    end
    local edge = rightEdge()
    assert(not row.buy:IsShown() and edge == row.width - 10)
    local original = row.amount:GetText()
    for _, open in ipairs({true, false}) do
        c.open = open
        c.fire(open and "AUCTION_HOUSE_SHOW" or "AUCTION_HOUSE_CLOSED")
        c.flush()
        assert(row.buy:IsShown() == open)
        assert(rightEdge() == edge and row.amount:GetText() == original)
        if open then
            assert(row.title.x + row.title.width < row.buy.x)
            assert(row.buy.x + row.buy.width < row.amount.x)
        end
    end
    SlashCmdList.REPFARMER("")
end)

test("per-point rates use unrounded amounts and skip mixed rewards", function()
    assert(R.DeliveryAmount(200, 200, 175, 0) == icons("0c (0c / rep)"))
    assert(R.DeliveryAmount(450, 500, 175, 0):find(icons("+<1c"), 1, true))
    assert(R.DeliveryAmount(1000, 20000, 225, 60) == R.DeliveryAmount(1000, 20000))
end)

test("native category tabs, dropdown options and clean expandable writ titles", function()
    c.prices = { [264119] = 2500, [9233] = 525 }
    SlashCmdList.REPFARMER("explore")
    local writ, crate = c.find("Writs"), c.find("Merchant's Favor")
    assert(writ.selected and not crate.selected)
    assert(writ.template == "PanelTopTabButtonTemplate" and crate.template == writ.template)
    local dropdown = c.find("Price")
    assert(dropdown.kind == "DropdownButton")
    for _, name in ipairs({ "Value", "Price", "Name", "Zone", "Proximity" }) do
        assert(dropdown.options[name])
    end
    local row = visibleRow(264119)
    assert(not row.title.text:find("[+]", 1, true) and not row.title.text:find("rep", 1, true))
    row:Click()
    assert(not row.title.text:find("[-]", 1, true))
    checkDetail("Rewards", "4g 80s · 300 rep")
    checkAmount(264119, "+4g 49s 75c (+1s 50c / rep)")
    crate:Click()
    assert(crate.selected and not writ.selected and dropdown.text == "Value")
    assert(not dropdown.options.Zone and not dropdown.options.Proximity)
    dropdown:Choose("Name")
    writ:Click()
    assert(writ.selected and dropdown.options.Proximity)
end)

test("proximity compares world yards across zones, ignores other maps and updates on movement", function()
    local north, west, instance = 1000, 2000, 0
    local lookups = 0
    UnitPosition = function(unit)
        assert(unit == "player")
        return north, west, 0, instance
    end
    CreateVector2D = function(x, y) return { x = x, y = y } end
    C_Map = { GetWorldPosFromMapPos = function(map, point)
        assert(map and point.x > 0 and point.x < 1 and point.y > 0 and point.y < 1)
        lookups = lookups + 1
        local function coords(a, b) return { GetXY = function() return a, b end } end
        if map == 1431 then
            if point.x < 0.3 then return 0, coords(1003, 2004) end
            return 0, coords(1100, 2020)
        elseif map == 1430 and point.y > 0.75 then
            return 0, coords(1000, 2010)
        elseif map == 1442 then
            return 1, coords(1000, 2000)
        end
    end }
    local function sorted()
        local state = R.State()
        state.position = R.PlayerPosition()
        return R.Explore(state, false, "Proximity", "", false)
    end
    local list = sorted()
    assert(list[1].entry.id == 264023 and list[1].distance == 5)
    assert(list[2].distance == 10)
    local previous, seen = 0, false
    for _, row in ipairs(list) do
        assert((row.distance or math.huge) >= previous)
        previous = row.distance or math.huge
        if row.entry.id == 264016 then
            assert(not row.distance and row.distanceNote == "Other continent")
            seen = true
        end
    end
    assert(seen)
    local dropdown = c.find("Value")
    dropdown:Choose("Proximity")
    assert(visibleRow(264023).note.text:find("5 yd"))
    local before = lookups
    RepFarmerFrame.scripts.OnUpdate(RepFarmerFrame, 1)
    assert(lookups == before)
    north, west = 1100, 2020
    RepFarmerFrame.scripts.OnUpdate(RepFarmerFrame, 1)
    assert(visibleRow(264014).note.text:find("0 yd"))
    instance, north, west = 1, 1000, 2000
    RepFarmerFrame.scripts.OnUpdate(RepFarmerFrame, 1)
    assert(visibleRow(264016).note.text:find("0 yd"))
    IsInInstance = function() return true end
    assert(not R.PlayerPosition())
    IsInInstance = nil
    issecretvalue = function(value) return value == north end
    assert(not R.PlayerPosition())
    issecretvalue = nil
    north, west = nil, nil
    RepFarmerFrame.scripts.OnUpdate(RepFarmerFrame, 1)
    assert(c.find("Distance unavailable"))
    local fallback = sorted()
    assert(fallback[1].entry == explore(false)[1].entry)
    dropdown:Choose("Value")
    UnitPosition, CreateVector2D, C_Map = nil, nil, nil
    SlashCmdList.REPFARMER("")
end)

test("clicking a zone filters exactly, independently of expansion, shopping and search", function()
    c.prices = { [264119] = 2500, [9233] = 525 }
    c.open = true
    SlashCmdList.REPFARMER("explore")
    local row = visibleRow(264119)
    assert(row.zone:IsVisible() and row.zone.label.text:find("Deadwind Pass"))
    assert(row.zone.x + row.zone.width == row.detail.x)
    row.zone:Click()
    assert(c.find("1 - 5 / 5") and not c.find("Costs") and not c.search)
    assert(visibleRow(264128) and visibleRow(264137))
    for _, widget in ipairs(c.frames) do
        if widget.line and widget:IsVisible() then assert(widget.line.zone == "Deadwind Pass") end
    end
    visibleRow(264119):Click()
    assert(c.find("Costs") and not c.find("Costs").parent.zone:IsShown())
    visibleRow(264119).buy:Click()
    assert(c.search and c.find("Deadwind Pass   ×"))
    local input
    for _, widget in ipairs(c.frames) do if widget.kind == "EditBox" then input = widget end end
    local function search(text)
        input:SetText(text)
        input.scripts.OnTextChanged(input)
    end
    search("Hastings")
    assert(c.find("1 - 4 / 4") and not visibleRow(264128))
    search("Ziz Fizziks")
    assert(c.find("No matches"))
    c.find("Deadwind Pass   ×"):Click()
    assert(input:GetText() == "Ziz Fizziks" and c.find("1 - 5 / 5"))
    visibleRow(264016).zone:Click()
    search("")
    assert(c.find("1 - 5 / 5"))
    visibleRow(264016).zone:Click()
    assert(c.find("1 - 9 / 150"))
    SlashCmdList.REPFARMER("")
end)

test("reused rows filter their current zone and crate rows never keep a zone link", function()
    SlashCmdList.REPFARMER("explore")
    c.find("Next"):Click()
    local expected = explore(false)[10].entry
    visibleRow(expected.id).zone:Click()
    assert(c.find(expected.zone .. "   ×"))
    c.find("Merchant's Favor"):Click()
    assert(not c.find(expected.zone .. "   ×"))
    for _, widget in ipairs(c.frames) do
        if widget.line and widget:IsVisible() then assert(not widget.zone:IsShown()) end
    end
    c.find("Writs"):Click()
    assert(c.find("1 - 9 / 150"))
    SlashCmdList.REPFARMER("")
end)

test("Merchant's Favor shows unsigned costs in the list and tooltip and keeps rewards in details", function()
    c.prices = { [248683] = 400, [2770] = 80 }
    SlashCmdList.REPFARMER("explore")
    c.find("Merchant's Favor"):Click()
    local row = visibleRow(248683)
    assert(row.line.title == "Apprentice Ore")
    assert(c.find("Estimated cost per crate") and not c.find("profit"))
    assert(row.line.amount == icons("20s (4s / Favor)"))
    local tip = row.line.tip
    assert(tip[#tip] == icons("Total 20s   •   4s / Favor"))
    row:Click()
    checkDetail("Rewards", "5 Favor")
    c.prices = {}
    R.Refresh()
    assert(visibleRow(248683).line.amount == "? (? / Favor)")
    assert(R.DeliveryAmount(0, 0, 0, 5) == icons("0c (0c / Favor)"))
    assert(R.DeliveryAmount(1, 0, 0, 5) == icons("1c (<1c / Favor)"))
    SlashCmdList.REPFARMER("")
end)

test("alternative bundles use full AH costs in ascending order and never enter the total", function()
    c.prices = { [248682] = 500, [2447] = 15, [765] = 90, [2449] = 70, [785] = 50 }
    c.vendor[765] = 20
    local row = explore(true, "Apprentice Herbs")[1]
    assert(row.fill.id == 2447 and row.total == 800 and row.rate == 160)
    local lines = R.ExploreBreakdown(row, "Horde")
    assert(#lines == 9 and lines[1][2] == icons("8s"))
    assert(lines[3][1] == "20x Peacebloom" and not lines[3].alternative)
    assert(lines[4][1] == "or 10x Mageroyal" and lines[4][2] == icons("AH  5s"))
    assert(lines[5][1] == "or 10x Earthroot" and lines[5][2] == icons("AH  7s"))
    assert(lines[6][1] == "or 20x Silverleaf" and lines[6][2] == icons("AH  18s"))
    assert(lines[7][1] == "or 10x Briarthorn" and lines[7][2] == "AH  ?" and not lines[7].priced)
    assert(lines[8][1] == "Rewards" and lines[8][2] == "5 Favor")
    local list = R.ShoppingList(row, R.State())
    assert(#list == 2 and list[2].id == 2447 and list[2].count == 20)
end)

test("repricing swaps the selected fill and the muted alternative in an expanded row", function()
    c.prices = { [248683] = 400, [2770] = 80, [2771] = 100 }
    SlashCmdList.REPFARMER("explore")
    visibleRow(248683):Click()
    checkDetail("Costs", "20s")
    checkDetail("or 20x Tin Ore", "AH  20s")
    c.prices[2771] = 55
    R.Refresh()
    checkDetail("Costs", "15s")
    checkDetail("20x Tin Ore", "11s")
    checkDetail("or 20x Copper Ore", "AH  16s")
    checkAmount(248683, "15s (3s / Favor)")
    assert(not c.find("or 20x Tin Ore"))
    SlashCmdList.REPFARMER("")
end)

print(passed .. " tests passed")

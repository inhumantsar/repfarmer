local addon, R = ...

local function api()
    return Auctionator and Auctionator.API and Auctionator.API.v1
end

function R.HasPrices()
    return api() and api().GetAuctionPriceByItemID ~= nil
end

function R.CanShop()
    return AuctionHouseFrame and AuctionHouseFrame:IsShown()
        and api() and api().MultiSearchAdvanced ~= nil
end

function R.PriceAge(id)
    local age = api() and api().GetAuctionAgeByItemID
    if age then return age(addon, id) end
end

function R.Name(id)
    return C_Item.GetItemInfo(id) or R.names[id] or ("Item #" .. id)
end

-- Auction listings for these items include random suffixes.
local variantItems = {
    [7929] = true,  -- Orcish War Leggings
    [10504] = true, -- Green Lens
}

-- Auctionator fires SearchStart inside MultiSearchAdvanced, then SearchEnd
-- asynchronously. A different search supersedes us, even before the next frame.
local searches = {}

function R.CancelShopping()
    searches.active = nil
end

function searches:ReceiveEvent(event)
    if event == self.events.SearchStart then
        self.active = self.launching
        return
    end
    local request = self.active
    if not request then return end
    -- Let all price listeners finish before reading a new snapshot or replacing the list.
    C_Timer.After(0, function()
        if self.active ~= request or not R.CanShop() then return end
        self.active = nil
        local state = R.State()
        R.Refresh(false, state)
        if not request.writs then return end
        local items, survivors = R.RepriceShopping(request.writs, state)
        -- Each retry strictly shrinks the original selection, so prices cannot cause a loop.
        if #survivors < #request.writs then R.Shop(items, survivors) end
    end)
end

local function watchShopping()
    if searches.events then return end
    local tab = Auctionator.Shopping and Auctionator.Shopping.Tab
    local events = tab and tab.Events
    if Auctionator.EventBus and events and events.SearchStart and events.SearchEnd then
        searches.events = events
        Auctionator.EventBus:Register(searches, { events.SearchStart, events.SearchEnd })
    end
end

function R.Shop(items, writs)
    if not R.CanShop() then return false end
    local terms = {}
    for _, item in ipairs(items) do
        local name = C_Item.GetItemInfo(item.id)
        if not name and GetLocale():sub(1, 2) == "en" then name = R.names[item.id] end
        if not name then
            print("RepFarmer: Waiting for item #" .. item.id .. " to load. Try again.")
            return false
        end
        terms[#terms + 1] = { searchString = name, isExact = not variantItems[item.id], quantity = item.count }
    end
    -- An empty replacement clears Auctionator's temporary list without starting a scan.
    if #terms == 0 and not writs then return false end
    watchShopping()
    searches.active = nil
    searches.launching = { writs = writs }
    local ok, err = pcall(api().MultiSearchAdvanced, addon, terms)
    searches.launching = nil
    if not ok then
        R.CancelShopping()
        print("RepFarmer: " .. tostring(err))
    end
    return ok
end

-- Snapshot prices for one render. An unknown cost must never beat a real price.
function R.Market(recipes)
    local cache = {}
    local auctionator = api() or {}
    local function prices(id)
        if not cache[id] then
            local ah = auctionator.GetAuctionPriceByItemID and auctionator.GetAuctionPriceByItemID(addon, id)
            local vendor = auctionator.GetVendorPriceByItemID and auctionator.GetVendorPriceByItemID(addon, id)
            cache[id] = {
                ah = ah and ah > 0 and ah or nil,
                vendor = vendor and vendor > 0 and vendor or nil,
            }
        end
        return cache[id]
    end

    local function direct(id, count)
        local p = prices(id)
        if p.vendor and (not p.ah or p.vendor < p.ah) then
            return p.vendor * count, "Vendor"
        end
        return p.ah and p.ah * count, "AH"
    end

    local function quote(id, count)
        local cost, source = direct(id, count)
        local offer = { cost = cost, source = source, id = id, count = count }
        local recipe = recipes[id]
        if not recipe then return offer end

        local batches = math.ceil(count / recipe.yield)
        local total, materials = 0, {}
        for _, part in ipairs(recipe.parts) do
            local needed = part.count * batches
            local price, from = direct(part.id, needed)
            if not price then return offer end
            total = total + price
            materials[#materials + 1] = { id = part.id, count = needed, cost = price, source = from }
        end
        if not cost or total < cost then
            offer.cost, offer.source, offer.materials = total, "Craft", materials
            offer.batches, offer.yield = batches, recipe.yield
        end
        return offer
    end
    return { price = function(id) return prices(id).ah end, quote = quote }
end

local function readRecipe(schematic)
    if not schematic or not R.names[schematic.outputItemID] then return end
    local parts = {}
    for _, slot in ipairs(schematic.reagentSlotSchematics or {}) do
        if slot.reagentType == Enum.CraftingReagentType.Basic then
            local reagent = slot.reagents and slot.reagents[1]
            if not reagent or not reagent.itemID or not slot.quantityRequired then return end
            parts[#parts + 1] = { id = reagent.itemID, count = slot.quantityRequired }
        elseif slot.required then
            return
        end
    end
    if #parts > 0 and (schematic.quantityMin or 0) > 0 then
        return { yield = schematic.quantityMin, parts = parts }
    end
end

function R.LearnRecipes(recipes)
    local ui = C_TradeSkillUI
    if not ui or not ui.IsTradeSkillReady() or ui.IsDataSourceChanging()
        or ui.IsTradeSkillLinked() or ui.IsTradeSkillGuild() or ui.IsTradeSkillGuildMember()
        or ui.IsNPCCrafting() then return end
    for _, id in ipairs(ui.GetAllRecipeIDs() or {}) do
        local info = ui.GetRecipeInfo(id)
        if info and info.learned and not info.isRecraft and not info.isSalvageRecipe then
            local schematic = ui.GetRecipeSchematic(id, false)
            local recipe = readRecipe(schematic)
            if recipe then recipes[schematic.outputItemID] = recipe end
        end
    end
end

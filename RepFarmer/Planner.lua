local _, R = ...

local function lowerKnown(a, b)
    return (a or math.huge) < (b or math.huge)
end

-- Explore compares complete bundles. Tracking uses only the shortfall and
-- prefers a bundle already in the bags, even without any price history.
local function bundles(crate, market, available)
    local offers = {}
    for _, bundle in ipairs(crate.bundles) do
        local id, count = bundle[1], bundle[2]
        local need = available and math.max(0, count - available(id)) or count
        local offer = market.quote(id, need)
        if need == 0 then offer.cost, offer.source = 0, "Bags" end
        offer.size = count
        offers[#offers + 1] = offer
    end
    table.sort(offers, function(a, b)
        if a.cost ~= b.cost then return lowerKnown(a.cost, b.cost) end
        if a.count / a.size ~= b.count / b.size then return a.count / a.size < b.count / b.size end
        return a.id < b.id
    end)
    return offers
end

-- Display complete AH bundles for comparison, even if a vendor or craft
-- would be cheaper. Only the selected offer enters the delivery total.
local function alternatives(options, market)
    local others = {}
    for i = 2, #options do
        local option = options[i]
        local unit = market.price(option.id)
        others[#others + 1] = { id = option.id, count = option.count, cost = unit and unit * option.count }
    end
    table.sort(others, function(a, b)
        if a.cost ~= b.cost then return lowerKnown(a.cost, b.cost) end
        return a.id < b.id
    end)
    return others
end

-- A fill-only estimate for an unowned crate is not a purchase price.
local function rank(row)
    if not row.rate then return 3 end
    if not row.price and not row.owned then return 2 end
    return 1
end

function R.ExpectedCoin(tier)
    return tier.maxCoin * 0.8
end

local function quoteEntry(state, entry, done, sort)
    local tier = R.tiers[entry.level]
    local row = { entry = entry, done = done, owned = state.count(entry.id) > 0,
        price = state.market.price(entry.id), reward = entry.favor or tier.rep }
    if entry.bundles then
        row.options = bundles(entry, state.market)
        row.fill = row.options[1]
        row.alternatives = alternatives(row.options, state.market)
    else
        row.fill = state.market.quote(entry.item, entry.count)
        row.coin = R.ExpectedCoin(tier)
        if sort == "Proximity" then
            row.distance, row.distanceNote = R.Distance(state.position, entry)
        end
    end
    if row.fill.cost and (row.price or entry.bundles or row.owned) then
        row.total = (row.price or 0) + row.fill.cost
        row.rate = (row.total - (row.coin or 0)) / row.reward
    end
    row.profitable = row.coin and row.total and row.total < row.coin
    return row
end

function R.Explore(state, favor, sort, filter, hideDone, zone)
    local rows, zones = {}, {}
    filter = filter:lower()
    for _, entry in ipairs(favor and R.crates or R.writs) do
        local done = entry.quest and state.done(entry.quest) or false
        local tier = R.tiers[entry.level]
        local search = entry.name .. " " .. (entry.zone or "") .. " " .. (entry.customer or "")
        if tier then search = search .. " " .. tier.name end
        for _, b in ipairs(entry.bundles or {}) do search = search .. " " .. b[3] end
        local row = quoteEntry(state, entry, done, sort)
        -- A checkbox covers the whole zone, including profitable completions
        -- hidden by Show done or a text filter. Never count them as purchases.
        if not favor then
            local info = zones[entry.zone]
            if not info then
                info = { cost = 0, coin = 0, available = {} }
                zones[entry.zone] = info
            end
            if row.profitable then
                if done then
                    info.hasCompleted = true
                else
                    info.cost = info.cost + row.total
                    info.coin = info.coin + row.coin
                    table.insert(info.available, row)
                end
            end
        end
        if (not zone or entry.zone == zone) and not (hideDone and done)
            and search:lower():find(filter, 1, true) then
            rows[#rows + 1] = row
        end
    end
    table.sort(rows, function(a, b)
        if a.done ~= b.done then return not a.done end
        if sort == "Proximity" and a.distance ~= b.distance then return lowerKnown(a.distance, b.distance) end
        if sort == "Zone" and a.entry.zone ~= b.entry.zone then return a.entry.zone < b.entry.zone end
        if sort == "Price" and a.price ~= b.price then return lowerKnown(a.price, b.price) end
        if sort ~= "Name" then
            if rank(a) ~= rank(b) then return rank(a) < rank(b) end
            if a.rate ~= b.rate then return lowerKnown(a.rate, b.rate) end
        end
        return a.entry.name < b.entry.name
    end)
    if favor then return rows end

    -- First appearance ranks a zone by its best matching writ. Appending in
    -- the same order preserves every tie-breaker inside each zone.
    local groups, byZone = {}, {}
    for _, row in ipairs(rows) do
        local name = row.entry.zone
        if not byZone[name] then
            byZone[name] = {}
            groups[#groups + 1] = byZone[name]
        end
        table.insert(byZone[name], row)
    end
    local i = 0
    for _, group in ipairs(groups) do
        for _, row in ipairs(group) do
            i = i + 1
            rows[i] = row
        end
    end
    return rows, byZone, zones
end

-- Keep first-seen order for both cost breakdowns and Auctionator searches.
function R.NewShortages()
    local items, byID = {}, {}
    local function add(id, count)
        if count == 0 then return end
        if not byID[id] then
            byID[id] = { id = id, count = 0 }
            items[#items + 1] = byID[id]
        end
        byID[id].count = byID[id].count + count
    end
    return items, add
end

function R.ShoppingList(row, state, reserved)
    local count = state.count
    local function shortage(id, quantity)
        local used = reserved and reserved[id] or 0
        if reserved then reserved[id] = used + quantity end
        return math.max(0, quantity - math.max(0, count(id) - used))
    end
    local items = {}
    if row.done then return items end
    if not row.owned then items[1] = { id = row.entry.id, count = 1 } end
    local fill = row.fill
    if row.entry.bundles then
        fill = bundles(row.entry, state.market, count)[1]
    else
        fill = state.market.quote(fill.id, shortage(fill.id, fill.count))
    end
    for _, part in ipairs(fill.materials or { fill }) do
        local needed = fill.materials and shortage(part.id, part.count) or part.count
        if needed > 0 and part.source ~= "Vendor" then
            items[#items + 1] = { id = part.id, count = needed }
        end
    end
    return items
end

function R.Profitable(row)
    return not row.done and row.profitable
end

function R.ZoneShopping(rows, state)
    local items, add = R.NewShortages()
    local entries, reserved = {}, {}
    for _, row in ipairs(rows) do
        if R.Profitable(row) then
            entries[#entries + 1] = row.entry
            for _, item in ipairs(R.ShoppingList(row, state, reserved)) do
                add(item.id, item.count)
            end
        end
    end
    return items, entries
end

-- Revalue only the original selection, independent of subsequent UI filters.
function R.RepriceShopping(entries, state)
    local rows = {}
    for _, entry in ipairs(entries) do
        rows[#rows + 1] = quoteEntry(state, entry, state.done(entry.quest))
    end
    return R.ZoneShopping(rows, state)
end

local hubs = {
    Alliance = { zone = "Redridge Mountains", mapID = 1433, customer = "Marcy Baker", x = 9.7, y = 70.9 },
    Horde = { zone = "The Barrens", mapID = 1413, customer = "Dokimi", x = 50.1, y = 29.4 },
}

function R.Plan(state)
    local plan = { prepare = {}, missing = {}, pack = {}, zones = {}, writs = 0, crates = 0, accept = 0 }
    local used, needs, zones = {}, {}, {}
    local function available(id)
        return math.max(0, state.count(id) - (used[id] or 0))
    end
    local function requireItem(id, count, reason, job)
        local short = math.max(0, count - available(id))
        used[id] = (used[id] or 0) + count
        if short == 0 then return 0 end
        if not needs[id] then
            needs[id] = { id = id, count = 0, reasons = {}, jobs = {} }
            plan.missing[#plan.missing + 1] = needs[id]
        end
        local need = needs[id]
        need.count = need.count + short
        need.reasons[reason] = true
        if job.crate then need.crate = job.crate end
        if need.jobs[#need.jobs] ~= job then table.insert(need.jobs, job) end
        return short
    end
    local function delivery(entry, name, ready, job, quantity)
        quantity = quantity or 1
        local key = entry.zone
        if not zones[key] then
            zones[key] = { name = key, stops = {}, ready = 0, count = 0 }
            plan.zones[#plan.zones + 1] = zones[key]
        end
        local zone = zones[key]
        local stop = zone.stops[#zone.stops]
        if not stop or stop.entry.customer ~= entry.customer then
            stop = { entry = entry, items = {}, jobs = {}, ready = true }
            zone.stops[#zone.stops + 1] = stop
        end
        stop.items[#stop.items + 1] = name
        stop.jobs[#stop.jobs + 1] = job
        stop.ready = stop.ready and ready
        zone.count = zone.count + quantity
        if ready then
            zone.ready = zone.ready + quantity
        end
    end

    for _, level in ipairs({ 10, 20, 35 }) do
        local tier = R.tiers[level]
        local sealed = state.count(tier.sealed)
        if sealed > 0 then
            table.insert(plan.prepare, {
                text = "Open " .. sealed .. "x " .. R.WritTitle(tier, "Sealed Writ") .. " in your bags",
                tier = tier, copies = sealed, id = tier.sealed,
            })
        end
    end

    local orders = {}
    for _, w in ipairs(R.writs) do
        local held, active = state.count(w.id) > 0, state.active(w.quest)
        if (held or active) and not state.done(w.quest) then
            plan.writs = plan.writs + 1
            local order = { entry = w, active = active, held = held }
            if state.level < w.level then
                table.insert(plan.prepare, {
                    text = "Reach level " .. w.level .. " for " .. R.WritTitle(R.tiers[w.level], w.name), id = w.id, order = order,
                })
            end
            if not active then plan.accept = plan.accept + 1 end
            if not held then requireItem(w.id, 1, "Quest turn-in", order) end
            order.short = requireItem(w.item, w.count, w.name, order)
            order.ready = held and order.short == 0 and state.level >= w.level
            orders[#orders + 1] = order
        end
    end
    table.sort(orders, function(a, b)
        if a.entry.customer ~= b.entry.customer then return a.entry.customer < b.entry.customer end
        return a.entry.name < b.entry.name
    end)
    for _, order in ipairs(orders) do
        local name = R.WritTitle(R.tiers[order.entry.level], order.entry.name)
            .. (order.active and "" or " (accept)")
        delivery(order.entry, name, order.ready, order)
    end

    -- Reserve writ goods first, then consume each crate's chosen bundle once.
    local hub = hubs[state.faction]
    local sealed = 0
    for id = 248765, 248779 do sealed = sealed + state.count(id) end
    plan.crates = sealed
    if sealed > 0 and hub then
        delivery(hub, sealed .. (sealed == 1 and " sealed crate" or " sealed crates"), true, { sealed = sealed }, sealed)
    end
    for _, crate in ipairs(R.crates) do
        local byItem, copies = {}, state.count(crate.id)
        for _ = 1, copies do
            local fill = bundles(crate, state.market, available)[1]
            plan.crates = plan.crates + 1
            if not byItem[fill.id] then
                byItem[fill.id] = { crate = crate, id = fill.id, size = fill.size, copies = 0, short = 0 }
                plan.pack[#plan.pack + 1] = byItem[fill.id]
            end
            local pack = byItem[fill.id]
            pack.copies = pack.copies + 1
            pack.short = pack.short + requireItem(fill.id, fill.size, crate.name, pack)
        end
    end
    if hub then
        for _, pack in ipairs(plan.pack) do
            delivery(hub, pack.copies .. " x " .. pack.crate.name, false, pack, pack.copies)
        end
    end
    for _, need in ipairs(plan.missing) do need.offer = state.market.quote(need.id, need.count) end
    -- Rank each travel group by its nearest stop, without changing supply allocation.
    for _, zone in ipairs(plan.zones) do
        for _, stop in ipairs(zone.stops) do
            stop.distance = R.Distance(state.position, stop.entry)
        end
        table.sort(zone.stops, function(a, b)
            if a.distance ~= b.distance then return lowerKnown(a.distance, b.distance) end
            return a.entry.customer < b.entry.customer
        end)
        zone.distance = zone.stops[1].distance
    end
    table.sort(plan.zones, function(a, b)
        if a.distance ~= b.distance then return lowerKnown(a.distance, b.distance) end
        if (a.ready == a.count) ~= (b.ready == b.count) then return a.ready == a.count end
        return a.name < b.name
    end)
    return plan
end

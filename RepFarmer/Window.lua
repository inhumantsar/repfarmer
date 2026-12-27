local _, R = ...
local frame, controls, filter, summary, status, range, prev, nextPage, shopAll
local hint, exploreTab, trackTab, writTab, favorTab, sortMenu, doneButton
local zoneFilter, clearZone
local openZones, selectedZones = {}, {}
local shopZones, zoneItems, zoneWrits
local rows, lines, shopping = {}, {}, {}
local view, expanded = {}, nil
local lastPosition, elapsed = nil, 0
local tracking, favor, hideDone, sort, offset = false, false, true, "Value", 0
local visible, width = 9, 760
local rowWidth, margin, buttonWidth = 732, 10, 75
local amountWidth = 260
local amountX = rowWidth - margin - amountWidth
local buttonX = amountX - margin - buttonWidth
local gold, white, muted = "|cffffcf68", "|cfff5f1e7", "|cffabbccd"
local alternativeLabel, alternativePrice = "|cff939b9f", "|cffcb8585"
local linkColor = "|cff80d5ff"
local green, orange = "|cff77e3ad", "|cffffac70"

local money = R.Money

local function location(e)
    return ("%s  (%.1f, %.1f)"):format(e.customer, e.x, e.y)
end

local function offerDetails(tip, offer)
    local info = ("%dx %s   •   %s   %s"):format(offer.count, R.Name(offer.id), offer.source, money(offer.cost))
    if offer.batches then
        info = info .. ("   •   %d crafts of %d"):format(offer.batches, offer.yield)
    elseif offer.count > 1 and offer.cost then
        info = info .. "   •   " .. money(offer.cost / offer.count) .. " each"
    end
    tip[#tip + 1] = info
    for _, part in ipairs(offer.materials or {}) do
        tip[#tip + 1] = ("    %d x %s   •   %s   %s"):format(part.count, R.Name(part.id), part.source, money(part.cost))
    end
end

local function add(title, detail, amount, note, tip, buy, heading, prices)
    local line = { title = title, detail = detail, amount = amount, note = note,
        tip = tip, buy = buy, heading = heading, prices = prices }
    lines[#lines + 1] = line
    return line
end

local teleport = { "Talk to Sanath Lim-yo at (28.0, 50.0) to teleport up.", "Level 45+ required", heading = true }
local elites = { "Warning: Level 60 elites near the turn-in.", "Bring help at lower levels", heading = true }
local travelNotes = {
    Azshara = { ["Archmage Xylem"] = teleport, ["Rayan Dawnrisen"] = teleport, ["Joy Ar'nareth"] = teleport },
    Winterspring = { ["Earthcaller Franzahl"] = elites, Zelizax = elites },
}

local function addTravelNote(line, entry)
    local zone = travelNotes[entry.zone]
    local note = zone and zone[entry.customer]
    if not note then return end
    line.tip[#line.tip + 1] = note[1] .. " " .. note[2] .. "."
    line.travelNote = note
end

local function explore(state)
    local list, groups, zones = R.Explore(state, favor, sort, filter:GetText(), hideDone, zoneFilter)
    if zones then
        local selected = {}
        for zone, info in pairs(zones) do
            info.complete = info.hasCompleted and #info.available == 0
            if info.complete then selectedZones[zone] = nil end
            if selectedZones[zone] then
                for _, row in ipairs(info.available) do table.insert(selected, row) end
            end
        end
        -- Keep the order stable as proximity sorting moves zones around.
        table.sort(selected, function(a, b) return a.entry.id < b.entry.id end)
        -- Reserve bag contents once across every selected zone.
        zoneItems, zoneWrits = R.ZoneShopping(selected, state)
        shopZones:SetEnabled(R.CanShop() and #zoneItems > 0 or false)
    end
    local count = #list .. (favor and " crates" or " writs")
    local metric = favor and "Estimated cost per crate" or "Estimated profit per delivery"
    summary:SetText(zoneFilter and count or count .. "   •   " .. metric)
    local function order(row, ordinal)
        local e, fill = row.entry, row.fill
        local tip = { R.names[e.id] }
        local title, detail
        if favor then
            title = e.name
            detail = fill.count .. "x " .. R.names[fill.id]
            tip[2] = "Crate " .. money(row.price) .. "   •   Choose one bundle"
            for _, option in ipairs(row.options) do offerDetails(tip, option) end
        else
            local tier = R.tiers[e.level]
            title = R.WritTitle(tier, (e.count > 1 and e.count .. "x " or "") .. e.name)
            tip[1] = R.WritTitle(tier, tip[1])
            detail = "   •   " .. location(e)
            if state.level < e.level then title = orange .. "Lv " .. e.level .. "   " .. white .. title end
            tip[2] = "Level " .. e.level .. "   •   " .. e.zone .. detail
            tip[3] = "Writ " .. money(row.price) .. "   •   Pouch ~" .. money(row.coin) .. " (80% of maximum)"
            offerDetails(tip, fill)
        end
        if row.owned then title = green .. "In bags   " .. white .. title end
        if row.done then title = muted .. "Done   " .. title end
        local partial = not row.price and row.total
        local rate = R.UnitRate(row.rate, favor)
        tip[#tip + 1] = (partial and "Fill only " or "Total ") .. money(row.total) .. "   •   " .. rate
        if partial then tip[#tip + 1] = "No stored price for the order itself. Assumes you have one." end
        local amount = R.DeliveryAmount(row.total, row.coin, e.quest and row.reward, e.favor)
        local note = partial and "Fill only" or nil
        if sort == "Proximity" then
            local distance = row.distance and ("%.0f yd"):format(row.distance) or row.distanceNote or "Distance unavailable"
            note = note and (distance .. "   •   " .. note) or distance
        end
        local line = add(title, detail, amount, note,
            tip, R.ShoppingList(row, state), false, { e.id, fill.id })
        line.key, line.zone, line.ordinal = e.id, e.zone, ordinal
        if R.Profitable(row) then line.writs = { e } end
        addTravelNote(line, e)
        line.breakdown = function() return R.ExploreBreakdown(row, state.faction) end
    end
    for ordinal, row in ipairs(list) do
        local zone = row.entry.zone
        local group = groups and groups[zone]
        if not group then
            order(row, ordinal)
        elseif group[1] == row then
            local info = zones[zone]
            local open = openZones[zone]
            local tip = { zone, open and "Click to collapse this zone." or "Click to expand this zone.",
                info.complete and "All profitable writs in this zone are complete."
                    or "Check the box to shop for all profitable unfinished writs in this zone." }
            local icon = open and "Minus" or "Plus"
            local title = "|TInterface\\Buttons\\UI-" .. icon .. "Button-Up:16:16|t  " .. zone
            local profit = "Net profit   " .. R.DeliveryAmount(info.cost, info.coin)
            local header = add(title, nil, profit, "Total cost   " .. money(info.cost), tip, nil, true)
            header.zone, header.ordinal, header.complete = zone, ordinal, info.complete
            header.groupSize = #group
            -- A closed header represents the entire group in the footer.
            header.lastOrdinal = ordinal - 1 + (open and 0 or #group)
            if open then
                for i, child in ipairs(group) do order(child, ordinal + i - 1) end
            end
        end
    end
    if #list == 0 then
        add("No matches", zoneFilter and "Clear the zone filter or change the search text."
            or "Change the search text or show completed writs.")
    end
end

local function track(state)
    local plan = R.Plan(state)
    local function total(n, name)
        return n .. " " .. name .. (n == 1 and "" or "s")
    end
    summary:SetText(total(plan.writs, "writ") .. "   •   " .. total(plan.crates, "crate")
        .. "   •   " .. total(#plan.missing, "missing item"))
    hint:SetText(plan.accept > 0 and "Right-click marked writs in your bags to accept them before delivery."
        or "Bag counts update as you collect items. Click a row for costs and rewards.")
    local step, addToSection = 0
    local function section(title, note)
        step = step + 1
        local items
        items, addToSection = R.NewShortages()
        return add(step .. "    " .. title, nil, note, nil, nil, items, true)
    end
    local function action(key, jobs, ...)
        local line = add(...)
        line.key = key
        local missing
        line.details, line.amount, missing = R.TrackingBreakdown(jobs, state.market, state.faction)
        -- A supply row represents only its own item, even if its jobs need others.
        for _, item in ipairs(line.buy or missing or {}) do addToSection(item.id, item.count) end
        if not line.buy and #jobs > 1 then
            line.buy, line.buyAll = missing, true
        end
        return line
    end
    if #plan.prepare > 0 then
        section("Prepare your writs")
        for _, task in ipairs(plan.prepare) do
            action("prepare" .. task.id, { task.order or task }, task.text)
        end
    end
    if #plan.missing > 0 then
        shopping = section("Get missing items", "Bags only").buy
        for _, need in ipairs(plan.missing) do
            local offer = need.offer
            local title = "Get " .. need.count .. " x " .. R.Name(need.id)
            if #need.jobs == 1 and need.jobs[1].entry then
                local w = need.jobs[1].entry
                title = R.WritTitle(R.tiers[w.level], title)
            end
            local tip = { title }
            offerDetails(tip, offer)
            local reasons = {}
            for reason in pairs(need.reasons) do reasons[#reasons + 1] = reason end
            table.sort(reasons)
            local detail = "For " .. table.concat(reasons, ", ")
            if #reasons == 1 and reasons[1] == R.names[need.id] then
                detail = "In bags: " .. state.count(need.id) .. " / " .. (state.count(need.id) + need.count)
            end
            tip[#tip + 1] = detail
            if need.crate then
                detail = detail .. "   •   Hover for alternatives"
                tip[#tip + 1] = "Other full bundles for " .. need.crate.name
                for _, bundle in ipairs(need.crate.bundles) do
                    if bundle[1] ~= need.id then offerDetails(tip, state.market.quote(bundle[1], bundle[2])) end
                end
            end
            local ah = state.market.price(need.id)
            if offer.source ~= "AH" then tip[#tip + 1] = "AH " .. money(ah and ah * need.count) end
            action("need" .. need.id, need.jobs, title, detail, nil, nil, tip, { need }, false, { need.id })
        end
    end
    if #plan.pack > 0 then
        section("Fill your Waylaid Crates", "Use each crate in your bags")
        for _, p in ipairs(plan.pack) do
            action("pack" .. p.crate.id .. "/" .. p.id, { p },
                p.copies .. " x " .. p.crate.name, "Use " .. p.size .. " x " .. R.Name(p.id) .. " per crate")
        end
    end
    for _, zone in ipairs(plan.zones) do
        section("Travel to " .. zone.name, zone.ready .. " / " .. zone.count .. " supplied")
        for _, stop in ipairs(zone.stops) do
            local title = "Turn in at " .. location(stop.entry)
            local detail = table.concat(stop.items, ", ")
            local tip = { title }
            for _, item in ipairs(stop.items) do tip[#tip + 1] = item end
            if #stop.items > 1 then title = title .. gold .. "   (" .. #stop.items .. ")" end
            if detail:find("(accept)", 1, true) then
                tip[#tip + 1] = "Right-click each marked writ in your bags to accept it before delivery."
            end
            local line = action(zone.name .. "/" .. stop.entry.customer, stop.jobs, title, detail,
                nil, stop.ready and green .. "Supplied" or orange .. "After supplies", tip)
            addTravelNote(line, stop.entry)
        end
    end
    if #lines == 0 then
        add("No outstanding deliveries", "Carry a writ or crate, or accept a writ quest. Explore to compare costs.")
    end
end

local function label(parent, x, y, w, align, font)
    local text = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    text:SetPoint("TOPLEFT", x, -y)
    text:SetSize(w, 18)
    text:SetJustifyH(align or "LEFT")
    text:SetWordWrap(false)
    return text
end

local function button(parent, text, x, y, w, click)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetPoint("TOPLEFT", x, -y)
    b:SetSize(w, 24)
    b:SetText(text)
    b:SetScript("OnClick", click)
    return b
end

local function toggleZone(zone)
    if zone == zoneFilter then zoneFilter = nil else zoneFilter = zone end
    filter:ClearFocus()
    R.Refresh(true)
end

local function zoneLink(row)
    local link = CreateFrame("Button", nil, row)
    link:SetPoint("TOPLEFT", margin, -22)
    link.label = label(link, 0, 0, 180, "LEFT", "GameFontHighlightSmall")
    link:SetScript("OnClick", function() toggleZone(row.line.zone) end)
    link:SetScript("OnEnter", function()
        link.label:SetText(gold .. row.line.zone)
        GameTooltip:SetOwner(link, "ANCHOR_RIGHT")
        GameTooltip:SetText(zoneFilter and "Clear zone filter" or "Filter by " .. row.line.zone)
        GameTooltip:Show()
    end)
    link:SetScript("OnLeave", function()
        if row.line and row.line.zone then link.label:SetText(linkColor .. row.line.zone) end
        if GameTooltip:IsOwned(link) then GameTooltip:Hide() end
    end)
    return link
end

local function tooltip(row)
    local line = row.line
    if not line then return end
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(line.tip and line.tip[1] or line.title)
    if line.tip then
        for i = 2, #line.tip do GameTooltip:AddLine(line.tip[i], 1, 1, 1, true) end
    elseif line.detail then
        GameTooltip:AddLine(line.detail, 1, 1, 1, true)
    end
    for _, id in ipairs(line.prices or {}) do
        local age = R.PriceAge(id)
        if age and age > 0 then
            GameTooltip:AddLine(R.Name(id) .. " last seen " .. age .. (age == 1 and " day ago" or " days ago"),
                1, 0.7, 0.4, true)
        end
    end
    if row.buy:IsShown() then
        GameTooltip:AddLine("Search Auctionator for", 1, 0.81, 0.4)
        for _, item in ipairs(line.buy) do
            GameTooltip:AddLine(item.count .. " x " .. R.Name(item.id), 1, 1, 1, true)
        end
    end
    GameTooltip:Show()
end

-- Insert the selected breakdown in the same scrollable list. Keep the footer
-- indexed by orders, even when a long recipe spans several screenfuls.
local function layout(reveal)
    local anchor
    if expanded and not reveal then
        for slot = 1, visible do
            local old = view[offset + slot]
            if old and old.key == expanded then
                anchor = slot - (old.part or 0)
                break
            end
        end
    end
    view = {}
    local first, last
    for index, line in ipairs(lines) do
        line.index = index
        line.viewIndex = #view + 1
        view[#view + 1] = line
        if expanded and expanded == line.key then
            first = #view
            local details = line.details or line.breakdown()
            if line.travelNote then details = { line.travelNote, unpack(details) } end
            for i = 1, #details, 2 do
                local top, bottom = details[i], details[i + 1] or {}
                view[#view + 1] = {
                    key = line.key, index = index, part = (i + 1) / 2, top = top, bottom = bottom,
                }
            end
            last = #view
        end
    end
    if not first then
        expanded = nil
    elseif anchor then
        offset = math.min(first - anchor, last - 1)
    elseif reveal then
        offset = math.min(first - 1, math.max(offset, last - visible))
    end
end

-- Both halves of a scroll slot can start a section. Style them independently
-- so the same heading and value columns line up for every recipe length.
local function renderPair(labelText, valueText, entry, y)
    local font = entry.heading and "GameFontHighlight" or "GameFontHighlightSmall"
    local x = entry.heading and 24 or entry.nested and 60 or 42
    local color = entry.alternative and alternativeLabel or entry.heading and gold or white
    local priceColor = entry.alternative and entry.priced and alternativePrice or color
    labelText:SetFontObject(font)
    valueText:SetFontObject(font)
    labelText:SetPoint("TOPLEFT", x, -y)
    labelText:SetSize(414 - x, 18)
    valueText:SetPoint("TOPLEFT", 420, -y)
    valueText:SetSize(rowWidth - margin - 420, 18)
    labelText:SetText(entry[1] and color .. entry[1] or "")
    valueText:SetText(entry[2] and priceColor .. entry[2] or "")
end

local function renderSummary(row, line)
    row.title:SetFontObject("GameFontHighlight")
    row.detail:SetFontObject("GameFontHighlightSmall")
    row.amount:SetFontObject("GameFontHighlight")
    row.note:SetFontObject("GameFontHighlightSmall")
    local labelWidth = (row.buy:IsShown() and buttonX or amountX) - 2 * margin
    local indent = line.groupSize and 28 or 0
    row.title:SetSize(labelWidth - indent, 18)
    local zoneWidth = 0
    if line.zone and not line.heading then
        row.zone.label:SetText(linkColor .. line.zone)
        zoneWidth = math.ceil(row.zone.label:GetUnboundedStringWidth())
        row.zone:SetSize(zoneWidth, 18)
        row.zone.label:SetSize(zoneWidth, 18)
    end
    row.detail:SetSize(labelWidth - zoneWidth, 18)
    row.amount:SetSize(amountWidth, 18)
    row.note:SetSize(amountWidth, 18)
    row.title:SetPoint("TOPLEFT", margin + indent, line.detail and -3 or -13)
    row.detail:SetPoint("TOPLEFT", margin + zoneWidth, -22)
    row.amount:SetPoint("TOPLEFT", amountX, line.note and -3 or -13)
    row.note:SetPoint("TOPLEFT", amountX, -22)
    row.title:SetText((line.heading and gold or white) .. line.title)
    row.detail:SetText(line.detail and muted .. line.detail or "")
    row.amount:SetText(line.amount and gold .. line.amount or "")
    row.note:SetText(line.note and muted .. line.note or "")
end

local function display(delta)
    offset = math.max(0, math.min(offset + delta, #view - visible))
    local canShop = R.CanShop()
    for i, row in ipairs(rows) do
        local line = view[offset + i]
        if GameTooltip:IsOwned(row) or GameTooltip:IsOwned(row.zone) then GameTooltip:Hide() end
        row.line = line
        row.zone:SetShown(line and line.zone ~= nil and not line.heading or false)
        row.check:SetShown(line and line.groupSize ~= nil or false)
        if line and line.groupSize then
            row.check:SetChecked(line.complete or selectedZones[line.zone] or false)
            row.check:SetEnabled(not line.complete)
        end
        row:SetShown(line ~= nil)
        if line then
            row.buy:SetShown(canShop and line.buy and #line.buy > 0 or false)
            local bulk = line.heading or line.buyAll
            row.buy:SetText(tracking and (bulk and "Buy All" or "Buy...") or "Shop...")
            local selected = line.key and line.key == expanded
            -- Bridge the two-pixel gutter only inside the expanded panel.
            local following = view[offset + i + 1]
            local joined = line.part and i < visible and following and following.part
            row:SetSize(rowWidth, joined and 46 or 44)
            if line.part then row.bg:SetColorTexture(0.06, 0.16, 0.19, 1)
            elseif selected then row.bg:SetColorTexture(0.13, 0.32, 0.35, 1)
            elseif line.heading then row.bg:SetColorTexture(0.12, 0.29, 0.32, 0.75)
            else row.bg:SetColorTexture(0.08, 0.12, 0.16, i % 2 == 1 and 0.85 or 0.45) end
            if line.part then
                renderPair(row.title, row.amount, line.top, 3)
                renderPair(row.detail, row.note, line.bottom, 26)
            else
                renderSummary(row, line)
            end
        end
    end
    prev:SetEnabled(offset > 0)
    nextPage:SetEnabled(offset + visible < #view)
    -- Zone headers and expanded details occupy slots, not additional writs.
    local first = lines[view[offset + 1].index]
    local last = lines[view[math.min(offset + visible, #view)].index]
    local final = lines[#lines]
    range:SetText(("%d - %d / %d"):format(first.ordinal or first.index, last.lastOrdinal or last.ordinal or last.index,
        final.lastOrdinal or final.ordinal or #lines))
    shopAll:SetShown(tracking and canShop and #shopping > 1 or false)
end

local function toggleRow(row)
    local line = row.line
    if line and line.groupSize then
        local open = not openZones[line.zone]
        openZones[line.zone] = open
        if open then
            -- Reveal the children even when the header was the last visible row.
            offset = math.max(offset, line.viewIndex + math.min(line.groupSize, visible - 1) - visible)
        end
        R.Refresh()
        return
    end
    if not line or not line.key then return end
    -- Translate the old scroll offset back to source rows before replacing details.
    offset = view[offset + 1].index - 1
    if expanded == line.key then expanded = nil else expanded = line.key end
    layout(true)
    display(0)
end

function R.Refresh(reset, state)
    if not frame or not frame:IsShown() then return end
    if reset then offset, expanded = 0, nil end
    lines, shopping = {}, {}
    state = state or R.State()
    controls:SetShown(not tracking)
    clearZone:SetShown(not tracking and zoneFilter ~= nil)
    if zoneFilter then clearZone:SetText(zoneFilter .. "   ×") end
    hint:SetShown(tracking)
    exploreTab:SetEnabled(tracking)
    trackTab:SetEnabled(not tracking)
    PanelTemplates_DeselectTab(favor and writTab or favorTab)
    PanelTemplates_SelectTab(favor and favorTab or writTab)
    lastPosition = (tracking or sort == "Proximity") and R.PlayerPosition() or nil
    state.position = lastPosition
    doneButton:SetShown(not favor)
    doneButton:SetText(hideDone and "Show done" or "Hide done")
    local writs = not tracking and not favor
    shopZones:SetShown(writs)
    summary:SetPoint("TOPLEFT", writs and 303 or 223, -35)
    summary:SetSize(writs and 350 or 395, 18)
    if tracking then track(state) else explore(state) end
    if not R.HasPrices() then status:SetText(orange .. "Auctionator unavailable. Prices and shopping need Auctionator.")
    elseif R.CanShop() then status:SetText("Shopping opens a search. Review live prices before buying.")
    elseif tracking then status:SetText("Open the Auction House to shop for missing items.")
    elseif favor then status:SetText("Stored costs   •   ? unknown   •   Click for details")
    else status:SetText("Stored estimates   •   ? unknown   •   + profit   •   Click for details") end
    layout(false)
    display(0)
end

local function selectTab(track)
    if not track then openZones = {} end
    tracking = track
    filter:ClearFocus()
    R.Refresh(true)
end

local function category(isFavor)
    if favor == isFavor then return end
    favor, sort, zoneFilter = isFavor, "Value", nil
    openZones = {}
    sortMenu:GenerateMenu()
    filter:SetText("")
    filter:ClearFocus()
    R.Refresh(true)
end

local function categoryTab(text, x, width, isFavor)
    local tab = CreateFrame("Button", nil, controls, "PanelTopTabButtonTemplate")
    tab:SetPoint("TOPLEFT", x, 0)
    tab:SetText(text)
    PanelTemplates_TabResize(tab, 0, width)
    tab:SetScript("OnClick", function() category(isFavor) end)
    return tab
end

local function sortOptions(_, root)
    local choices = favor and { "Value", "Price", "Name" }
        or { "Value", "Zone", "Proximity", "Price", "Name" }
    for _, choice in ipairs(choices) do
        root:CreateRadio(choice, function() return sort == choice end, function()
            sort = choice
            R.Refresh(true)
        end)
    end
end

local function updateProximity(_, delta)
    if not tracking and sort ~= "Proximity" then return end
    elapsed = elapsed + delta
    if elapsed < 1 then return end
    elapsed = 0
    local pos = R.PlayerPosition()
    if not pos and not lastPosition then return end
    if not pos or not lastPosition or pos.instance ~= lastPosition.instance
        or pos.north ~= lastPosition.north or pos.west ~= lastPosition.west then
        R.Refresh()
    end
end

local function create()
    frame = CreateFrame("Frame", "RepFarmerFrame", UIParent, "BasicFrameTemplateWithInset")
    frame:Hide()
    frame:SetSize(width, 546)
    frame:SetPoint("CENTER")
    frame:SetToplevel(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:SetScript("OnUpdate", updateProximity)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel", function(_, delta) display(-delta) end)
    table.insert(UISpecialFrames, "RepFarmerFrame")
    label(frame, 15, 3, 200):SetText(gold .. "RepFarmer")
    exploreTab = button(frame, "Explore", 14, 32, 98, function() selectTab(false) end)
    trackTab = button(frame, "Tracking", 116, 32, 98, function() selectTab(true) end)
    shopZones = button(frame, "Shop", 218, 32, 76, function() R.Shop(zoneItems, zoneWrits) end)
    summary = label(frame, 303, 35, 350)
    clearZone = button(frame, "", 390, 32, 232, function() toggleZone(nil) end)
    button(frame, "Refresh", 660, 32, 85, function() R.Refresh() end)
    controls = CreateFrame("Frame", nil, frame)
    controls:SetPoint("TOPLEFT", 14, -64)
    controls:SetSize(rowWidth, 32)
    writTab = categoryTab("Writs", 0, 80, false)
    favorTab = categoryTab("Merchant's Favor", 84, 147, true)
    label(controls, 236, 3, 33, "RIGHT"):SetText("Sort")
    sortMenu = CreateFrame("DropdownButton", nil, controls, "WowStyle1DropdownTemplate")
    sortMenu:SetPoint("TOPLEFT", 274, 0)
    sortMenu:SetSize(122, 24)
    sortMenu:SetupMenu(sortOptions)
    doneButton = button(controls, "", 402, 0, 100, function()
        hideDone = not hideDone
        R.Refresh(true)
    end)
    label(controls, 504, 3, 44, "RIGHT"):SetText("Filter")
    filter = CreateFrame("EditBox", nil, controls, "InputBoxTemplate")
    filter:SetSize(166, 24)
    filter:SetPoint("TOPLEFT", 560, 0)
    filter:SetAutoFocus(false)
    filter:SetScript("OnTextChanged", function() R.Refresh(true) end)
    filter:SetScript("OnEscapePressed", filter.ClearFocus)
    filter:SetScript("OnEnterPressed", filter.ClearFocus)
    hint = label(frame, 18, 67, 575, "LEFT", "GameFontHighlightSmall")
    shopAll = button(frame, "Shop missing", 608, 64, 137, function() R.Shop(shopping) end)

    for i = 1, visible do
        local row = CreateFrame("Button", nil, frame)
        rows[i] = row
        row:SetPoint("TOPLEFT", 14, -96 - (i - 1) * 46)
        row:SetSize(rowWidth, 44)
        row.bg = row:CreateTexture(nil, "BACKGROUND")
        row.bg:SetAllPoints()
        row.title = label(row, 10, 3, 430)
        row.detail = label(row, 10, 22, 430, "LEFT", "GameFontHighlightSmall")
        row.zone = zoneLink(row)
        row.check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
        row.check:SetPoint("TOPLEFT", 6, -8)
        row.check:SetSize(28, 28)
        row.check:SetScript("OnClick", function(self)
            selectedZones[row.line.zone] = self:GetChecked() or nil
            R.Refresh()
        end)
        row.amount = label(row, amountX, 3, amountWidth, "RIGHT")
        row.note = label(row, amountX, 22, amountWidth, "RIGHT", "GameFontHighlightSmall")
        row.buy = button(row, "", buttonX, 10, buttonWidth, function() R.Shop(row.line.buy, row.line.writs) end)
        row.buy:SetScript("OnEnter", function() tooltip(row) end)
        row.buy:SetScript("OnLeave", function() GameTooltip:Hide() end)
        row:EnableMouse(true)
        row:SetScript("OnClick", toggleRow)
        row:SetScript("OnEnter", function(self)
            if self.line and not self.line.part and (not expanded or self.line.key ~= expanded) then tooltip(self) end
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    status = label(frame, 17, 516, 504, "LEFT", "GameFontHighlightSmall")
    prev = button(frame, "Prev", 524, 513, 55, function() display(-visible) end)
    range = label(frame, 579, 516, 110, "CENTER", "GameFontHighlightSmall")
    nextPage = button(frame, "Next", 689, 513, 56, function() display(visible) end)
end

function R.Toggle(tab)
    if not frame then create() end
    if frame:IsShown() and not tab then frame:Hide() return end
    if not frame:IsShown() then selectedZones = {} end
    frame:Show()
    selectTab(tab == "track" or (not tab and tracking))
end

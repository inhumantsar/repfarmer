local _, R = ...
local green, red = "|cff77e3ad", "|cffff9285"
local supply = { Alliance = "Azeroth Commerce Authority", Horde = "Durotar Supply and Logistics" }

local function coinIcon(name)
    return "|TInterface\\MoneyFrame\\UI-" .. name .. "Icon:12:12:1:0|t"
end
local goldIcon, silverIcon, copperIcon = coinIcon("Gold"), coinIcon("Silver"), coinIcon("Copper")

local function money(value)
    if not value then return "?" end
    if value > 0 and value < 0.5 then return "<1" .. copperIcon end
    local n = math.floor(value + 0.5)
    local g, s, c = math.floor(n / 10000), math.floor(n / 100) % 100, n % 100
    local coins = {}
    if g > 0 then coins[#coins + 1] = g .. goldIcon end
    if s > 0 then coins[#coins + 1] = s .. silverIcon end
    if c > 0 or n == 0 then coins[#coins + 1] = c .. copperIcon end
    return table.concat(coins, " ")
end
R.Money = money

local function item(list, label, value, nested)
    list[#list + 1] = { label, value, nested = nested }
end

local function component(costs, offer, nested)
    local name = offer.count .. "x " .. R.Name(offer.id)
    if offer.materials then name = name .. " (craft)" end
    if offer.source == "Vendor" then name = name .. " (vendor)" end
    item(costs, name, money(offer.cost), nested)
    for _, part in ipairs(offer.materials or {}) do component(costs, part, true) end
end

local function rewardText(coin, rep, favor, unknownFavor)
    local parts = {}
    if coin > 0 then parts[#parts + 1] = money(coin) end
    if rep > 0 then parts[#parts + 1] = rep .. " rep" end
    if favor > 0 then parts[#parts + 1] = favor .. " Favor" end
    if unknownFavor then parts[#parts + 1] = "? Favor" end
    return table.concat(parts, " · ")
end

local function signedMoney(profit)
    if not profit then return "?" end
    if profit == 0 then return money(0) end
    local sign = profit > 0 and green .. "+" or red .. "-"
    return sign .. money(math.abs(profit)) .. "|r"
end

function R.UnitRate(cost, isFavor)
    if isFavor then return money(cost) .. " / Favor" end
    return signedMoney(cost and -cost) .. " / rep"
end

function R.DeliveryAmount(total, coin, rep, favor)
    -- Crates award Favor without a coin payout. Show the cost to earn it.
    if (favor or 0) > 0 and (rep or 0) == 0 then
        return money(total) .. " (" .. R.UnitRate(total and total / favor, true) .. ")"
    end
    local profit = total and (coin or 0) - total
    local text = signedMoney(profit)
    -- A combined writ and crate delivery has no single per-point rate.
    if (rep or 0) > 0 and (favor or 0) == 0 then
        return text .. " (" .. R.UnitRate(profit and -profit / rep, false) .. ")"
    end
    return text
end

local function statement(costs, rewards, total, coin, rep, favor, unknownFavor)
    local lines = {}
    local function section(title, value, entries)
        lines[#lines + 1] = { title, value, heading = true }
        for _, entry in ipairs(entries or {}) do lines[#lines + 1] = entry end
    end
    section("Costs", money(total), costs)
    section("Rewards", rewardText(coin, rep, favor, unknownFavor), rewards)
    return lines, R.DeliveryAmount(total, coin, rep, favor)
end

local function writRewards(rewards, faction, coin, rep)
    item(rewards, "1x Coin Pouch", money(coin))
    item(rewards, supply[faction] or "Supply reputation", rep .. " rep")
end

function R.ExploreBreakdown(row, faction)
    local e, costs, rewards = row.entry, {}, {}
    local name = R.names[e.id]
    if e.quest then name = R.WritTitle(R.tiers[e.level], name) end
    local assumed = not row.price and row.total
    item(costs, "1x " .. name, assumed and "Assumed owned" or money(row.price))
    component(costs, row.fill)
    if e.quest then
        writRewards(rewards, faction, row.coin, row.reward)
        if row.done then item(rewards, "Already completed", "No repeat reward") end
        return statement(costs, rewards, row.total, row.coin, row.reward, 0)
    end
    for _, option in ipairs(row.alternatives) do
        costs[#costs + 1] = {
            "or " .. option.count .. "x " .. R.Name(option.id),
            "AH  " .. money(option.cost),
            alternative = true,
            priced = option.cost ~= nil,
        }
    end
    item(rewards, "Merchant's Favor", row.reward .. " Favor")
    return statement(costs, rewards, row.total, 0, 0, row.reward)
end

-- Charge only the remaining quantities, combining shared items before quoting
-- so a craft batch can cover more than one delivery.
function R.TrackingBreakdown(jobs, market, faction)
    local costs, rewards, needed, ids = {}, {}, {}, {}
    local rep, coin, favor, sealed = 0, 0, 0, 0
    local function need(id, count)
        if count == 0 then return end
        if not needed[id] then ids[#ids + 1] = id end
        needed[id] = (needed[id] or 0) + count
    end
    for _, job in ipairs(jobs) do
        if job.entry then
            local w = job.entry
            local tier = R.tiers[w.level]
            local pouch = R.ExpectedCoin(tier)
            rep, coin = rep + tier.rep, coin + pouch
            if not job.held then need(w.id, 1) end
            need(w.item, job.short)
            if #jobs == 1 then
                writRewards(rewards, faction, pouch, tier.rep)
            else
                item(rewards, R.WritTitle(tier, w.name), rewardText(pouch, tier.rep, 0))
            end
        elseif job.crate then
            local reward = job.copies * job.crate.favor
            favor = favor + reward
            need(job.id, job.short)
            item(rewards, job.copies .. "x " .. job.crate.name, reward .. " Favor")
        elseif job.tier then
            local tier = job.tier
            item(costs, "Open to identify the required item", "?")
            local copies = job.copies
            item(rewards, copies .. "x Coin Pouch", money(R.ExpectedCoin(tier) * copies))
            item(rewards, supply[faction] or "Supply reputation", tier.rep * copies .. " rep")
            return statement(costs, rewards, nil, R.ExpectedCoin(tier) * copies, tier.rep * copies, 0)
        else
            sealed = sealed + job.sealed
        end
    end
    if sealed > 0 then item(rewards, sealed .. "x Sealed Crate", "? Favor") end
    local total = 0
    for _, id in ipairs(ids) do
        local offer = market.quote(id, needed[id])
        component(costs, offer)
        total = total and offer.cost and total + offer.cost
    end
    if #costs == 0 then item(costs, "All supplies in bags", money(0)) end
    return statement(costs, rewards, total, coin, rep, favor, sealed > 0)
end

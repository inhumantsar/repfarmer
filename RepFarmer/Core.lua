local addon, R = ...
local events = CreateFrame("Frame")
local recipes = {}
local pending, professionOpen, learn

-- UnitPosition and GetWorldPosFromMapPos both give northing first, in yards.
-- Coordinates only share an origin inside the same world instance.
local destinations = {}
function R.PlayerPosition()
    if not UnitPosition or not C_Map or not C_Map.GetWorldPosFromMapPos or not CreateVector2D then return end
    if IsInInstance and IsInInstance() then return end
    local north, west, _, instance = UnitPosition("player")
    if issecretvalue and (issecretvalue(north) or issecretvalue(west) or issecretvalue(instance)) then return end
    if north and west and instance then
        return { north = north, west = west, instance = instance }
    end
end

function R.Distance(position, entry)
    if not position or not entry.mapID then return end
    local point = destinations[entry]
    if not point then
        local instance, world = C_Map.GetWorldPosFromMapPos(entry.mapID, CreateVector2D(entry.x / 100, entry.y / 100))
        if not world or not instance then return end
        local north, west = world:GetXY()
        point = { instance = instance, north = north, west = west }
        destinations[entry] = point
    end
    if position.instance ~= point.instance then return nil, "Other continent" end
    return math.sqrt((position.north - point.north)^2 + (position.west - point.west)^2)
end

function R.State()
    local counts = {}
    return {
        market = R.Market(recipes),
        count = function(id)
            if not counts[id] then counts[id] = C_Item.GetItemCount(id, false, false, false) end
            return counts[id]
        end,
        active = C_QuestLog.IsOnQuest,
        done = C_QuestLog.IsQuestFlaggedCompleted,
        faction = UnitFactionGroup("player"),
        level = UnitLevel("player"),
    }
end

local function update()
    pending = false
    if learn and professionOpen then
        learn = false
        R.LearnRecipes(recipes)
    end
    R.Refresh()
end

for _, event in ipairs({
    "ADDON_LOADED", "BAG_UPDATE_DELAYED", "QUEST_LOG_UPDATE", "QUEST_TURNED_IN",
    "PLAYER_ENTERING_WORLD", "PLAYER_LEVEL_UP", "AUCTION_HOUSE_SHOW", "AUCTION_HOUSE_CLOSED",
    "TRADE_SKILL_SHOW", "TRADE_SKILL_LIST_UPDATE", "TRADE_SKILL_DATA_SOURCE_CHANGED", "TRADE_SKILL_CLOSE",
}) do events:RegisterEvent(event) end

events:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= addon then return end
        self:UnregisterEvent(event)
        RepFarmerDB = RepFarmerDB or {}
        RepFarmerDB.recipes = RepFarmerDB.recipes or {}
        recipes = RepFarmerDB.recipes
        return
    elseif event == "AUCTION_HOUSE_CLOSED" then
        R.CancelShopping()
    elseif event == "TRADE_SKILL_CLOSE" then
        professionOpen = false
    elseif event:find("^TRADE_SKILL_") then
        if event == "TRADE_SKILL_SHOW" then professionOpen = true end
        learn = true
    end
    if not pending then
        pending = true
        C_Timer.After(0.1, update)
    end
end)

local minimapButton = CreateFrame("Button", "RepFarmerMinimapButton", Minimap)
minimapButton:SetSize(32, 32)
minimapButton:SetPoint("CENTER", Minimap, "BOTTOMLEFT", 22, 22)
minimapButton:SetFrameStrata("MEDIUM")
minimapButton:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

local icon = minimapButton:CreateTexture(nil, "ARTWORK")
icon:SetSize(20, 20)
icon:SetPoint("CENTER")
icon:SetTexture("Interface\\Icons\\INV_Scroll_03")
local border = minimapButton:CreateTexture(nil, "OVERLAY")
border:SetSize(54, 54)
border:SetPoint("TOPLEFT")
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

minimapButton:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("RepFarmer")
    GameTooltip:AddLine("Click to open or close the window.")
    GameTooltip:Show()
end)
minimapButton:SetScript("OnLeave", function() GameTooltip:Hide() end)
minimapButton:SetScript("OnClick", function() R.Toggle() end)

SLASH_REPFARMER1 = "/repfarmer"
SLASH_REPFARMER2 = "/rpf"
SlashCmdList.REPFARMER = function(message)
    local tab = message:lower():match("^%s*(%S+)")
    if tab == "tracking" then tab = "track" end
    R.Toggle(tab)
end

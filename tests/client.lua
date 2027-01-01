-- Minimal Forever client. Exercise the actual TOC, event handlers, row buttons
-- and slash command in addition to the pure planning functions.
local client = { frames = {}, timers = {}, open = false }
local Widget = {}
function Widget:SetFontObject(font) self.font = font end
function Widget:SetSize(w, h) self.width, self.height = w, h end
function Widget:SetPoint(_, x, y) self.x, self.y = x, y end
function Widget:SetText(text) self.text = text end
function Widget:GetUnboundedStringWidth()
    return #self.text:gsub("|c%x%x%x%x%x%x%x%x", "") * 6
end
function Widget:GetText() return self.text or "" end
function Widget:SetEnabled(enabled) self.enabled = enabled end
function Widget:SetChecked(checked) self.checked = checked end
function Widget:GetChecked() return self.checked end
function Widget:SetShown(shown) self.shown = shown end
function Widget:IsShown() return self.shown end
function Widget:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function Widget:Hide() self.shown = false end
function Widget:Show() self.shown = true end
function Widget:SetScript(name, fn) self.scripts[name] = fn end
function Widget:RegisterEvent(event) self.events[event] = true end
function Widget:UnregisterEvent(event) self.events[event] = nil end
function Widget:CreateFontString() return CreateFrame("FontString", nil, self) end
function Widget:CreateTexture() return CreateFrame("Texture", nil, self) end
function PanelTemplates_TabResize(tab, _, width)
    assert(tab.template == "PanelTopTabButtonTemplate")
    tab.width = width
end
function PanelTemplates_SelectTab(tab) tab.selected = true tab:SetEnabled(false) end
function PanelTemplates_DeselectTab(tab) tab.selected = false tab:SetEnabled(true) end

function Widget:SetupMenu(generate)
    assert(self.template == "WowStyle1DropdownTemplate")
    self.generate = generate
    self:GenerateMenu()
end

function Widget:GenerateMenu()
    local options = {}
    self.options = options
    self.generate(self, { CreateRadio = function(_, text, selected, choose)
        options[text] = choose
        if selected() then self:SetText(text) end
    end })
end

function Widget:Choose(text)
    assert(self:IsVisible() and self.options[text])
    self.options[text]()
    self:GenerateMenu()
end

function Widget:Click()
    assert(self.enabled and self:IsVisible())
    if self.kind == "CheckButton" then self.checked = not self.checked end
    self.scripts.OnClick(self)
end

for _, key in ipairs({
    "SetJustifyH", "SetWordWrap", "SetColorTexture", "SetAllPoints",
    "SetTexture", "SetHighlightTexture", "SetFrameStrata",
    "SetToplevel", "SetMovable", "SetClampedToScreen", "EnableMouse", "RegisterForDrag",
    "StartMoving", "StopMovingOrSizing", "EnableMouseWheel", "SetAutoFocus", "ClearFocus",
}) do Widget[key] = function() end end

function CreateFrame(kind, name, parent, template)
    local frame = setmetatable({ kind = kind, template = template, shown = true, enabled = true, parent = parent,
        scripts = {}, events = {} }, { __index = Widget })
    client.frames[#client.frames + 1] = frame
    if name then _G[name] = frame end
    return frame
end

function client.find(value)
    for _, widget in ipairs(client.frames) do
        if widget:IsVisible() and widget.text and widget.text:find(value, 1, true) then return widget end
    end
end

function client.fire(event, ...)
    for _, frame in ipairs(client.frames) do
        if frame.events[event] then frame.scripts.OnEvent(frame, event, ...) end
    end
end

function client.flush()
    local timers = client.timers
    client.timers = {}
    for _, callback in ipairs(timers) do callback() end
end

function client.reset()
    client.bags, client.quests, client.done = {}, {}, {}
    client.prices, client.vendor, client.search = {}, {}, nil
    client.searches = 0
    client.open, client.faction, client.level = false, "Horde", 60
end
client.reset()
UIParent, UISpecialFrames, SlashCmdList = CreateFrame("Frame"), {}, {}
Minimap = CreateFrame("Frame", nil, UIParent)
GameTooltip = { IsOwned = function() return false end }
C_Timer = { After = function(_, callback) table.insert(client.timers, callback) end }
C_Item = {
    GetItemInfo = function(id) return client.localized and client.localized[id] end,
    GetItemCount = function(id, bank) assert(not bank) return client.bags[id] or 0 end,
}
C_QuestLog = {
    IsOnQuest = function(id) return client.quests[id] or false end,
    IsQuestFlaggedCompleted = function(id) return client.done[id] or false end,
}
function UnitFactionGroup() return client.faction end
function UnitLevel() return client.level end
function GetLocale() return "enUS" end
AuctionHouseFrame = { IsShown = function() return client.open end }
Auctionator = { API = { v1 = {
    GetAuctionPriceByItemID = function(caller, id) assert(caller == "RepFarmer") return client.prices[id] end,
    GetVendorPriceByItemID = function(_, id) return client.vendor[id] end,
    MultiSearchAdvanced = function(caller, terms)
        assert(client.open and caller == "RepFarmer")
        client.search = terms
        client.searches = client.searches + 1
        if #terms > 0 then client.shoppingEvent("SearchStart") end
    end,
} } }

Auctionator.Shopping = { Tab = { Events = { SearchStart = "shopping start", SearchEnd = "shopping end" } } }
Auctionator.EventBus = { listeners = {} }
function Auctionator.EventBus:Register(listener, events)
    for _, event in ipairs(events) do
        assert(not self.listeners[event], "duplicate search listener")
        self.listeners[event] = listener
    end
end
function client.shoppingEvent(name)
    local event = Auctionator.Shopping.Tab.Events[name]
    local listener = Auctionator.EventBus.listeners[event]
    if listener then listener:ReceiveEvent(event) end
end

local R = {}
for file in io.lines("RepFarmer/RepFarmer.toc") do
    if file:match("%.lua$") then assert(loadfile("RepFarmer/" .. file))("RepFarmer", R) end
end
client.fire("ADDON_LOADED", "RepFarmer")
client.R = R
return client

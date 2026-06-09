-- IlneaVendor.lua
-- Version 2.3

local NPC_NAME = "Илнея Кровавый Шип"
local SARGERAS_BLOOD = 124124

local ITEMS = {
    {150737,"Огромный ящик с ресурсами оплота класса",1},
    {142156,"Ящик с ресурсами оплота класса",1},
    {124117,"Постная рулька",10},
    {124118,"Жирный медвежий стейк",10},
    {124119,"Крупные ароматные ребрышки",10},
    {124120,"Кровь силы",10},
    {124121,"Яйцо дикой птицы",10},
    {124107,"Проклятая ставрида",10},
    {124108,"Мохножабрый окунь",10},
    {124109,"Лосось Крутогорья",10},
    {124110,"Штормовой скат",10},
    {124111,"Руночешуйный кои",10},
    {124112,"Черная барракуда",10},
    {124101,"Айтрил",10},
    {124102,"Грезолист",10},
    {124103,"Лисоцвет",10},
    {124104,"Фьярнскаггл",10},
    {124105,"Звездная роза",3},
    {123918,"Руда силового камня",10},
    {123919,"Сланец Скверны",5},
    {124115,"Твердокаменная кожа",10},
    {124113,"Штормовая чешуя",10},
    {124438,"Целый коготь",20},
    {124439,"Целый зуб",20},
    {124440,"Шал'дорайский шелк",10},
    {124437,"Архана",10},
    {124441,"Осколок силового света",3},
}

local function CreatePixelBorder(parent, r, g, b, thickness)
    thickness = thickness or 2
    local sides = {
        t = {"TOPLEFT",    "TOPRIGHT",    true},
        b = {"BOTTOMLEFT", "BOTTOMRIGHT", true},
        l = {"TOPLEFT",    "BOTTOMLEFT",  false},
        r = {"TOPRIGHT",   "BOTTOMRIGHT", false},
    }
    local textures = {}
    for _, s in pairs(sides) do
        local tex = parent:CreateTexture(nil, "OVERLAY")
        tex:SetColorTexture(r, g, b, 1)
        if s[3] then
            tex:SetHeight(thickness)
            tex:SetPoint(s[1], parent, s[1], 0, 0)
            tex:SetPoint(s[2], parent, s[2], 0, 0)
        else
            tex:SetWidth(thickness)
            tex:SetPoint(s[1], parent, s[1], 0, 0)
            tex:SetPoint(s[2], parent, s[2], 0, 0)
        end
        table.insert(textures, tex)
    end
    return textures
end

local function FindMerchantSlot(itemName)
    for i = 1, GetMerchantNumItems() do
        local name = GetMerchantItemInfo(i)
        if name == itemName then
            return i
        end
    end
end

local function BuyItem(itemName, amount)

    local slot = FindMerchantSlot(itemName)
    if not slot then return end

    if amount < 1 then
        amount = 1
    end

    if amount > 200 then
        amount = 200
    end

    for i = 1, amount do
        BuyMerchantItem(slot, 1)
    end
end

local frame = CreateFrame("Frame", "IlneaVendorFrame", UIParent)
frame:SetSize(340, 340)
frame:Hide()

frame:SetBackdrop({
    bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile     = true,
    tileSize = 16,
    edgeSize = 16,
    insets   = { left = 4, right = 4, top = 4, bottom = 4 }
})

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
title:SetPoint("TOP", 0, -10)
title:SetText("Ilnea Vendor")

local bloodIcon = frame:CreateTexture(nil, "ARTWORK")
bloodIcon:SetSize(20, 20)
bloodIcon:SetPoint("TOP", -30, -30)
bloodIcon:SetTexture(GetItemIcon(SARGERAS_BLOOD))

local bloodText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
bloodText:SetPoint("LEFT", bloodIcon, "RIGHT", 5, 0)

local buttons = {}

for i, data in ipairs(ITEMS) do
    local itemID    = data[1]
    local itemName  = data[2]
    local itemCount = data[3]

    local btn = CreateFrame("Button", nil, frame)
    btn:SetSize(40, 40)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")

    local row = math.floor((i - 1) / 6)
    local col = (i - 1) % 6
    btn:SetPoint("TOPLEFT", 12 + col * 52, -60 - row * 52)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetAllPoints()
    icon:SetTexture(GetItemIcon(itemID))

    local hl = btn:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.15)

    local countText = btn:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
    countText:SetPoint("BOTTOMRIGHT", -2, 2)
    countText:SetText(itemCount)

    local borderTextures = CreatePixelBorder(btn, 1, 0.82, 0, 2)
    for _, tex in ipairs(borderTextures) do
        tex:Hide()
    end

    btn.borderTextures = borderTextures
    btn.icon           = icon
    btn.itemID         = itemID
    btn.itemName       = itemName

    btn:SetScript("OnEnter", function(self)
        for _, tex in ipairs(self.borderTextures) do tex:Show() end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(self.itemID)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("ЛКМ — купить 1×",            0, 1, 0)
        GameTooltip:AddLine("ПКМ — купить 5×",            0, 1, 0)
        GameTooltip:AddLine("Shift+ЛКМ — купить 10×",     0, 1, 0)
        GameTooltip:AddLine("Ctrl+ЛКМ — купить максимум", 0, 1, 0)
        GameTooltip:Show()
    end)

    btn:SetScript("OnLeave", function(self)
        for _, tex in ipairs(self.borderTextures) do tex:Hide() end
        GameTooltip:Hide()
    end)

btn:SetScript("OnClick", function(self, button)

    local amount

    if IsControlKeyDown() then
        amount = GetItemCount(SARGERAS_BLOOD, true)

    elseif IsShiftKeyDown() then
        amount = 10

    elseif button == "RightButton" then
        print(button)
        amount = 5

    else
        amount = 1
    end

    if amount and amount > 0 then
        BuyItem(self.itemName, amount)
    end
end)

table.insert(buttons, btn)
end

local events = CreateFrame("Frame")

local events = CreateFrame("Frame")
events:RegisterEvent("MERCHANT_SHOW")
events:RegisterEvent("MERCHANT_CLOSED")
events:RegisterEvent("BAG_UPDATE_DELAYED")
events:RegisterEvent("PLAYERBANKSLOTS_CHANGED")

events:SetScript("OnEvent", function(_, event)

    if event == "MERCHANT_SHOW" then
        if UnitName("npc") == NPC_NAME then
            frame:ClearAllPoints()
            frame:SetPoint("LEFT", MerchantFrame, "RIGHT", 10, 0)
            frame:Show()
        end
    elseif event == "MERCHANT_CLOSED" then
        frame:Hide()
    end

    local total = GetItemCount(SARGERAS_BLOOD, true)
    bloodText:SetText(total)

    for _, btn in ipairs(buttons) do
        btn.icon:SetDesaturated(total <= 0)
    end
end)
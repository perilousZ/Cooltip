local CT, Const, C = unpack(select(2, ...))

---@type Cooltip
local Cooltip = LibStub("AceAddon-3.0"):NewAddon("Cooltip")
local LSM = LibStub("LibSharedMedia-3.0")


-- TODO: Break initialization out into its own module

function Cooltip:OnInitialize()
    self.db = LibStub("AceDB-3.0"):New("CooltipDB", CT.defaultConfig)

    local LDB = LibStub("LibDataBroker-1.1")
    local LDBIcon = LibStub("LibDBIcon-1.0")

    local cooltip = self
    C:SetupConfig()

    local miniButton = LDB:NewDataObject("Cooltip", {
        type = "data source",
        text = "Cooltip",
        icon = "Interface\\AddOns\\Cooltip\\minimap.tga",
        OnClick = function(self, button)
            if button == "LeftButton" then
                if SettingsPanel and SettingsPanel:IsShown() then
                    SettingsPanel:Hide();
                else
                    Settings.OpenToCategory("Cooltip");
                end
            elseif button == "RightButton" then
                LibStub("AceConfigDialog-3.0"):Open("Cooltip")
            end
        end,

        OnTooltipShow = function(tooltip)
            if not tooltip or not tooltip.AddLine then return end
            tooltip:AddLine("Cooltip")
            tooltip:AddLine(" ")
            tooltip:AddLine("Left-click: Open Cooltip")
            tooltip:AddLine("Right-click: Open Cooltip Settings")
        end,
    })

    LDBIcon:Register("Cooltip", miniButton, self.db.profile.minimap)
    LDBIcon:Show("Cooltip")

    cooltip:RefreshStyle()
    cooltip:SetHooks()
end

-- Replaces all textures in a given frame (and its children) with white
local function ReplaceAllTexturesWithWhite(frame)
    if not frame then return end

    -- Iterate over all regions of the frame
    for i = 1, frame:GetNumRegions() do
        local region = select(i, frame:GetRegions())
        if region and region:IsObjectType("Texture") then
            region:SetTexture("Interface/AddOns/Cooltip/assets/white")
            region:SetSize(1, 1)
        end
    end

    -- Recurse into child frames
    if frame.GetChildren then
        for i, child in ipairs({ frame:GetChildren() }) do
            ReplaceAllTexturesWithWhite(child)
        end
    end
end

function Cooltip:SetStyle(tt)
    local borderColour = self.db.profile.borderColor
    local backdropColor = self.db.profile.backdropColor

    if tt.NineSlice then
        if self.db.profile.style == Const.Style.SIMPLE then
            local CooltipLayout = CopyTable(NineSliceLayouts.TooltipDefaultLayout)
            CooltipLayout.Center.x = 0
            CooltipLayout.Center.x1 = 0
            CooltipLayout.Center.y = 0
            CooltipLayout.Center.y1 = 0
            NineSliceUtil.ApplyLayout(tt.NineSlice, CooltipLayout)

            ReplaceAllTexturesWithWhite(tt.NineSlice)
        end

        tt.NineSlice:SetBorderColor(borderColour.r, borderColour.g, borderColour.b, borderColour.a)
        tt.NineSlice:SetCenterColor(backdropColor.r, backdropColor.g, backdropColor.b, backdropColor.a)
    end

    self:SetStatusBarStyle()
end

local function SetStatusBarColor(tt)
    -- TODO: Set this as a toggle and make it within a higher level function
    -- where we set the bar color only if needed
    -- It's a bit weird right now with the update status bar and the set bar color
    -- Split out setting color knowing what the unit is
    -- Store unit until it changes

    -- if GameTooltipStatusBar:IsShown() then
    --     GameTooltipStatusBar:Hide()
    --     return
    -- end

    local _, unit = tt:GetUnit()
    if not unit then
        return
    end

    local class = UnitClass(unit)

    local useClassColor = Cooltip.db.profile.bar.useClassColor
    local color = {}
    if useClassColor and UnitPlayerControlled(unit) then
        color.r, color.g, color.b = GetClassColor(string.upper(class))
        color.a = 1
    else
        color = Cooltip.db.profile.bar.color
    end

    GameTooltipStatusBar:SetStatusBarColor(color.r, color.g, color.b, color.a)
end


function Cooltip:SetStatusBarStyle()
    local tt_statusBar = GameTooltipStatusBar
    local bar = Cooltip.db.profile.bar

    -- STATUS BAR TEXTURE
    GameTooltipStatusBar:SetStatusBarTexture(LSM:Fetch("statusbar", bar.texture))

    -- STATUS BAR BACKDROP
    Mixin(tt_statusBar, BackdropTemplateMixin)
    if bar.backdrop then
        local bgColour = bar.backdropColor
        tt_statusBar:SetBackdrop(Const.backdropInfo)
        tt_statusBar:SetBackdropColor(bgColour.r, bgColour.g, bgColour.b, bgColour.a)
        tt_statusBar:SetBackdropBorderColor(0.0, 0.0, 0.0, 0.0)
    else
        tt_statusBar:SetBackdrop(nil)
    end

    -- STATUS BAR BORDER
    if not tt_statusBar.BorderFrame then
        local border = CreateFrame("Frame", nil, tt_statusBar, BackdropTemplateMixin and "BackdropTemplate")
        border:SetAllPoints(tt_statusBar)
        border:SetFrameLevel(tt_statusBar:GetFrameLevel() + 1)
        border:SetBackdrop(Const.backdropInfo)
        tt_statusBar.BorderFrame = border
    end

    tt_statusBar.BorderFrame:SetBackdropColor(0, 0, 0, 0)
    local borderColor = bar.borderColor
    tt_statusBar.BorderFrame:SetBackdropBorderColor(borderColor.r, borderColor.g, borderColor.b, borderColor.a)

    if bar.border then
        tt_statusBar.BorderFrame:Show()
    else
        tt_statusBar.BorderFrame:Hide()
    end


    ---@type frame
    local parent = tt_statusBar:GetParent()

    -- STATUS BAR ANCHOR
    tt_statusBar:SetPoint("TOPLEFT", parent, "BOTTOMLEFT", 0, 0)

    -- STATUS BAR HEIGHT
    tt_statusBar:SetHeight(bar.height)
end

function Cooltip:RefreshStyle()
    for _, tt in next, {
        ItemRefTooltip,
        ItemRefShoppingTooltip1,
        ItemRefShoppingTooltip2,
        FriendsTooltip,
        EmbeddedItemTooltip,
        GameTooltip,
        WorldMapTooltip,
        ShoppingTooltip1,
        ShoppingTooltip2,
        QuickKeybindTooltip,
    } do
        self:SetStyle(tt)
    end
end

function Cooltip:SetHooks()
    hooksecurefunc("SharedTooltip_SetBackdropStyle", function(tt) self:SetStyle(tt) end)

    GameTooltipStatusBar:HookScript("OnValueChanged", function(ttStatusBar)
        SetStatusBarColor(ttStatusBar:GetParent())
    end)

    GameTooltip:HookScript("OnTooltipSetUnit", function(tt)
        -- TODO: Set unit function vs. value changed?
        SetStatusBarColor(tt)
    end)
end

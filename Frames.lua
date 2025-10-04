local CT, Const, C = unpack(select(2, ...))

---@type Cooltip
local Cooltip = LibStub("AceAddon-3.0"):GetAddon("Cooltip")

Cooltip.backdropInfo = {
    bgFile = "Interface/AddOns/Cooltip/assets/bg",
    edgeFile = "Interface/AddOns/Cooltip/assets/edge",
    tile = true,
    tileEdge = true,
    tileSize = 32,
    edgeSize = 6,
}

local bgColour = {
    r = 0.0,
    g = 0.0,
    b = 0.0,
    a = 0.55
}

---@class StyledBasicFrame : Frame
---@field title FontString
---@field titleBg Texture

---@param name string The name of the frame
---@param width number The width of the frame
---@param height number The height of the frame
---@param parent? Frame The frame to parent to
---@return StyledBasicFrame
function StyledBasicFrame(name, width, height, parent)
    parent = parent or UIParent

    local frame = CreateFrame("Frame", name, parent)
    frame:SetFrameStrata("BACKGROUND")
    frame:SetWidth(width)
    frame:SetHeight(height)

    Mixin(frame, BackdropTemplateMixin)
    frame:SetBackdrop(Cooltip.backdropInfo)
    frame:SetBackdropColor(bgColour.r, bgColour.g, bgColour.b, bgColour.a)
    frame:SetBackdropBorderColor(0.0, 0.0, 0.0, 1.0)
    frame:SetPoint("CENTER", 0, 0)

    frame.titleBg = frame:CreateTexture("titleBg", "BACKGROUND")
    frame.titleBg:SetPoint("TOPLEFT", frame, "TOPLEFT")
    frame.titleBg:SetHeight(16)
    frame.titleBg:SetWidth(width)
    frame.titleBg:SetColorTexture(bgColour.r, bgColour.g, bgColour.b, 1.0)

    frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.title:SetText("Title Text")
    frame.title:SetPoint("CENTER", frame.titleBg, "CENTER", 0, 0)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)

    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
    end)
    ---@cast frame StyledBasicFrame
    return frame
end

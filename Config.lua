local CT, Const, C = unpack(select(2, ...))

local AceGUI = LibStub("AceGUI-3.0")
local LSM = LibStub("LibSharedMedia-3.0")

---@type Cooltip
local Cooltip = LibStub("AceAddon-3.0"):GetAddon("Cooltip")

-- TODO: Learn X Embed

CT.defaultConfig = {
    profile = {
        minimap = { hide = false },
        borderColor = { r = 0, g = 0, b = 0, a = 1 },
        backdropColor = { r = 0, g = 0, b = 0, a = 0.5 },
        style = Const.Style.SIMPLE,
        bar = {
            texture = "BantoBar",
            height = 5,
            color = { r = 0, g = 1, b = 0, a = 1 },
            backdrop = false,
            backdropColor = { r = 0, g = 0, b = 0, a = 0.5 },
            border = false,
            borderColor = { r = 0, g = 0, b = 0, a = 1 },
        }
    }
}

-- TODO: Add tooltip preview to options

CT.optionsTable = {
    type = "group",
    name = "Cooltip",
    get = function(info)
        return C[info[1]][info[2]]
    end,
    set = function(info, value)
        C[info[1]][info[2]] = value
        Cooltip:RefreshStyle()
    end,
    args = {
        style = {
            order = 1,
            name = "Style",
            type = "select",
            style = "dropdown",
            values = {
                [Const.Style.SIMPLE] = "Simple",
                [Const.Style.BLIZZARD] = "Blizzard",
            },
            get = function()
                return Cooltip.db.profile.style
            end,
            set = function(_, style)
                Cooltip.db.profile.style = style
                Cooltip:RefreshStyle()
            end,
        },
        colors = {
            order = 2,
            name = "Colors",
            type = "group",
            inline = true,
            args = {
                border_color = {
                    order = 2,
                    name = "Border Color",
                    desc = "Set the color of the tooltip borders",
                    type = "color",
                    hasAlpha = true,
                    get = function()
                        local c = Cooltip.db.profile.borderColor
                        return c.r, c.g, c.b, c.a
                    end,
                    set = function(_, r, g, b, a)
                        local c = Cooltip.db.profile.borderColor
                        c.r, c.g, c.b, c.a = r, g, b, a
                        Cooltip:RefreshStyle()
                    end,
                },
                backdrop_color = {
                    order = 3,
                    name = "Backdrop Color",
                    desc = "Set the color of the tooltip backdrop",
                    type = "color",
                    hasAlpha = true,
                    get = function()
                        local c = Cooltip.db.profile.backdropColor
                        return c.r, c.g, c.b, c.a
                    end,
                    set = function(_, r, g, b, a)
                        local c = Cooltip.db.profile.backdropColor
                        c.r, c.g, c.b, c.a = r, g, b, a
                        Cooltip:RefreshStyle()
                    end,
                },
                reset_colors = {
                    order = 4,
                    name = "Reset Colors",
                    type = "execute",
                    func = function()
                        Cooltip.db:ResetProfile()
                        Cooltip:RefreshStyle()
                    end
                }
            }
        },
        bar = {
            order = 3,
            name = "Bar",
            type = "group",
            inline = true,
            args = {
                color = {
                    order = 1,
                    name = "Bar Color",
                    desc = "Set the color of the health bar",
                    type = "color",
                    hasAlpha = true,
                    get = function()
                        local c = Cooltip.db.profile.bar.color
                        return c.r, c.g, c.b, c.a
                    end,
                    set = function(_, r, g, b, a)
                        local c = Cooltip.db.profile.bar.color
                        c.r, c.g, c.b, c.a = r, g, b, a
                        Cooltip:RefreshStyle()
                    end,
                },
                useClassColor = {
                    order = 2,
                    name = "Use Class Colors",
                    type = "toggle",
                },
                height = {
                    order = 3,
                    name = "Height",
                    type = "range",
                    min = 1,
                    max = 64,
                    step = 1,
                },
                texture = {
                    order = 4,
                    name = "Texture",
                    type = "select",
                    dialogControl = 'LSM30_Statusbar',
                    values = AceGUIWidgetLSMlists['statusbar'],
                },
                backdrop = {
                    order = 5,
                    name = "Backdrop",
                    type = "toggle",
                },
                backdropColor = {
                    order = 6,
                    name = "Bar Backdrop Color",
                    desc = "Set the bar backdrop color",
                    type = "color",
                    hasAlpha = true,
                    get = function()
                        local c = Cooltip.db.profile.bar.backdropColor
                        return c.r, c.g, c.b, c.a
                    end,
                    set = function(_, r, g, b, a)
                        local c = Cooltip.db.profile.bar.backdropColor
                        c.r, c.g, c.b, c.a = r, g, b, a
                        Cooltip:RefreshStyle()
                    end,
                },
                border = {
                    order = 7,
                    name = "Border",
                    type = "toggle"
                },
                borderColor = {
                    order = 6,
                    name = "Bar Border Color",
                    desc = "Set the bar border color",
                    type = "color",
                    hasAlpha = true,
                    get = function()
                        local c = Cooltip.db.profile.bar.borderColor
                        return c.r, c.g, c.b, c.a
                    end,
                    set = function(_, r, g, b, a)
                        local c = Cooltip.db.profile.bar.borderColor
                        c.r, c.g, c.b, c.a = r, g, b, a
                        Cooltip:RefreshStyle()
                    end,
                },
            }
        }
    }
}

function C:SetupConfig()
    C = Cooltip.db.profile
    local AceConfig = LibStub("AceConfig-3.0")
    AceConfig:RegisterOptionsTable("Cooltip", CT.optionsTable)
    local ACD = LibStub("AceConfigDialog-3.0")
    self.config = ACD:AddToBlizOptions("Cooltip", "Cooltip")

    SLASH_COOLTIP1 = "/cooltip"
    SLASH_COOLTIP2 = "/ct"
    SlashCmdList["COOLTIP"] = function()
        LibStub("AceConfigDialog-3.0"):Open("Cooltip")
    end
end

local CT, Const, C = unpack(select(2, ...))

Const.ADDON_NAME = "Cooltip"

---@alias Style "SIMPLE"|"BLIZZARD"

Const.Style = {
    SIMPLE = "simple",
    BLIZZARD = "blizzard"
}

Const.backdropInfo = {
    bgFile = "Interface/AddOns/Cooltip/assets/bg",
    edgeFile = "Interface/AddOns/Cooltip/assets/white",
    tile = true,
    tileEdge = true,
    tileSize = 32,
    edgeSize = 1,
}

---@meta

---@class Cooltip : AceAddon
---@field settingsFrame AceGUIFrame
---@field db AceDBObject-3.0
---@field backdropInfo table
---@field optionsTable table
---@field config table
---@field style table
local Cooltip = {}

--- Initialize the cooltip addon
function Cooltip:OnInitialize() end

---@param tt Frame
--- Set the style on the tooltip
function Cooltip:SetStyle(tt) end

--- Updates the status bar appearance and values
function Cooltip:SetStatusBarStyle() end

--- Creates the settings frame
function Cooltip:BuildSettingsFrame() end

--- Refreshes all tooltip styles
function Cooltip:RefreshStyle() end

--- Toggles visibility of settings frame
function Cooltip:ToggleSettings() end

--- Set up required hooks
function Cooltip:SetHooks() end

function Cooltip:SetupConfig() end

local addonName, CDMPH = ...
local LDB = LibStub("LibDataBroker-1.1")
local LDBIcon = LDB and LibStub("LibDBIcon-1.0")
local LibEQOL = LibStub("LibEQOL-1.0")

----------------------------------------------------------------
-- Core Lifecycle & Event Coordination
----------------------------------------------------------------

function CDMPH.CDM:OnEnable()
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
    frame:RegisterEvent("UNIT_SPELLCAST_SENT")
    frame:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:SetScript("OnEvent", function(_, event, ...)
        if event == "PLAYER_SPECIALIZATION_CHANGED" or event == "PLAYER_ENTERING_WORLD" then
            CDMPH:RefreshTextDisplays()
            return
        end
        if CDMPH.CDM[event] then
            CDMPH.CDM[event](CDMPH.CDM, event, ...)
        end
    end)

    local updateFrame = CreateFrame("FRAME")
    updateFrame:HookScript("OnUpdate", function(self, elapsed)
        CDMPH.CDM:OnUpdate(elapsed)
    end)

    if LibEQOL then
        LibEQOL:RegisterCallback("enter", function()
            CDMPH.CDM:UpdateTextDisplays()
        end)
    end
end

function CDMPH.CDM:OnUpdate(elapsed)
    if self.searchCMD and not InCombatLockdown() then
        if self:ScanCDMBuffs() then
            self.searchCMD = false
        end

        if not self.settingsHooked then
            local cdmSettings = _G["CooldownViewerSettings"]
            if cdmSettings then
                cdmSettings:HookScript("OnHide", function()
                    CDMPH.CDM:TriggerRescan()
                end)
            end
            self.settingsHooked = true
        end
    end

    -- Update watched spells timers and cleanup
    for spellID, watchData in pairs(self.watchedSpells) do
        if watchData.targetUnit then
            watchData.timeElapsed = watchData.timeElapsed + elapsed
            if watchData.cdmFrame and not watchData.cdmFrame.auraInstanceID and watchData.timeElapsed > 1.0 then
                watchData.targetUnit = nil
            end
        end
    end

    -- Update Text Displays
    self:UpdateTextDisplays()
end

function CDMPH.CDM:GetFrame(spellID)
    if not spellID then return nil end
    local watchData = self.watchedSpells[spellID]
    if watchData then
        return watchData.cdmFrame
    end
    return nil
end

----------------------------------------------------------------
-- Initialization & LDB
----------------------------------------------------------------

function CDMPH:InitLDB()
    if LDB then
        local databroker = LDB:NewDataObject("CDMSpellHooks", {
            type = "launcher",
            label = "CDM Spell Hooks",
            icon = [[Interface\Icons\Inv_misc_questionmark]],
            OnClick = function(self, button)
                if button == "LeftButton" then
                    CDMPH.ConfigUI:Toggle()
                end
            end,
            OnTooltipShow = function(tooltip)
                tooltip:AddLine("CDM Spell Hooks", 1, 1, 1)
                tooltip:AddLine("|cFFCFCFCFLeft click|r: Show/Hide Options")
            end,
        })

        if databroker and not LDBIcon:IsRegistered("CDMSpellHooks") then
            CDMSpellHooksDB = CDMSpellHooksDB or {}
            CDMSpellHooksDB.Minimap = CDMSpellHooksDB.Minimap or {}
            LDBIcon:Register("CDMSpellHooks", databroker, CDMSpellHooksDB.Minimap)
        end
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, name)
    if name == addonName then
        CDMPH:InitLDB()
        CDMPH.CDM:OnEnable()
        CDMPH:RefreshTextDisplays()
        self:UnregisterEvent("ADDON_LOADED")
    end
end)

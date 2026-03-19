local addonName, CDMPH = ...



SLASH_CDM1 = "/cdsh"
SLASH_CDM2 = "/cdmsh"

SlashCmdList["CDM"] = function(msg)
    local cmd, arg = msg:match("^(%S*)%s*(.-)$")
    cmd = cmd:lower()

    if cmd == "debug" then
        CDMPH.DebugMode = not CDMPH.DebugMode
        CDMPH:Print("Debug Mode: " .. (CDMPH.DebugMode and "ON" or "OFF"))
    elseif cmd == "status" then
        local count = 0
        for _ in pairs(CDMPH.CDM.watchedSpells) do count = count + 1 end
        CDMPH:Print("Watched Spells: " .. count)

        local displayCount = 0
        for _ in pairs(CDMPH.CDM.textDisplays) do displayCount = displayCount + 1 end
        CDMPH:Print("Active Text Displays: " .. displayCount)

        for id, display in pairs(CDMPH.CDM.textDisplays) do
            local config = display.config
            CDMPH:Print(string.format("  [ID:%d] Spell:%s | Format:%s | Mode:%s | Active:%s",
                id, config.spellID, config.formatStr, config.mode or "dur", tostring(display.textStr:GetText() ~= "")
            ))
        end

        if CDMPH.DebugMode then
            CDMPH:Debug("Settings Hooked: " .. tostring(CDMPH.CDM.settingsHooked))
        end
    elseif cmd == "" or cmd == "config" or cmd == "ui" then
        CDMPH:Print("Toggling Config UI...")
        if CDMPH.ConfigUI and CDMPH.ConfigUI.Toggle then
            CDMPH.ConfigUI:Toggle()
            CDMPH:Print("Config UI toggled.")
        else
            CDMPH:Print("Config UI not loaded.")
        end
    elseif cmd == "reset" then
        CDMSpellHooksDB = CDMSpellHooksDB or {}
        CDMSpellHooksDB.Displays = {}
        CDMPH:RefreshTextDisplays()
        if CDMPH.ConfigUI and CDMPH.ConfigUI.RefreshList then
            CDMPH.ConfigUI:RefreshList()
        end
        CDMPH:Print("Reset complete. All displays deleted.")
    else
        CDMPH:Print("Commands: /cdsh config, /cdsh debug, /cdsh status, /cdsh reset")
    end
end

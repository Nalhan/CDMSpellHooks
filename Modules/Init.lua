local addonName, CDMPH = ...
_G["CDMSpellHooks"] = CDMPH

CDMPH.DebugMode = true

CDMPH.CDM = {
    lastSentCast = nil,
    watchedSpells = {},
    searchCMD = true,
    settingsHooked = false,
    textDisplays = {}, -- Stores created text displays
}

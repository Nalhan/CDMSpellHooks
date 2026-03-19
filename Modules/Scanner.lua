local addonName, CDMPH = ...
local CDM = CDMPH.CDM

function CDM:TriggerRescan()
    self.watchedSpells = {}
    self.searchCMD = true
end

function CDM:TryAddToWatchedSpells(cdmFrame)
    local cooldownID = cdmFrame.cooldownID or (cdmFrame.cooldownInfo and cdmFrame.cooldownInfo.cooldownID)

    if cooldownID and cooldownID > 0 then
        local info = C_CooldownViewer and C_CooldownViewer.GetCooldownViewerCooldownInfo(cooldownID)

        if info and info.spellID and info.spellID > 0 and not self.watchedSpells[info.spellID] then
            local spellInfo = C_Spell.GetSpellInfo(info.spellID)
            local texture = spellInfo and spellInfo.iconID or nil

            self.watchedSpells[info.spellID] = {
                cdmFrame = cdmFrame,
                texture = texture,
                cooldownID = cooldownID,
                cooldownInfo = info,
                targetUnit = nil,
                timeElapsed = 0
            }
            if self.searchCMD then -- Only log detailed add info during search to avoid spam
                CDMPH:Debug("Watched Spell Added: " .. info.spellID)
            end
        end
    end
end

function CDM:ScanCDMBuffs()
    local found = false
    local buffBarsFrame = _G["BuffBarCooldownViewer"]
    if buffBarsFrame then
        found = true
        CDMPH:Debug("Scanning BuffBarCooldownViewer...")
        local num = select("#", buffBarsFrame:GetChildren())
        for i = 1, num do
            local child = select(i, buffBarsFrame:GetChildren())
            if child then self:TryAddToWatchedSpells(child) end
        end
    end

    local buffIconsFrame = _G["BuffIconCooldownViewer"]
    if buffIconsFrame then
        found = true
        local num = select("#", buffIconsFrame:GetChildren())
        for i = 1, num do
            local child = select(i, buffIconsFrame:GetChildren())
            if child then self:TryAddToWatchedSpells(child) end
        end
    end
    return found
end

function CDM:UNIT_SPELLCAST_SENT(event, unit, targetName, castGUID, spellID)
    if not issecretvalue(unit) and unit == "player" then
        targetName = targetName or UnitName("player")
        self.lastSentCast = { guid = castGUID, target = targetName }
    end
end

function CDM:UNIT_SPELLCAST_SUCCEEDED(event, unit, castGUID, spellID)
    if self.lastSentCast and not issecretvalue(unit) and unit == "player" then
        if not issecretvalue(self.lastSentCast.guid) and not issecretvalue(castGUID) then
            if self.lastSentCast.guid == castGUID then
                local watchData = self.watchedSpells[spellID]

                if watchData then
                    local targetID = self:FindUnitId(self.lastSentCast.target)
                    --targetID could be nil, e.g. when casting on an NPC
                    watchData.targetUnit = targetID
                    watchData.timeElapsed = 0

                    if watchData.cooldownID > 0 then
                        watchData.cooldownInfo = C_CooldownViewer and
                            C_CooldownViewer.GetCooldownViewerCooldownInfo(watchData.cooldownID)
                    end
                end
            end
        end
    end
end

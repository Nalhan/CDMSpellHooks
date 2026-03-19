local addonName, CDMPH = ...

-- Helper to print messages consistently
function CDMPH:Print(msg)
    print("|cFF00FF00CDM:|r " .. tostring(msg))
end

function CDMPH:Debug(msg)
    if CDMPH.DebugMode then
        print("|cFFFF0000[DEBUG]|r " .. tostring(msg))
    end
end

function CDMPH.CDM:FindUnitId(unitNameToTest)
    local num = GetNumGroupMembers()

    if unitNameToTest == UnitName("player") then
        if IsInRaid() then
            for i = 1, num do
                if UnitIsUnit("raid" .. i, "player") then
                    return "raid" .. i
                end
            end
        end
        return "player"
    end

    local prefix = IsInRaid() and "raid" or "party"
    for i = 1, num do
        local unitID = prefix .. i
        if UnitExists(unitID) then
            local name, realm = UnitName(unitID)
            if realm == "" then realm = nil end
            local fullName = (realm and name .. "-" .. realm) or name
            if unitNameToTest == fullName then
                return unitID
            end
        end
    end
    return nil
end

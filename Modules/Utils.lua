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

function CDMPH:HexToRGB(hex)
    if not hex then return 1, 1, 1, 1 end
    hex = hex:gsub("#", "")
    local a, r, g, b
    if #hex == 8 then
        a = tonumber(hex:sub(1,2), 16) / 255
        r = tonumber(hex:sub(3,4), 16) / 255
        g = tonumber(hex:sub(5,6), 16) / 255
        b = tonumber(hex:sub(7,8), 16) / 255
    elseif #hex == 6 then
        a = 1
        r = tonumber(hex:sub(1,2), 16) / 255
        g = tonumber(hex:sub(3,4), 16) / 255
        b = tonumber(hex:sub(5,6), 16) / 255
    else
        return 1, 1, 1, 1
    end
    if not r or not g or not b then return 1, 1, 1, 1 end
    return r, g, b, a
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

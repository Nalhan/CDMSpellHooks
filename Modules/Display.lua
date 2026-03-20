local addonName, CDMPH = ...
local CDM = CDMPH.CDM
local LibEQOL = LibStub("LibEQOL-1.0")

local StandardTextFont = GameFontNormal:GetFont()

local function GetConfig(id)
    if CDMSpellHooksDB and CDMSpellHooksDB.Displays then
        return CDMSpellHooksDB.Displays[id]
    end
end
CDM.GetConfig = GetConfig

local function GetFontList()
    local list = CDMPH.LSM:List("font")
    local t = {}
    for i, v in ipairs(list) do
        table.insert(t, { text = v })
    end
    return t
end

local function GetWatchedSpellsList()
    local t = {}
    local list = {}
    if CDM.watchedSpells then
        for id, _ in pairs(CDM.watchedSpells) do
            table.insert(list, id)
        end
    end
    table.sort(list)

    for _, id in ipairs(list) do
        local spellInfo = C_Spell.GetSpellInfo(id)
        local name = spellInfo and spellInfo.name or ("Spell " .. id)
        local icon = spellInfo and spellInfo.iconID
        local text = name
        if icon then
            text = "|T" .. icon .. ":16:16:0:0|t " .. name
        end
        table.insert(t, { text = text, id = id })
    end
    if #t == 0 then
        table.insert(t, { text = "No Spells Found", id = 0 })
    end
    return t
end

local function GetFrameSettings(configID, config)
    local ST = LibEQOL.SettingType
    return {
        {
            kind = ST.Dropdown,
            name = "Spell",
            get = function()
                local c = GetConfig(configID)
                local currentID = c and c.spellID or 0
                local spellInfo = C_Spell.GetSpellInfo(currentID)
                local name = spellInfo and spellInfo.name or ("Spell " .. currentID)
                local icon = spellInfo and spellInfo.iconID
                if icon then
                    return "|T" .. icon .. ":16:16:0:0|t " .. name
                end
                return name
            end,
            set = function(layout, value)
                local c = GetConfig(configID)
                if c then
                    local list = GetWatchedSpellsList()
                    for _, item in ipairs(list) do
                        if item.text == value then
                            c.spellID = item.id
                            CDM:UpdateTextDisplays()
                            return
                        end
                    end
                end
            end,
            generator = function(owner, rootDescription, data)
                local list = GetWatchedSpellsList()
                for _, item in ipairs(list) do
                    rootDescription:CreateRadio(item.text, function()
                        return data.get() == item.text
                    end, function()
                        data.set(nil, item.text)
                    end)
                end
            end,
        },
        {
            kind = ST.Dropdown,
            name = "Mode",
            get = function()
                local c = GetConfig(configID)
                local mode = c and c.mode or "duration"
                if mode == "stacks" then return "Stacks" end
                if mode == "missing" then return "Missing" end
                return "Duration"
            end,
            set = function(layout, value)
                local c = GetConfig(configID)
                if c then
                    if value == "Stacks" then
                        c.mode = "stacks"
                    elseif value == "Missing" then
                        c.mode = "missing"
                    else
                        c.mode = "duration"
                    end
                    CDM:UpdateTextDisplays()
                end
            end,
            values = { { text = "Duration" }, { text = "Stacks" }, { text = "Missing" } },
        },
        {
            kind = ST.Dropdown,
            name = "Font",
            get = function()
                local c = GetConfig(configID)
                return c and c.font or StandardTextFont
            end,
            set = function(layout, value)
                local c = GetConfig(configID)
                if c then
                    c.font = value
                    CDM:UpdateTextDisplays()
                end
            end,
            values = GetFontList(),
        },
        {
            kind = ST.Slider,
            name = "Font Size",
            get = function()
                local c = GetConfig(configID)
                return c and c.fontSize or 14
            end,
            set = function(layout, value)
                local c = GetConfig(configID)
                if c then
                    c.fontSize = value
                    CDM:UpdateTextDisplays()
                end
            end,
            minValue = 8,
            maxValue = 72,
            valueStep = 1,
        },
        {
            kind = ST.Color,
            name = "Color",
            get = function()
                local c = GetConfig(configID)
                if c then return c.r or 1, c.g or 1, c.b or 1, c.a or 1 end
                return 1, 1, 1, 1
            end,
            set = function(layout, r, g, b, a)
                local c = GetConfig(configID)
                if c then
                    c.r, c.g, c.b, c.a = r, g, b, a
                    CDM:UpdateTextDisplays()
                    if CDMPH.ConfigUI and CDMPH.ConfigUI.Panel and CDMPH.ConfigUI.Panel:IsShown() and CDMPH.ConfigUI.SelectedID == configID then
                        if CDMPH.ConfigUI.RightPanel and CDMPH.ConfigUI.RightPanel.RefreshOptions then
                            CDMPH.ConfigUI.RightPanel:RefreshOptions()
                        end
                    end
                end
            end,
            hasOpacity = true,
        },
        {
            kind = ST.Dropdown,
            name = "Strata",
            get = function()
                local c = GetConfig(configID)
                return c and c.strata or "MEDIUM"
            end,
            set = function(layout, value)
                local c = GetConfig(configID)
                if c then
                    c.strata = value
                    CDM:UpdateTextDisplays()
                end
            end,
            values = {
                { text = "BACKGROUND" }, { text = "LOW" }, { text = "MEDIUM" },
                { text = "HIGH" }, { text = "DIALOG" }, { text = "FULLSCREEN" },
                { text = "FULLSCREEN_DIALOG" }, { text = "TOOLTIP" }
            },
        },
        {
            kind = ST.Dropdown,
            name = "Justification",
            get = function()
                local c = GetConfig(configID)
                return c and c.justify or "LEFT"
            end,
            set = function(layout, value)
                local c = GetConfig(configID)
                if c then
                    c.justify = value
                    CDM:UpdateTextDisplays()
                end
            end,
            values = { { text = "LEFT" }, { text = "CENTER" }, { text = "RIGHT" } },
        },
    }
end

function CDMPH:CreateTextDisplay(configID, config)
    local f = CreateFrame("Frame", nil, UIParent)
    f:SetSize(128, 32)

    if config.point and config.x and config.y then
        f:ClearAllPoints()
        f:SetPoint(config.point, UIParent, config.point, config.x, config.y)
    else
        f:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end

    f:SetFrameStrata(config.strata or "MEDIUM")

    local text = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    text:SetPoint(config.justify or "LEFT")
    text:SetJustifyH(config.justify or "LEFT")
    text:SetTextColor(config.r or 1, config.g or 1, config.b or 1, config.a or 1)
    text:SetFont(config.font or StandardTextFont, config.fontSize or 14, "OUTLINE")

    f.displayID = configID
    f.editModeName = "Text: " .. (config.name or configID)

    local function OnFrameReposition(frame, layoutName, point, x, y)
        if frame.displayID and CDMSpellHooksDB and CDMSpellHooksDB.Displays[frame.displayID] then
            local c = CDMSpellHooksDB.Displays[frame.displayID]
            c.point = point
            c.x = x
            c.y = y
        end
    end

    LibEQOL:AddFrame(f, OnFrameReposition, {
        name = "Text: " .. (config.name or configID),
    })

    LibEQOL:AddFrameSettings(f, GetFrameSettings(configID, config))

    local display = {
        frame = f,
        textStr = text,
        config = config,
        id = configID
    }

    CDM.textDisplays[configID] = display
    CDM:UpdateCurves(display)

    if CDMPH.Debug then CDMPH:Debug("Text Display Created: " .. configID) end
    return display
end

local function ShouldLoadDisplay(config)
    if not config then return false end
    if config.load_class and config.load_class ~= 0 then
        local _, _, classID = UnitClass("player")
        if classID ~= config.load_class then return false end
    end
    if config.load_spec and config.load_spec ~= 0 then
        local specIndex = GetSpecialization()
        if specIndex then
            local specID = GetSpecializationInfo(specIndex)
            if specID ~= config.load_spec then return false end
        else
            return false
        end
    end
    return true
end

function CDMPH:RefreshTextDisplays()
    if not CDMSpellHooksDB or not CDMSpellHooksDB.Displays then return end

    for id, config in pairs(CDMSpellHooksDB.Displays) do
        local display = CDM.textDisplays[id]
        if not display then
            -- CreateTextDisplay automatically inserts into CDM.textDisplays
            self:CreateTextDisplay(id, config)
        else
            display.config = config
            CDM:UpdateCurves(display)
        end
    end

    for id, display in pairs(CDM.textDisplays) do
        if not CDMSpellHooksDB.Displays[id] then
            display.frame:Hide()
            CDM.textDisplays[id] = nil
        end
    end
end

function CDM:UpdateCurves(display)
    local config = display.config

    if config.stackColorsStr and config.stackColorsStr ~= "" then
        if not display.stackCurves then
            display.stackCurves = {
                r = C_CurveUtil.CreateCurve(),
                g = C_CurveUtil.CreateCurve(),
                b = C_CurveUtil.CreateCurve(),
            }
        end
        display.stackCurves.r:ClearPoints()
        display.stackCurves.g:ClearPoints()
        display.stackCurves.b:ClearPoints()
        display.stackCurves.r:SetType(Enum.LuaCurveType.Step)
        display.stackCurves.g:SetType(Enum.LuaCurveType.Step)
        display.stackCurves.b:SetType(Enum.LuaCurveType.Step)
        
        local found = false
        for stackStr, hexStr in config.stackColorsStr:gmatch("(%d+)%s*=%s*([a-fA-F0-9]+)") do
            local stack = tonumber(stackStr)
            if stack then
                local r, g, b, a = CDMPH:HexToRGB(hexStr)
                display.stackCurves.r:AddPoint(stack, r)
                display.stackCurves.g:AddPoint(stack, g)
                display.stackCurves.b:AddPoint(stack, b)
                found = true
            end
        end
        if not found then display.stackCurves = nil end
    else
        display.stackCurves = nil
    end

    if not config.useThresholdColor then
        display.curves = nil
        return
    end

    if not display.curves then
        display.curves = {
            r = C_CurveUtil.CreateCurve(),
            g = C_CurveUtil.CreateCurve(),
            b = C_CurveUtil.CreateCurve(),
        }
    end

    local threshold = (config.thresholdPercent or 20) / 100
    local rThreshold, gThreshold, bThreshold = config.thresholdR or 1, config.thresholdG or 0, config.thresholdB or 0
    local rNormal, gNormal, bNormal = config.r or 1, config.g or 1, config.b or 1

    display.curves.r:ClearPoints()
    display.curves.g:ClearPoints()
    display.curves.b:ClearPoints()

    display.curves.r:SetType(Enum.LuaCurveType.Step)
    display.curves.r:AddPoint(threshold, rThreshold)
    display.curves.r:AddPoint(threshold + 0.0001, rNormal)
    display.curves.r:AddPoint(1.0, rNormal)

    display.curves.g:SetType(Enum.LuaCurveType.Step)
    display.curves.g:AddPoint(threshold, gThreshold)
    display.curves.g:AddPoint(threshold + 0.0001, gNormal)
    display.curves.g:AddPoint(1.0, gNormal)

    display.curves.b:SetType(Enum.LuaCurveType.Step)
    display.curves.b:AddPoint(threshold, bThreshold)
    display.curves.b:AddPoint(threshold + 0.0001, bNormal)
    display.curves.b:AddPoint(1.0, bNormal)
end

function CDM:UpdateTextDisplays()
    for id, display in pairs(self.textDisplays) do
        local config = display.config

        if not ShouldLoadDisplay(config) and not config.preview then
            display.frame:Hide()
        else
            if not display.frame:IsShown() then
                display.frame:Show()
            end

            local spellID = tonumber(config.spellID)
            local frame = self:GetFrame(spellID)
    
            local text = ""
            local inEditMode = LibEQOL:IsInEditMode()
            local colorSet = false

        if config.preview or inEditMode then
            local mode = config.mode or "duration"
            if mode == "stacks" then
                local stacks = math.floor((GetTime() % 5) + 1)
                if display.stackCurves then
                    local r = display.stackCurves.r:Evaluate(stacks)
                    local g = display.stackCurves.g:Evaluate(stacks)
                    local b = display.stackCurves.b:Evaluate(stacks)
                    display.textStr:SetTextColor(r, g, b, config.a or 1)
                    colorSet = true
                end
                text = string.format(config.formatStr or "%d", stacks)
            elseif mode == "missing" then
                text = config.formatStr or "MISSING"
            else
                local timeLeft = 10 - (GetTime() % 10)
                text = string.format(config.formatStr or "%.1f", timeLeft)
            end
        elseif config.mode == "missing" then
            local isMissing = true
            if frame then
                local auraInstanceId = frame.auraInstanceID
                if auraInstanceId and type(auraInstanceId) == "number" and auraInstanceId > 0 then
                    isMissing = false
                end
            end
            if isMissing then
                text = config.formatStr or "MISSING"
            end
        elseif frame then
            local auraInstanceId = frame.auraInstanceID
            if auraInstanceId and type(auraInstanceId) == "number" and auraInstanceId > 0 then
                local mode = config.mode or "duration"
                if mode == "stacks" then
                    local aura = C_UnitAuras.GetAuraDataByAuraInstanceID("player", auraInstanceId)
                    if aura then
                        local stacks = aura.applications or 0
                        if display.stackCurves then
                            local r = display.stackCurves.r:Evaluate(stacks)
                            local g = display.stackCurves.g:Evaluate(stacks)
                            local b = display.stackCurves.b:Evaluate(stacks)
                            display.textStr:SetTextColor(r, g, b, config.a or 1)
                            colorSet = true
                        end
                        text = string.format(config.formatStr or "%d", stacks)
                    end
                else
                    local dur = C_UnitAuras.GetAuraDuration("player", auraInstanceId) or
                        C_UnitAuras.GetAuraDuration("target", auraInstanceId)
                    if dur then
                        if config.useThresholdColor and display.curves then
                            local r = dur:EvaluateRemainingPercent(display.curves.r)
                            local g = dur:EvaluateRemainingPercent(display.curves.g)
                            local b = dur:EvaluateRemainingPercent(display.curves.b)
                            display.textStr:SetTextColor(r, g, b, config.a or 1)
                            colorSet = true
                        end
                        text = string.format(config.formatStr or "%.1f", dur:GetRemainingDuration())
                    end
                end
            end
        end

        display.textStr:SetText(text)
        local font = CDMPH.LSM:Fetch("font", config.font) or StandardTextFont
        if not colorSet then
            display.textStr:SetTextColor(config.r or 1, config.g or 1, config.b or 1, config.a or 1)
        end
        display.textStr:SetFont(font, config.fontSize or 14, "OUTLINE")
        display.textStr:ClearAllPoints()
        display.textStr:SetPoint(config.justify or "LEFT")
        display.textStr:SetJustifyH(config.justify or "LEFT")
        display.frame:SetFrameStrata(config.strata or "MEDIUM")
        end
    end
end

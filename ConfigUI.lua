local _, CDMPH = ...
local DF = _G["DetailsFramework"]

CDMPH.ConfigUI = {}

function CDMPH.ConfigUI:Toggle()
    if not CDMPH.ConfigUI.Panel then
        CDMPH.ConfigUI:CreatePanel()
        return -- CreatePanel shows it
    end

    if CDMPH.ConfigUI.Panel:IsShown() then
        CDMPH.ConfigUI.Panel:Hide()
    else
        CDMPH.ConfigUI.Panel:Show()
        CDMPH.ConfigUI:RefreshList()
        if CDMPH.ConfigUI.SelectedID and CDMPH.ConfigUI.RightPanel and CDMPH.ConfigUI.RightPanel.RefreshOptions then
            CDMPH.ConfigUI.RightPanel:RefreshOptions()
        end
    end
end

-- Templates
local options_text_template = DF:GetTemplate("font", "OPTIONS_FONT_TEMPLATE")
local options_dropdown_template = DF:GetTemplate("dropdown", "OPTIONS_DROPDOWN_TEMPLATE")
local options_switch_template = DF:GetTemplate("switch", "OPTIONS_CHECKBOX_TEMPLATE")
local options_slider_template = DF:GetTemplate("slider", "OPTIONS_SLIDER_TEMPLATE")
local options_button_template = DF:GetTemplate("button", "OPTIONS_BUTTON_TEMPLATE")

local function GetSelectedConfig()
    if CDMPH.ConfigUI.SelectedID and CDMSpellHooksDB and CDMSpellHooksDB.Displays then
        return CDMSpellHooksDB.Displays[CDMPH.ConfigUI.SelectedID]
    end
    return nil
end

local function SafeUpdate()
    CDMPH:RefreshTextDisplays()
    if CDMPH.ConfigUI.ScrollBox then
        CDMPH.ConfigUI.ScrollBox:Refresh()
    end
end

function CDMPH.ConfigUI:CreatePanel()
    local f = DF:CreateSimplePanel(UIParent, 800, 600, "CDM Spell Hooks", "CDMSpellHooksConfigFrame")
    f:SetPoint("CENTER")
    f:SetFrameStrata("HIGH")
    DF:ApplyStandardBackdrop(f)

    CDMPH.ConfigUI.Panel = f

    -- Main Layout
    local leftPanel = CreateFrame("Frame", "CDMLeftPanel", f, "BackdropTemplate")
    leftPanel:SetSize(250, 520)
    leftPanel:SetPoint("TOPLEFT", f, "TOPLEFT", 10, -30)
    DF:ApplyStandardBackdrop(leftPanel)

    local rightPanel = CreateFrame("Frame", "CDMRightPanel", f, "BackdropTemplate")
    rightPanel:SetSize(520, 520)
    rightPanel:SetPoint("TOPLEFT", leftPanel, "TOPRIGHT", 10, 0)
    DF:ApplyStandardBackdrop(rightPanel)
    CDMPH.ConfigUI.RightPanel = rightPanel

    ---------------------------------------------------------------------------
    -- Left Panel: Display List (ScrollBox)
    ---------------------------------------------------------------------------
    local function RefreshDisplays(self, data, offset, totalLines)
        for i = 1, totalLines do
            local index = i + offset
            local display = data[index]
            if display then
                local line = self:GetLine(i)
                if not line then break end

                line:Show()
                line:SetSize(self:GetWidth(), 20)

                line.data = display
                line.name:SetText(display.name or ("Display " .. display.id))

                if CDMPH.ConfigUI.SelectedID == display.id then
                    line:SetBackdropColor(1, 1, 0, 0.2)
                else
                    line:SetBackdropColor(0, 0, 0, 0)
                end

                line:SetScript("OnClick", function()
                    CDMPH.ConfigUI:SelectDisplay(display.id)
                    self:Refresh()
                end)
            end
        end
    end

    local function CreateLine(self, index)
        local line = CreateFrame("Button", "$parentLine" .. index, self, "BackdropTemplate")
        line:SetSize(self:GetWidth(), 20)
        line.name = line:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        line.name:SetPoint("LEFT", line, "LEFT", 5, 0)
        line:SetPoint("TOPLEFT", self, "TOPLEFT", 0, -((index - 1) * 20))
        line:Show()
        DF:ApplyStandardBackdrop(line)
        line:SetBackdropColor(0, 0, 0, 0)
        line:SetBackdropBorderColor(0, 0, 0, 0)
        return line
    end

    local lineAmount = 23
    local lineHeight = 20
    CDMPH.ConfigUI.ScrollBox = DF:CreateScrollBox(leftPanel, "CDMDisplayScroll", RefreshDisplays, {}, 230, 480,
        lineAmount, lineHeight)
    for i = 1, lineAmount do
        CDMPH.ConfigUI.ScrollBox:CreateLine(CreateLine)
    end
    CDMPH.ConfigUI.ScrollBox:SetPoint("TOPLEFT", leftPanel, "TOPLEFT", 10, -10)
    DF:ReskinSlider(CDMPH.ConfigUI.ScrollBox)

    local createBtn = DF:CreateButton(leftPanel, function()
        CDMPH.ConfigUI:CreateNewDisplay()
    end, 120, 20, "Create New Display")
    createBtn:SetPoint("BOTTOM", leftPanel, "BOTTOM", 0, 10)

    ---------------------------------------------------------------------------
    -- Right Panel: Settings (BuildMenu)
    ---------------------------------------------------------------------------

    local fontlist = CDMPH.LSM:List("font")
    local function GetFontIndex(fontName)
        for i, v in ipairs(fontlist) do
            if v == fontName then return i end
        end
        return 1
    end

    local options = {
        {
            type = "label",
            get = function() return "Display Settings" end,
            text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE"),
        },
        {
            type = "switch",
            get = function()
                local c = GetSelectedConfig()
                return c and c.preview or false
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then
                    c.preview = value; SafeUpdate()
                end
            end,
            name = "Preview Mode",
            desc = "Shows dummy data to help with positioning and styling.",
        },
        {
            type = "textentry",
            get = function()
                local c = GetSelectedConfig()
                return c and c.name or ""
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then
                    c.name = value; SafeUpdate()
                end
            end,
            name = "Display Name",
            desc = "Name of this display configuration.",
        },
        {
            type = "select",
            get = function()
                local c = GetSelectedConfig()
                local dtype = c and c.displayType or "text"
                if dtype == "icon" then return 2
                elseif dtype == "progress" then return 3
                else return 1 end
            end,
            values = function()
                return {
                    {
                        label = "Text",
                        value = 1,
                        onclick = function()
                            local c = GetSelectedConfig()
                            if c then c.displayType = "text"; SafeUpdate() end
                        end
                    },
                    {
                        label = "Icon",
                        value = 2,
                        onclick = function()
                            local c = GetSelectedConfig()
                            if c then c.displayType = "icon"; SafeUpdate() end
                        end
                    },
                    {
                        label = "Progress Bar",
                        value = 3,
                        onclick = function()
                            local c = GetSelectedConfig()
                            if c then c.displayType = "progress"; SafeUpdate() end
                        end
                    }
                }
            end,
            name = "Display Type",
            desc = "The type of widget to render.",
        },
        {
            type = "range",
            get = function()
                local c = GetSelectedConfig()
                return c and c.width or 64
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then c.width = value; SafeUpdate() end
            end,
            min = 8,
            max = 512,
            step = 1,
            name = "Width",
            desc = "Width of the display block.",
        },
        {
            type = "range",
            get = function()
                local c = GetSelectedConfig()
                return c and c.height or 64
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then c.height = value; SafeUpdate() end
            end,
            min = 8,
            max = 512,
            step = 1,
            name = "Height",
            desc = "Height of the display block.",
        },
        {
            type = "select",
            get = function()
                local c = GetSelectedConfig()
                if not c then return 1 end

                local currentID = tonumber(c.spellID) or 0
                if currentID == 0 then return 1 end -- "None"

                local list = { 0 }                  -- Start with "None"
                local watched = {}
                if CDMPH.CDM and CDMPH.CDM.watchedSpells then
                    for id, _ in pairs(CDMPH.CDM.watchedSpells) do
                        table.insert(watched, id)
                    end
                    table.sort(watched)
                end

                for _, id in ipairs(watched) do
                    table.insert(list, id)
                end

                -- If currentID is not in list (arbitrary ID), we'll append it at the end for the 'get' to work
                local found = false
                for i, id in ipairs(list) do
                    if id == currentID then
                        return i
                    end
                end

                table.insert(list, currentID)
                return #list
            end,
            values = function()
                local t = {}
                local list = { 0 } -- "None"
                local watched = {}
                if CDMPH.CDM and CDMPH.CDM.watchedSpells then
                    for id, _ in pairs(CDMPH.CDM.watchedSpells) do
                        table.insert(watched, id)
                    end
                    table.sort(watched)
                end

                for _, id in ipairs(watched) do
                    table.insert(list, id)
                end

                -- Add current spell if it's not in the list
                local c = GetSelectedConfig()
                local currentID = c and tonumber(c.spellID) or 0
                if currentID ~= 0 then
                    local found = false
                    for _, id in ipairs(list) do
                        if id == currentID then
                            found = true
                            break
                        end
                    end
                    if not found then
                        table.insert(list, currentID)
                    end
                end

                for i, id in ipairs(list) do
                    if id == 0 then
                        table.insert(t, {
                            label = "None",
                            value = i,
                            onclick = function()
                                local c = GetSelectedConfig()
                                if c then
                                    c.spellID = 0; SafeUpdate()
                                end
                            end
                        })
                    else
                        local spellInfo = C_Spell.GetSpellInfo(id)
                        local name = spellInfo and spellInfo.name or ("Spell " .. id)
                        local icon = spellInfo and spellInfo.iconID
                        local isWatched = CDMPH.CDM and CDMPH.CDM.watchedSpells and CDMPH.CDM.watchedSpells[id]

                        local label = name
                        if not isWatched then
                            label = "|cff808080" .. label .. " (ID: " .. id .. ")|r"
                        end

                        table.insert(t, {
                            label = label,
                            value = i,
                            icon = icon,
                            onclick = function()
                                local c = GetSelectedConfig()
                                if c then
                                    c.spellID = id; SafeUpdate()
                                end
                            end
                        })
                    end
                end
                return t
            end,
            hooks = {
                OnOptionSelected = function(self, fixedValue, value)
                    -- We've already handled this in onclick, but for robustness:
                    -- Re-fetching the list here to match index to ID
                    local list = { 0 }
                    local watched = {}
                    if CDMPH.CDM and CDMPH.CDM.watchedSpells then
                        for id, _ in pairs(CDMPH.CDM.watchedSpells) do
                            table.insert(watched, id)
                        end
                        table.sort(watched)
                    end
                    for _, id in ipairs(watched) do table.insert(list, id) end

                    local c = GetSelectedConfig()
                    local currentID = c and tonumber(c.spellID) or 0
                    if currentID ~= 0 then
                        local found = false
                        for _, id in ipairs(list) do
                            if id == currentID then
                                found = true; break
                            end
                        end
                        if not found then table.insert(list, currentID) end
                    end

                    local selectedSpellID = list[value]
                    if c and selectedSpellID ~= nil then
                        c.spellID = selectedSpellID
                        SafeUpdate()
                    end
                end
            },
            name = "Spell",
            desc = "Select a spell from the watched list.",
        },
        {
            type = "select",
            get = function()
                local c = GetSelectedConfig()
                if not c then return 1 end
                if c.mode == "stacks" then return 2 end
                if c.mode == "missing" then return 3 end
                return 1
            end,
            values = function()
                return {
                    {
                        label = "Duration",
                        value = 1,
                        onclick = function(self, fixedValue, value)
                            local c = GetSelectedConfig()
                            if c then
                                c.mode = "duration"; SafeUpdate()
                            end
                        end
                    },
                    {
                        label = "Stacks",
                        value = 2,
                        onclick = function(self, fixedValue, value)
                            local c = GetSelectedConfig()
                            if c then
                                c.mode = "stacks"; SafeUpdate()
                            end
                        end
                    },
                    {
                        label = "Missing",
                        value = 3,
                        onclick = function(self, fixedValue, value)
                            local c = GetSelectedConfig()
                            if c then
                                c.mode = "missing"; SafeUpdate()
                            end
                        end
                    },
                }
            end,
            hooks = {
                OnOptionSelected = function(self, fixedValue, value)
                    local c = GetSelectedConfig()
                    if c then
                        if value == 2 then
                            c.mode = "stacks"
                        elseif value == 3 then
                            c.mode = "missing"
                        else
                            c.mode = "duration"
                        end
                        SafeUpdate()
                    end
                end
            },
            name = "Display Mode",
            desc = "Choose between tracking duration or stack count.",
        },
        {
            type = "select",
            get = function()
                local c = GetSelectedConfig()
                local just = c and c.justify or "LEFT"
                if just == "LEFT" then
                    return 1
                elseif just == "CENTER" then
                    return 2
                elseif just == "RIGHT" then
                    return 3
                end
                return 1
            end,
            values = function()
                local levels = { "LEFT", "CENTER", "RIGHT" }
                local t = {}
                for i, v in ipairs(levels) do
                    table.insert(t, {
                        label = v,
                        value = i,
                        onclick = function(self, fixedValue, value)
                            local c = GetSelectedConfig()
                            if c then
                                c.justify = levels[value]; SafeUpdate()
                            end
                        end
                    })
                end
                return t
            end,
            name = "Justification",
            desc = "Choose text horizontal alignment.",
        },
        {
            type = "textentry",
            get = function()
                local c = GetSelectedConfig()
                return c and c.formatStr or "%.1f"
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then
                    c.formatStr = value; SafeUpdate()
                end
            end,
            name = "Format String",
            desc = "Lua format string (e.g., %.1f for 1 decimal place).",
        },
        {
            type = "space",
        },
        {
            type = "label",
            get = function() return "Appearance" end,
            text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE"),
        },
        {
            type = "select", -- Font Dropdown
            get = function()
                local c = GetSelectedConfig()
                return c and GetFontIndex(c.font) or 1
            end,
            values = function()
                local t = {}
                for i, font in ipairs(fontlist) do
                    table.insert(t, {
                        label = font,
                        value = i,
                        onclick = function(self, fixedValue, value)
                            local c = GetSelectedConfig()
                            if c then
                                c.font = fontlist[value]; SafeUpdate()
                            end
                        end
                    })
                end
                return t
            end,
            hooks = {
                OnOptionSelected = function(self, fixedValue, value)
                    local c = GetSelectedConfig()
                    if c then
                        c.font = fontlist[value]
                        SafeUpdate()
                    end
                end
            },
            name = "Font",
        },
        {
            type = "range", -- Font Size
            get = function()
                local c = GetSelectedConfig()
                return c and c.fontSize or 14
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then
                    c.fontSize = value; SafeUpdate()
                end
            end,
            min = 8,
            max = 72,
            step = 1,
            name = "Font Size",
        },
        {
            type = "color",
            get = function()
                local c = GetSelectedConfig()
                if c then
                    return { c.r or 1, c.g or 1, c.b or 1, c.a or 1 }
                else
                    return { 1, 1, 1, 1 }
                end
            end,
            set = function(self, r, g, b, a)
                local c = GetSelectedConfig()
                if c then
                    c.r, c.g, c.b, c.a = r, g, b, a
                    SafeUpdate()
                end
            end,
            name = "Font Color",
        },
        {
            type = "switch",
            get = function()
                local c = GetSelectedConfig()
                return c and c.useThresholdColor or false
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then
                    c.useThresholdColor = value; SafeUpdate()
                end
            end,
            name = "Use Threshold Color",
            desc = "Change text color when duration falls below a certain percentage.",
        },
        {
            type = "range",
            get = function()
                local c = GetSelectedConfig()
                return c and c.thresholdPercent or 20
            end,
            set = function(self, fixedValue, value)
                local c = GetSelectedConfig()
                if c then
                    c.thresholdPercent = value; SafeUpdate()
                end
            end,
            min = 0,
            max = 100,
            step = 1,
            name = "Threshold Percentage",
            desc = "Percentage of duration remaining to trigger color change.",
        },
        {
            type = "color",
            get = function()
                local c = GetSelectedConfig()
                if c then
                    return { c.thresholdR or 1, c.thresholdG or 0, c.thresholdB or 0, c.thresholdA or 1 }
                else
                    return { 1, 0, 0, 1 }
                end
            end,
            set = function(self, r, g, b, a)
                local c = GetSelectedConfig()
                if c then
                    c.thresholdR, c.thresholdG, c.thresholdB, c.thresholdA = r, g, b, a
                    SafeUpdate()
                end
            end,
            name = "Threshold Color",
        },
        {
            type = "select",
            get = function()
                local c = GetSelectedConfig()
                local strata = c and c.strata or "MEDIUM"
                for i, v in ipairs({ "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP" }) do
                    if v == strata then return i end
                end
                return 3 -- MEDIUM
            end,
            values = function()
                local t = {}
                local levels = { "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG",
                    "TOOLTIP" }
                for i, v in ipairs(levels) do
                    table.insert(t, {
                        label = v,
                        value = i,
                        onclick = function(self, fixedValue, value)
                            local c = GetSelectedConfig()
                            if c then
                                c.strata = levels[value]; SafeUpdate()
                            end
                        end
                    })
                end
                return t
            end,
            name = "Frame Strata",
            desc = "Choose which layer the text is rendered on.",
        },
        {
            type = "space",
        },
        {
            type = "label",
            get = function() return "Load Options" end,
            text_template = DF:GetTemplate("font", "ORANGE_FONT_TEMPLATE"),
        },
        {
            type = "select",
            get = function()
                local c = GetSelectedConfig()
                local classID = c and c.load_class or 0

                local t = { { label = "Any Class", value = 0 } }
                for i = 1, GetNumClasses() do
                    local name, _, id = GetClassInfo(i)
                    table.insert(t, { label = name, value = id })
                end
                table.sort(t, function(a, b)
                    if a.value == 0 then return true end
                    if b.value == 0 then return false end
                    return a.label < b.label
                end)

                for i, v in ipairs(t) do
                    if v.value == classID then return i end
                end
                return 1
            end,
            values = function()
                local t = { { label = "Any Class", value = 0 } }
                for i = 1, GetNumClasses() do
                    local name, _, classID = GetClassInfo(i)
                    table.insert(t, { label = name, value = classID })
                end
                table.sort(t, function(a, b)
                    if a.value == 0 then return true end
                    if b.value == 0 then return false end
                    return a.label < b.label
                end)

                local values = {}
                for i, v in ipairs(t) do
                    table.insert(values, {
                        label = v.label,
                        value = i,
                        onclick = function()
                            local c = GetSelectedConfig()
                            if c then
                                c.load_class = v.value
                                c.load_spec = 0
                                SafeUpdate()
                                if CDMPH.ConfigUI.RightPanel and CDMPH.ConfigUI.RightPanel.RefreshOptions then
                                    CDMPH.ConfigUI.RightPanel:RefreshOptions()
                                end
                            end
                        end
                    })
                end
                return values
            end,
            name = "Class",
            desc = "Only load this display when playing this class.",
        },
        {
            type = "select",
            get = function()
                local c = GetSelectedConfig()
                local specID = c and c.load_spec or 0
                local classID = c and c.load_class or 0
                if classID == 0 then return 1 end

                local specList = { 0 }
                local numSpecs = C_SpecializationInfo.GetNumSpecializationsForClassID(classID)
                for i = 1, numSpecs do
                    local id = GetSpecializationInfoForClassID(classID, i)
                    table.insert(specList, id)
                end
                for i, id in ipairs(specList) do
                    if id == specID then return i end
                end
                return 1
            end,
            values = function()
                local c = GetSelectedConfig()
                local classID = c and c.load_class or 0
                if classID == 0 then
                    return { { label = "N/A (Any Class)", value = 0 } }
                end

                local t = { { label = "Any Spec", value = 0 } }
                local numSpecs = C_SpecializationInfo.GetNumSpecializationsForClassID(classID)
                for i = 1, numSpecs do
                    local id, name = GetSpecializationInfoForClassID(classID, i)
                    table.insert(t, { label = name, value = id })
                end

                local values = {}
                for i, v in ipairs(t) do
                    table.insert(values, {
                        label = v.label,
                        value = i,
                        onclick = function()
                            local c = GetSelectedConfig()
                            if c then
                                c.load_spec = v.value
                                SafeUpdate()
                            end
                        end
                    })
                end
                return values
            end,
            name = "Spec",
            desc = "Only load this display when playing this spec.",
        },
        {
            type = "space",
        },
        {
            type = "button",
            name = "Delete Display",
            func = function()
                local id = CDMPH.ConfigUI.SelectedID
                if id and CDMSpellHooksDB.Displays[id] then
                    CDMSpellHooksDB.Displays[id] = nil
                    CDMPH.ConfigUI.SelectedID = nil -- Clear it so RefreshList can auto-select
                    CDMPH:RefreshTextDisplays()
                    CDMPH.ConfigUI:RefreshList()
                end
            end,
        }
    }

    DF:BuildMenu(rightPanel, options, 15, -10, 500, true, options_text_template, options_dropdown_template,
        options_switch_template, true, options_slider_template, options_button_template)

    CDMPH.ConfigUI:RefreshList()
end

function CDMPH.ConfigUI:RefreshList()
    local data = {}
    if CDMSpellHooksDB and CDMSpellHooksDB.Displays then
        for id, info in pairs(CDMSpellHooksDB.Displays) do
            info.id = id
            table.insert(data, info)
        end
    end
    table.sort(data, function(a, b)
        local nameA = a.name or ""
        local nameB = b.name or ""
        return tostring(nameA) < tostring(nameB)
    end)

    if CDMPH.ConfigUI.ScrollBox then
        CDMPH.ConfigUI.ScrollBox:SetData(data)
        CDMPH.ConfigUI.ScrollBox:Refresh()

        -- Auto select first if nothing selected
        if not self.SelectedID and #data > 0 then
            self:SelectDisplay(data[1].id)
            CDMPH.ConfigUI.ScrollBox:Refresh()
        end
    end
end

function CDMPH.ConfigUI:CreateNewDisplay()
    CDMSpellHooksDB = CDMSpellHooksDB or {}
    CDMSpellHooksDB.Displays = CDMSpellHooksDB.Displays or {}

    local newID = 1
    while CDMSpellHooksDB.Displays[newID] do newID = newID + 1 end

    CDMSpellHooksDB.Displays[newID] = {
        name = "Text" .. newID,
        spellID = 0,
        x = 0,
        y = 0,
        font = "Expressway",
        fontSize = 14,
        r = 1,
        g = 1,
        b = 1,
        a = 1,
        formatStr = "%.1f",
        mode = "duration",
        strata = "MEDIUM",
        load_class = 0,
        load_spec = 0,
        useThresholdColor = false,
        thresholdPercent = 20,
        thresholdR = 1,
        thresholdG = 0,
        thresholdB = 0,
        thresholdA = 1,
    }

    CDMPH:RefreshTextDisplays()
    self:RefreshList()
    self:SelectDisplay(newID)
end

function CDMPH.ConfigUI:SelectDisplay(id)
    self.SelectedID = id
    if self.RightPanel and self.RightPanel.RefreshOptions then
        self.RightPanel:RefreshOptions()
    end
end

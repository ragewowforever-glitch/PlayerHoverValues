-- Health and power can be "secret" in combat: they may be formatted and
-- displayed, but never compared or calculated with. Percentages therefore
-- come from the client's own percent functions.
local HOVER_INTERVAL = 0.05

local groups = {} -- one per unit frame: { frame, unit, hovering, bars }

local function GroupUnit(group)
    return group.frame.unit or group.unit
end

local function HideSideTexts(entry)
    if entry.left then entry.left:Hide() end
    if entry.right then entry.right:Hide() end
end

local function AnyTextShown(entry)
    return entry.center:IsShown()
        or (entry.left and entry.left:IsShown())
        or (entry.right and entry.right:IsShown())
end

local function Update(group, entry)
    local bar, center = entry.bar, entry.center
    if bar.isZero then return end -- Blizzard is showing its own text, e.g. "Dead"

    local unit = GroupUnit(group)
    if not UnitExists(unit) then return end
    -- Other frames have a separate "Dead" text on the health bar.
    if group.unit ~= "player" and not entry.isPower and UnitIsDeadOrGhost(unit) then return end

    local value, maxValue, powerType
    if entry.isPower then
        powerType = UnitPowerType(unit)
        value, maxValue = UnitPower(unit, powerType), UnitPowerMax(unit, powerType)
    else
        value, maxValue = UnitHealth(unit), UnitHealthMax(unit)
    end

    -- Many enemies have no resource at all. A secret maximum can't be checked,
    -- so in that case follow whether Blizzard chose to show a text.
    if issecretvalue(maxValue) then
        if group.unit ~= "player" and not AnyTextShown(entry) then return end
    elseif maxValue <= 0 then
        HideSideTexts(entry)
        center:Hide()
        return
    end

    if group.hovering then
        -- Boss health is too long for the bar when written out in full.
        local Format = group.unit == "player" and BreakUpLargeNumbers or AbbreviateLargeNumbers
        center:SetFormattedText("%s / %s", Format(value), Format(maxValue))
    elseif entry.isPower then
        center:SetFormattedText("%.0f%%", UnitPowerPercent(unit, powerType, false, CurveConstants.ScaleTo100))
    else
        center:SetFormattedText("%.0f%%", UnitHealthPercent(unit, true, CurveConstants.ScaleTo100))
    end

    -- In "Both" mode Blizzard fills the side texts instead of the center one.
    HideSideTexts(entry)
    center:Show()
end

local function UpdateGroup(group)
    for _, entry in ipairs(group.bars) do Update(group, entry) end
end

local function UpdateAll()
    for _, group in pairs(groups) do UpdateGroup(group) end
end

local function AddBar(group, bar, center, left, right, isPower)
    if not (bar and center and bar.UpdateTextStringWithValues) then return end
    local entry = { bar = bar, center = center, left = left, right = right, isPower = isPower }
    group.bars[#group.bars + 1] = entry
    hooksecurefunc(bar, "UpdateTextStringWithValues", function() Update(group, entry) end)
end

local function AddGroup(unit, frame)
    if not frame or groups[unit] then return end
    local group = { frame = frame, unit = unit, hovering = false, bars = {} }
    groups[unit] = group
    return group
end

local function AddPlayer()
    local group = AddGroup("player", PlayerFrame)
    if not group then return end
    local health, power = PlayerFrame_GetHealthBarContainer(), PlayerFrame_GetManaBar()
    AddBar(group, health.HealthBar, health.HealthBarText, health.LeftText, health.RightText, false)
    AddBar(group, power, power.ManaBarText, power.LeftText, power.RightText, true)
end

local function AddTarget(unit, frame)
    local group = AddGroup(unit, frame)
    if not group then return end
    local main = frame.TargetFrameContent.TargetFrameContentMain
    local health, power = main.HealthBarsContainer, main.ManaBar
    AddBar(group, health.HealthBar, health.HealthBarText, health.LeftText, health.RightText, false)
    AddBar(group, power, power.ManaBarText, power.LeftText, power.RightText, true)
end

local function AddPet()
    local group = AddGroup("pet", PetFrame)
    if not group then return end
    AddBar(group, PetFrame.healthbar, PetFrameHealthBarText, PetFrameHealthBarTextLeft, PetFrameHealthBarTextRight, false)
    AddBar(group, PetFrame.manabar, PetFrameManaBarText, PetFrameManaBarTextLeft, PetFrameManaBarTextRight, true)
end

local function AddParty()
    if not PartyFrame then return end
    for i = 1, 4 do
        local member = PartyFrame["MemberFrame" .. i]
        local group = AddGroup("party" .. i, member)
        if group then
            local health, power = member.HealthBarContainer, member.ManaBar
            if health then
                AddBar(group, health.HealthBar, health.CenterText, health.LeftText, health.RightText, false)
            end
            if power then
                AddBar(group, power, power.CenterText or power.TextString, power.LeftText, power.RightText, true)
            end
        end
    end
end

-- Polled because the bars sit on top of the unit frames and take their mouse
-- events, which would make OnEnter/OnLeave flicker.
local elapsed = 0
local function CheckHover(_, delta)
    elapsed = elapsed + delta
    if elapsed < HOVER_INTERVAL then return end
    elapsed = 0
    for _, group in pairs(groups) do
        local over = group.frame:IsVisible() and group.frame:IsMouseOver() or false
        if over ~= group.hovering then
            group.hovering = over
            UpdateGroup(group)
        end
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_TARGET_CHANGED")
events:RegisterEvent("PLAYER_FOCUS_CHANGED")
events:RegisterEvent("UNIT_PET")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        AddPlayer()
        AddTarget("target", TargetFrame)
        AddTarget("focus", FocusFrame)
        AddPet()
        self:SetScript("OnUpdate", CheckHover)
    end
    AddParty()
    -- Next frame, once Blizzard's own handlers have updated the unit frames.
    C_Timer.After(0, UpdateAll)
end)

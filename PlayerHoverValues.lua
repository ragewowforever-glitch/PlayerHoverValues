-- Health and power can be "secret" in combat: they may be formatted and
-- displayed, but never compared or calculated with. Percentages therefore
-- come from the client's own percent functions.
local HOVER_INTERVAL = 0.05

local bars = {}
local hovering = false

local function Update(entry)
    local bar, center = entry.bar, entry.center
    if bar.isZero then return end -- Blizzard is showing its own text, e.g. "Dead"

    local unit = PlayerFrame.unit or "player"
    if hovering then
        local value, maxValue
        if entry.isPower then
            local powerType = UnitPowerType(unit)
            value, maxValue = UnitPower(unit, powerType), UnitPowerMax(unit, powerType)
        else
            value, maxValue = UnitHealth(unit), UnitHealthMax(unit)
        end
        center:SetFormattedText("%s / %s", BreakUpLargeNumbers(value), BreakUpLargeNumbers(maxValue))
    else
        local percent
        if entry.isPower then
            percent = UnitPowerPercent(unit, UnitPowerType(unit), false, CurveConstants.ScaleTo100)
        else
            percent = UnitHealthPercent(unit, true, CurveConstants.ScaleTo100)
        end
        center:SetFormattedText("%.0f%%", percent)
    end

    -- In "Both" mode Blizzard fills the side texts instead of the center one.
    if entry.left then entry.left:Hide() end
    if entry.right then entry.right:Hide() end
    center:Show()
end

local function UpdateAll()
    for _, entry in ipairs(bars) do Update(entry) end
end

local function AddBar(bar, center, left, right, isPower)
    local entry = { bar = bar, center = center, left = left, right = right, isPower = isPower }
    bars[#bars + 1] = entry
    hooksecurefunc(bar, "UpdateTextStringWithValues", function() Update(entry) end)
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_LOGIN" then
        local health = PlayerFrame_GetHealthBarContainer()
        local power = PlayerFrame_GetManaBar()
        AddBar(health.HealthBar, health.HealthBarText, health.LeftText, health.RightText, false)
        AddBar(power, power.ManaBarText, power.LeftText, power.RightText, true)

        -- Polled because the bars sit on top of the player frame and take its
        -- mouse events, which would make OnEnter/OnLeave flicker.
        local elapsed = 0
        self:SetScript("OnUpdate", function(_, delta)
            elapsed = elapsed + delta
            if elapsed < HOVER_INTERVAL then return end
            elapsed = 0
            local over = PlayerFrame:IsVisible() and PlayerFrame:IsMouseOver() or false
            if over ~= hovering then
                hovering = over
                UpdateAll()
            end
        end)
    end
    UpdateAll()
end)

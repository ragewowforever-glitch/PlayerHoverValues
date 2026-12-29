-- Offline test with mocked unit frames. Run from the repo root: luajit tests/run.lua
local function fs()
    return { v = false, SetFormattedText = function(s, f, ...) s.t = f:format(...) end,
        Show = function(s) s.v = true end, Hide = function(s) s.v = false end, IsShown = function(s) return s.v end }
end
local mouse
local function unitFrame(f)
    f.IsVisible = function() return true end
    f.IsMouseOver = function() return mouse == f end
    return f
end
local function bar(t) t = t or {}; t.UpdateTextStringWithValues = function() end; return t end
local function health(key) return { HealthBar = bar(), [key] = fs(), LeftText = fs(), RightText = fs() } end
local function power(key) return bar({ [key] = fs(), LeftText = fs(), RightText = fs() }) end
local function target(unit)
    return unitFrame({ unit = unit, TargetFrameContent = { TargetFrameContentMain = {
        HealthBarsContainer = health("HealthBarText"), ManaBar = power("ManaBarText") } } })
end

PlayerFrame = unitFrame({ unit = "player" })
local pHealth, pPower = health("HealthBarText"), power("ManaBarText")
function PlayerFrame_GetHealthBarContainer() return pHealth end
function PlayerFrame_GetManaBar() return pPower end
TargetFrame, FocusFrame = target("target"), target("focus")
PetFrame = unitFrame({ unit = "pet", healthbar = bar(), manabar = bar() })
for _, k in ipairs({ "Health", "Mana" }) do
    for _, side in ipairs({ "", "Left", "Right" }) do _G["PetFrame" .. k .. "BarText" .. side] = fs() end
end
PartyFrame = { MemberFrame1 = unitFrame({ unit = "party1", HealthBarContainer = health("CenterText"), ManaBar = power("CenterText") }) }

local units = {
    player = { hp = 1500, max = 2000, pow = 45, pmax = 100 },
    target = { hp = 300, max = 1000, pow = 0, pmax = 0 },
    pet = { hp = 50, max = 100, pow = 80, pmax = 100 },
    party1 = { hp = 900, max = 1000, pow = 10, pmax = 100 },
}
local secret = {}
function issecretvalue(v) return secret[v] or false end
function UnitExists(u) return units[u] ~= nil end
function UnitIsDeadOrGhost(u) return units[u].hp == 0 end
function UnitHealth(u) return units[u].hp end
function UnitHealthMax(u) return units[u].max end
function UnitPower(u) return units[u].pow end
function UnitPowerMax(u) return units[u].pmax end
function UnitPowerType() return 1 end
CurveConstants = { ScaleTo100 = 1 }
function UnitHealthPercent(u) return units[u].hp / units[u].max * 100 end
function UnitPowerPercent(u) return units[u].pow / units[u].pmax * 100 end
function BreakUpLargeNumbers(v) return tostring(v) end
function AbbreviateLargeNumbers(v) return v >= 10000 and math.floor(v / 1000) .. "K" or tostring(v) end
function hooksecurefunc(t, k, f) local o = t[k]; t[k] = function(...) o(...) f(...) end end
C_Timer = { After = function(_, f) f() end }
local scripts = {}
local events = { RegisterEvent = function() end, SetScript = function(_, k, f) scripts[k] = f end }
function CreateFrame() return events end
local function hover(f) mouse = f; scripts.OnUpdate(events, 0.1) end

dofile("PlayerHoverValues.lua")
scripts.OnEvent(events, "PLAYER_LOGIN")
scripts.OnEvent(events, "GROUP_ROSTER_UPDATE") -- must not add frames twice

local tMain = TargetFrame.TargetFrameContent.TargetFrameContentMain
local tHealth, tPower = tMain.HealthBarsContainer, tMain.ManaBar
local party = PartyFrame.MemberFrame1

-- Percent by default, side texts hidden
assert(pHealth.HealthBarText.t == "75%" and pPower.ManaBarText.t == "45%")
assert(not pHealth.LeftText.v and not pPower.RightText.v)
assert(tHealth.HealthBarText.t == "30%" and PetFrameHealthBarText.t == "50%" and PetFrameManaBarText.t == "80%")
assert(party.HealthBarContainer.CenterText.t == "90%" and party.ManaBar.CenterText.t == "10%")
-- No resource, and no focus: nothing shown
assert(not tPower.ManaBarText.v)
assert(not FocusFrame.TargetFrameContent.TargetFrameContentMain.HealthBarsContainer.HealthBarText.v)

-- Hover changes only the hovered frame, and follows new values
hover(PlayerFrame)
assert(pHealth.HealthBarText.t == "1500 / 2000" and pPower.ManaBarText.t == "45 / 100" and tHealth.HealthBarText.t == "30%")
hover(TargetFrame)
assert(pHealth.HealthBarText.t == "75%" and tHealth.HealthBarText.t == "300 / 1000")
units.target.hp, units.target.max = 250000, 500000
tHealth.HealthBar:UpdateTextStringWithValues()
assert(tHealth.HealthBarText.t == "250K / 500K")
hover(party)
assert(tHealth.HealthBarText.t == "50%" and party.HealthBarContainer.CenterText.t == "900 / 1000")
hover(nil)

-- Secret maximum: follow Blizzard's choice to show or hide the text
units.target.pow, units.target.pmax = 5, 777
secret[777] = true
tPower:UpdateTextStringWithValues()
assert(not tPower.ManaBarText.v)
tPower.LeftText.v = true
tPower:UpdateTextStringWithValues()
assert(tPower.ManaBarText.v and not tPower.LeftText.v)

-- Dead target: Blizzard's text is left alone
units.target.hp = 0
tHealth.HealthBarText.t, tHealth.HealthBarText.v = "", false
tHealth.HealthBar:UpdateTextStringWithValues()
assert(tHealth.HealthBarText.t == "" and not tHealth.HealthBarText.v)
print("ok")

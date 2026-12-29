-- Offline test with a mocked player frame. Run from the repo root: luajit tests/run.lua
local function fs() return {SetFormattedText=function(s,f,...) s.t=f:format(...) end,Show=function(s)s.v=true end,Hide=function(s)s.v=false end} end
local over=false
PlayerFrame={unit="player",IsVisible=function()return true end,IsMouseOver=function()return over end}
local hb={UpdateTextStringWithValues=function()end}
local h={HealthBar=hb,HealthBarText=fs(),LeftText=fs(),RightText=fs()}
local p={UpdateTextStringWithValues=function()end,ManaBarText=fs(),LeftText=fs(),RightText=fs()}
function PlayerFrame_GetHealthBarContainer() return h end
function PlayerFrame_GetManaBar() return p end
function hooksecurefunc(t,k,f) local o=t[k]; t[k]=function(...) o(...) f(...) end end
local hp=1500
function UnitHealth() return hp end function UnitHealthMax() return 2000 end
function UnitPower() return 45 end function UnitPowerMax() return 100 end function UnitPowerType() return 1 end
CurveConstants={ScaleTo100=1}
function UnitHealthPercent() return hp/20 end function UnitPowerPercent() return 45 end
function BreakUpLargeNumbers(v) return tostring(v) end
local s={}
function CreateFrame() return {RegisterEvent=function()end,SetScript=function(_,k,f)s[k]=f end} end
dofile("PlayerHoverValues.lua")
local f={SetScript=function(_,k,f)s[k]=f end}
s.OnEvent(f,"PLAYER_LOGIN")
assert(h.HealthBarText.t=="75%" and p.ManaBarText.t=="45%" and h.LeftText.v==false and p.RightText.v==false)
over=true s.OnUpdate(f,.1) assert(h.HealthBarText.t=="1500 / 2000" and p.ManaBarText.t=="45 / 100")
hp=1000 hb:UpdateTextStringWithValues() assert(h.HealthBarText.t=="1000 / 2000")
over=false s.OnUpdate(f,.1) assert(h.HealthBarText.t=="50%")
print("ok")

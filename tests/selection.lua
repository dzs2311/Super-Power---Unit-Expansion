-- Run with Lua 5.1 from the mod source folder: lua ../tests/selection.lua
local function read(path)
    local file = assert(io.open(path, "rb"))
    local value = file:read("*a")
    file:close()
    return value
end
local sql = read("SQL/SPUnit_UnitsUpdate_Policy.sql")
local active, opens, visible
Game = {GetActivePlayer=function() return active end}
GameInfoTypes = setmetatable({ERA_MEDIEVAL=2}, {__index=function(_, name) return name end})
GameInfo = {UnitPromotions={PROMOTION_CITY_SIEGE={Description="Siege",Help="Siege details"}}, Projects={PROJECT_SPUE_HESSIAN_TRAINING={Description="Hessian training"}}, Technologies={TECH_CHIVALRY={},TECH_NAVIGATION={}}, Units={}, Civilizations={}, Leaders={[0]={}}}
for unit, policy in sql:gmatch("SELECT%s+'(UNIT_SPUE_%w[%w_]*)',%s*'UNITCLASS_[^\n]-'(POLICY_[%w_]+)'") do
    GameInfo.Units[unit] = {Description=unit, PolicyType=policy, Combat=12, Moves=2, RangedCombat=0}
end
for _, name in ipairs({"GENOAXBOW","HESSIAN"}) do
    local u = assert(GameInfo.Units["UNIT_SPUE_"..name])
    u.RangedCombat, u.Range = 10, 2
end
local function player(civ, ai)
    local p = {owned={}, grants=0, era=0}
    GameInfo.Civilizations[civ]={Type="CIVILIZATION_"..civ}
    function p:IsHuman() return not ai end
    function p:IsAlive() return true end
    function p:IsBarbarian() return false end
    function p:IsMinorCiv() return false end
    function p:GetCurrentEra() return self.era end
    function p:IsPolicyBranchUnlocked() return false end
    function p:HasPolicy(k) return self.owned[k] end
    function p:GetCivilizationType() return civ end
    function p:GetLeaderType() return 0 end
    function p:SetHasPolicy(k)
        assert(not self.owned[k], "duplicate grant "..k)
        self.owned[k]=true
        self.grants=self.grants+1
    end
    return p
end
Mouse={eLClick=1,eMouseEnter=2,eMouseExit=3}
Locale={ConvertTextKey=function(k) return k end}
function IconHookup(_,_,_,icon) assert(icon); return true end
function include(name)
    if name ~= "IconSupport" then dofile("UI/"..name..".lua") end
end
ContextPtr={SetHide=function() end}
PopupPriority={eUtmost=1}
UIManager={
    QueuePopup=function() assert(not visible); visible=true; opens=opens+1 end,
    DequeuePopup=function() assert(visible); visible=false end,
}
local function event()
    local e={}
    e.Add=function(f) e.fire=f end
    return e
end
local function setup(name,civ,branch,wp)
    Modding={GetActivatedMods=function()
        return wp and {{ID="41450919-c52c-406f-8752-5ea34be32b2d"}} or {}
    end}
    active, opens, visible = 0, 0, false
    Players={[0]=player(civ),player("GERMANY"),player("CHINA",true)}
    for _,p in pairs(Players) do p.owned["POLICY_"..branch]=true end
    Events={GameplaySetActivePlayer=event(),ActivePlayerTurnStart=event(),LoadScreenClose=event()}
    GameEvents={PlayerAdoptPolicyBranch=event(),PlayerSetEra=event()}
    Controls={}
    for id in read("UI/"..name..".xml"):gmatch('ID="([^"]+)"') do
        local c={}
        function c:RegisterCallback(k,f) self[k]=f end
        function c:GetSizeX() return 90 end
        function c:SetOffsetX(x) self.x=x end
        function c:SetToBeginning() self.started = false end
        function c:Play() self.started = true end
        function c:SetText(s) self.text=s end
        function c:SetHide(b) self.hidden=b end
        function c:SetDisabled(b) self.disabled=b end
        function c:SetTexture(t) self.texture=t end
        function c:SetToolTipString(t) self.help=t end
        Controls[id]=c
    end
    dofile("UI/"..name..".lua")
    return Players[0],Controls
end
local function click(id) Controls[id][1]() end
local merc="MercenaryUnitsSelection"
local p,c=setup(merc,"BYZANTIUM","COMMERCE")
Events.LoadScreenClose.fire()
assert(visible and p.grants==2 and c.OKButton.disabled)
assert(not c.EraIconL.hidden and c.EraL.x==c.EraIconL.x+52)
assert(not c.CivL1.hidden and not c.CivL2.hidden)
click("PickL1");click("PickR4");assert(c.OKButton.disabled)
click("OKButton");assert(p.grants==2 and visible)
click("PickL5");click("PickR4")
assert(not c.OKButton.disabled and not c.ReadyGlow.hidden and not c.TickL5.hidden)
assert(c.FadeL.started and c.TraitL.help:find("Siege details"))
assert(not c.ActionL.hidden and c.ActionR.hidden and c.EliteR.hidden)
assert(c.SignedNameL.text=="[ICON_CHECKBOX] UNIT_SPUE_TABOR" and c.SignedNameR.text=="[ICON_CHECKBOX] UNIT_SPUE_FUNE")
c.PickR1[2]();assert(c.ActionR.help:find("Hessian training") and not c.ActionR.hidden)
c.PickR1[3]();assert(c.ActionR.hidden and c.SignedNameR.text=="[ICON_CHECKBOX] UNIT_SPUE_FUNE")
c.PickL2[2]();assert(not c.BgL2.hidden)
c.PickL2[3]();assert(not c.BgL5.hidden)
GameEvents.PlayerAdoptPolicyBranch.fire(1,"POLICY_BRANCH_COMMERCE")
assert(Players[1].grants==1 and not c.OKButton.disabled)
GameEvents.PlayerAdoptPolicyBranch.fire(2,"POLICY_BRANCH_COMMERCE")
assert(Players[2].grants==9)
click("OKButton");click("OKButton")
assert(p.grants==4 and p.owned.POLICY_SPUE_TABOR and p.owned.POLICY_SPUE_FUNE)
Events.ActivePlayerTurnStart.fire();assert(not visible and opens==1)
p,c=setup(merc,"FRANCE","COMMERCE")
p.owned.POLICY_SPUE_TABOR=true
Events.LoadScreenClose.fire()
assert(p.grants==1 and not c.TickL5.hidden)
assert(c.SignedNameL.text=="[ICON_LOCKED] UNIT_SPUE_TABOR")
click("PickL3");click("PickR2");click("OKButton")
assert(p.grants==2 and not p.owned.POLICY_SPUE_SWISSGUARD and p.owned.POLICY_SPUE_SSPRIVATEER)
p,c=setup(merc,"CHINA","COMMERCE",true)
p.owned.POLICY_COMMERCE=nil
Events.LoadScreenClose.fire();assert(not visible)
p.era=2
GameEvents.PlayerSetEra.fire(0,2)
assert(visible and p.grants==1)
click("PickL1");click("PickR1")
GameEvents.PlayerSetEra.fire(0,3)
assert(opens==1 and not c.OKButton.disabled)
active=1
click("OKButton");assert(not visible and p.grants==1 and Players[1].grants==0)
Events.GameplaySetActivePlayer.fire()
assert(visible and c.OKButton.disabled and not c.CivR1.hidden)
active=0;Events.GameplaySetActivePlayer.fire()
assert(visible and c.OKButton.disabled and not c.CivR2.hidden)
for _,spec in ipairs({
    {"KnightOrdersSelection","GERMANY","PIETY",2,"FOOT_KNIGHT_TEMPLAR"},
    {"EmperorPathSelection","BYZANTIUM","PATRONAGE",1,"AUGUSTUS"},
}) do
    p,c=setup(spec[1],spec[2],spec[3])
    Events.LoadScreenClose.fire()
    assert(visible and p.grants==1 and c["CreedButton"..spec[4]].hidden)
    click("CreedButton"..spec[4]);assert(visible)
    click("CreedButton0");assert(not visible and p.owned["POLICY_SPUE_"..spec[5]])
    Events.ActivePlayerTurnStart.fire();assert(opens==1)
    GameEvents.PlayerAdoptPolicyBranch.fire(2,"POLICY_BRANCH_"..spec[3])
    assert(Players[2].grants==3)
end
print("Selection tests passed")

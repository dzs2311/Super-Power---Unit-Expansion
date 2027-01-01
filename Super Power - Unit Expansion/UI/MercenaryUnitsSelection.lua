include("IconSupport")
include("SPUE_SelectionManager")

local byzantium = {CIVILIZATION_BYZANTIUM=true}
local groups = {
    {side="L", era="MED", emblem="TECH_CHIVALRY",
        {name="VARANGIAN", elite="VARANGIAN_GUARD", civs=byzantium},
        {name="GENOAXBOW", elite="GENOAXBOW_ELITE", civs=byzantium},
        {name="SWISSGUARD", elite="SWISSGUARD_ELITE"},
        {name="ELMETI", elite="ELMETI_ELITE", civs={CIVILIZATION_FRANCE=true}},
        {name="TABOR", elite="TABOR_ELITE"}},
    {side="R", era="ENL", emblem="TECH_NAVIGATION",
        {name="HESSIAN", elite="HESSIAN_ELITE", civs={CIVILIZATION_GERMANY=true, CIVILIZATION_AUSTRIA=true}},
        {name="SSPRIVATEER", civs={CIVILIZATION_CHINA=true}},
        {name="PRIVATEER"},
        {name="FUNE", civs={CIVILIZATION_JAPAN=true}}},
}

local wpEra
for _, mod in pairs(Modding.GetActivatedMods()) do
    if mod.ID == "41450919-c52c-406f-8752-5ea34be32b2d" then
        wpEra = GameInfoTypes.ERA_MEDIEVAL
    end
end

local function text(key)
    return Locale.ConvertTextKey("TXT_KEY_SPUE_PACT_" .. key)
end

local function title(unit)
    local name = Locale.ConvertTextKey(unit.Description)
    return (name:gsub("%[COLOR_[%w_]+%]", ""):gsub("%[ENDCOLOR%]", ""))
end

local function stats(u)
    local parts = {}
    if u.Combat > 0 then parts[#parts+1] = "[ICON_STRENGTH]" .. u.Combat end
    if u.RangedCombat > 0 then
        parts[#parts+1] = "[ICON_RANGE_STRENGTH]" .. u.RangedCombat
        parts[#parts+1] = text("RANGE") .. " " .. u.Range
    end
    parts[#parts+1] = "[ICON_MOVES]" .. u.Moves
    return table.concat(parts, "    ")
end

-- Center the icon and its localized caption as one group.
local function caption(icon, label, name, width)
    label:SetText(name)
    icon:SetHide(width == 0)
    local gap = width > 0 and 7 or 0
    local x = math.max(0, math.floor((300 - label:GetSizeX() - width - gap) / 2))
    icon:SetOffsetX(x)
    label:SetOffsetX(x + width + gap)
end

local function details(side, item)
    local icon = Controls["Trait"..side]
    local promo = item.promotion
    local visible = promo and IconHookup(promo.PortraitIndex, 32, promo.IconAtlas, icon)
    if visible then
        local tip = title(promo)
        if promo.Help then tip = tip .. "[NEWLINE]" .. Locale.ConvertTextKey(promo.Help) end
        icon:SetToolTipString(tip)
    end
    caption(icon, Controls["Role"..side], item.unit and text(item.name) or "", visible and 32 or 0)

    local elite, action = item.eliteUnit, Controls["Action"..side]
    local portrait = Controls["Elite"..side]
    local target = Controls["Target"..side]
    if elite then
        -- Same action atlas/index as the six EliteCondition buttons in SPUnit_Fix.lua.
        action:SetHide(not IconHookup(49, 32, "promoVP_atlas_00", action))
        local project = GameInfo.Projects["PROJECT_SPUE_" .. item.name .. "_TRAINING"]
        local tip = Locale.ConvertTextKey("TXT_KEY_SPUE_VARANGIAN_GUARD_BUTTON_SHORT")
        if project then
            tip = tip .. "[NEWLINE]" .. title(project)
            if project.Help then tip = tip .. "[NEWLINE]" .. Locale.ConvertTextKey(project.Help) end
        end
        action:SetToolTipString(tip)
        target:SetToolTipString(tip)
        portrait:SetHide(not IconHookup(elite.PortraitIndex, 32, elite.IconAtlas, portrait))
        portrait:SetToolTipString(elite.Help and Locale.ConvertTextKey(elite.Help) or title(elite))
        target:SetText(text("ELITE") .. " → " .. title(elite))
    else
        action:SetHide(true)
        portrait:SetHide(true)
        target:SetToolTipString("")
        target:SetText(item.unit and not item.elite and ("[ICON_GOLD] " .. text("NAVAL")) or "")
    end
end

local function preview(group, hover)
    local side = group.side
    local selected = group.chosen or group.pick
    local shown = hover or selected or group.first or group[1]
    for _, item in ipairs(group) do
        local key = item.key
        Controls["Bg"..key]:SetHide(item ~= shown or not item.unit)
        Controls["Pulse"..key]:SetHide(item ~= selected)
        Controls["Tick"..key]:SetHide(item ~= selected)
    end
    local u = shown.unit
    if group.shown ~= shown then
        group.shown = shown
        local fade = Controls["Fade"..side]
        fade:SetToBeginning()
        fade:Play()
    end
    Controls["Name"..side]:SetText(u and title(u) or text("EMPTY"))
    Controls["Stats"..side]:SetText(u and stats(u) or "")
    details(side, shown)
end

local function updateButton()
    local ready = true
    for _, group in ipairs(groups) do
        local selection = group.chosen or group.pick
        local icon = Controls["SignedIcon"..group.side]
        local label = Controls["SignedName"..group.side]
        local name, size = text("EMPTY"), 0
        if selection then
            local u = selection.unit
            if IconHookup(u.PortraitIndex, 32, u.IconAtlas, icon) then size = 32 end
            name = (group.chosen and "[ICON_LOCKED] " or "") .. title(u)
        elseif group.first then
            ready = false
            name = text(group.era) .. " · " .. text("WAIT")
        end
        caption(icon, label, name, size)
    end
    Controls.OKButton:SetDisabled(not ready)
    Controls.ReadyGlow:SetHide(not ready)
    Controls.OKButton:SetToolTipString(text(ready and "READY" or "HINT"))
end

local function render(player)
    local leader = GameInfo.Leaders[player:GetLeaderType()]
    if leader then IconHookup(leader.PortraitIndex, 64, leader.IconAtlas, Controls.LeaderPortrait) end
    Controls.LeaderPortrait:SetHide(not leader)
    local civ = GameInfo.Civilizations[player:GetCivilizationType()]
    for _, group in ipairs(groups) do
        group.pick, group.shown = nil, nil
        local tech = GameInfo.Technologies[group.emblem]
        local badge = Controls["EraIcon"..group.side]
        local hasIcon = tech and IconHookup(tech.PortraitIndex, 45, tech.IconAtlas, badge)
        caption(badge, Controls["Era"..group.side], text(group.era), hasIcon and 45 or 0)
        for _, item in ipairs(group) do
            local key = item.key
            local u = item.unit
            local button = Controls["Pick"..key]
            button:SetHide(not item.policy)
            if item.policy then
                IconHookup(u.PortraitIndex, 64, u.IconAtlas, Controls["Icon"..key])
                local badge = Controls["Civ"..key]
                badge:SetHide(not item.auto)
                if item.auto then IconHookup(civ.PortraitIndex, 32, civ.IconAtlas, badge) end
                local help = u.Help and Locale.ConvertTextKey(u.Help) or title(u)
                button:SetToolTipString(item.auto and (text("AUTO") .. "[NEWLINE]" .. help) or help)
            end
        end
        preview(group)
    end
    updateButton()
end

local session
for _, group in ipairs(groups) do
    for i, item in ipairs(group) do
        item.key = group.side .. i
        item.unit = GameInfo.Units["UNIT_SPUE_" .. item.name]
        item.policy = item.unit and GameInfoTypes[item.unit.PolicyType]
        local trait = item.name == "TABOR" and "PROMOTION_CITY_SIEGE" or "PROMOTION_SPUE_" .. item.name
        item.promotion = GameInfo.UnitPromotions[trait]
        item.eliteUnit = item.elite and GameInfo.Units["UNIT_SPUE_" .. item.elite]
        local button = Controls["Pick"..item.key]
        button:RegisterCallback(Mouse.eMouseEnter, function() preview(group, item) end)
        button:RegisterCallback(Mouse.eMouseExit, function() preview(group) end)
        button:RegisterCallback(Mouse.eLClick, function()
            if group.chosen or item.auto or not item.policy then return end
            group.pick = item
            preview(group)
            updateButton()
        end)
    end
end
Controls.Rules:SetToolTipString(Locale.ConvertTextKey("TXT_KEY_SPUE_MERCENARY_BUTTON_ICON_LEADER_TOP"
    .. (wpEra and "_WP" or "")))
session = SPUESelection{branch="COMMERCE", era=wpEra, groups=groups, render=render}
Controls.OKButton:RegisterCallback(Mouse.eLClick, session.commit)

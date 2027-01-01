-- Included in each selection context. Only committed policies survive a reload.
-- The popup queue serializes multiple outstanding choices on old saves.
function SPUESelection(config)
    local owner, busy
    local session = {}
    ContextPtr:SetHide(true)

    local function eligible(player)
        return player and player:IsAlive() and not player:IsBarbarian()
            and not player:IsMinorCiv()
            and (player:HasPolicy(GameInfoTypes["POLICY_" .. config.branch])
                or player:IsPolicyBranchUnlocked(GameInfoTypes["POLICY_BRANCH_" .. config.branch])
                or (config.era and player:GetCurrentEra() >= config.era))
    end

    local function close()
        if owner ~= nil then
            owner = nil
            UIManager:DequeuePopup(ContextPtr)
        end
    end

    local function refresh(id, reset)
        if busy then return end
        local current = Game.GetActivePlayer()
        if owner ~= nil and owner ~= current then close() end
        local p = Players[id]
        if not eligible(p) then
            if id == owner then close() end
            return
        end
        local civ = GameInfo.Civilizations[p:GetCivilizationType()]
        local human = p:IsHuman()
        local groups = config.groups
        -- A remote event may arrive while the active player is browsing.
        -- Never overwrite local preview/choice state with another player's data.
        for _, group in ipairs(groups) do
            for _, item in ipairs(group) do
                local auto = civ and item.civs and item.civs[civ.Type]
                if item.policy and (not human or auto) and not p:HasPolicy(item.policy) then
                    p:SetHasPolicy(item.policy, true, true)
                end
            end
        end
        if not human or id ~= current then return end
        local pending = false
        for _, group in ipairs(groups) do
            group.chosen, group.first = nil, nil
            for _, item in ipairs(group) do
                item.auto = civ and item.civs and item.civs[civ.Type] or false
                if item.policy and not item.auto then
                    if p:HasPolicy(item.policy) then
                        group.chosen = item
                    else
                        group.first = group.first or item
                    end
                end
            end
            if not group.chosen and group.first then pending = true end
        end
        if not pending then close(); return end
        if owner == nil then
            owner = id
            config.render(p)
            UIManager:QueuePopup(ContextPtr, PopupPriority.eUtmost)
        elseif reset then
            config.render(p)
        end
    end

    function session.commit()
        local id = owner
        if not id or busy then return end
        local p = Players[id]
        if id ~= Game.GetActivePlayer() or not eligible(p) or not p:IsHuman() then
            close()
            return
        end
        local grants = {}
        for _, group in ipairs(config.groups) do
            local done, available, choice
            for _, item in ipairs(group) do
                if item.policy and not item.auto then
                    if p:HasPolicy(item.policy) then
                        done = true
                    else
                        available = true
                        if group.pick == item then choice = item.policy end
                    end
                end
            end
            if not done and available then
                if not choice then refresh(id, true); return end
                grants[#grants + 1] = choice
            end
        end
        busy = true
        for _, policy in ipairs(grants) do p:SetHasPolicy(policy, true, true) end
        close()
        busy = false
    end

    GameEvents.PlayerAdoptPolicyBranch.Add(function(id, branch)
        if branch == GameInfoTypes["POLICY_BRANCH_" .. config.branch] then refresh(id) end
    end)
    if config.era then
        GameEvents.PlayerSetEra.Add(function(id, era)
            if era >= config.era then refresh(id) end
        end)
    end
    local function resume() refresh(Game.GetActivePlayer()) end
    Events.GameplaySetActivePlayer.Add(resume)
    Events.ActivePlayerTurnStart.Add(resume)
    Events.LoadScreenClose.Add(resume)
    return session
end

-- The three route buttons grant one shared policy per set of units.
function SPUERoutes(branch, portrait, paths)
    local session
    for i, path in ipairs(paths) do
        path.button = Controls["CreedButton" .. (i - 1)]
        local first = GameInfo.Units["UNIT_SPUE_" .. path.units[1]]
        path.policy = first and GameInfoTypes[first.PolicyType]
        path.button:RegisterCallback(Mouse.eLClick, function()
            if not path.auto and path.policy then
                paths.pick = path
                session.commit()
            end
        end)
    end
    local function render(player)
        paths.pick = nil
        local leader = GameInfo.Leaders[player:GetLeaderType()]
        if leader then IconHookup(leader.PortraitIndex, 128, leader.IconAtlas, portrait) end
        for _, path in ipairs(paths) do
            path.button:SetHide(path.auto or not path.policy)
            for j, name in ipairs(path.units) do
                local unit = GameInfo.Units["UNIT_SPUE_" .. name]
                local icon = Controls["Portrait" .. path.name .. (j - 1)]
                if unit and icon then IconHookup(unit.PortraitIndex, 80, unit.IconAtlas, icon) end
            end
        end
    end
    session = SPUESelection{branch = branch, groups = {paths}, render = render}
end

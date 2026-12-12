-- MercenaryUnitsSelection
-- Author: dzs2311
-- C3：每单位专属底图 + 名单列表（大圆环显示当前选中）
--------------------------------------------------------------
include("IconSupport")
print("Mercenary Units Selection Loaded")

ContextPtr:SetHide(true)

--==========================================================================================
-- 数据：单位 与 其专属底图 一一对应
--==========================================================================================
local MED = {
	{ type = "UNIT_SPUE_VARANGIAN",  bg = "BgL1" },
	{ type = "UNIT_SPUE_GENOAXBOW",  bg = "BgL2" },
	{ type = "UNIT_SPUE_SWISSGUARD", bg = "BgL3" },
	{ type = "UNIT_SPUE_ELMETI",     bg = "BgL4" },
	{ type = "UNIT_SPUE_TABOR",      bg = "BgL5" },
}
local ENL = {
	{ type = "UNIT_SPUE_HESSIAN",     bg = "BgR1" },
	{ type = "UNIT_SPUE_SSPRIVATEER", bg = "BgR2" },
	{ type = "UNIT_SPUE_PRIVATEER",   bg = "BgR3" },
	{ type = "UNIT_SPUE_FUNE",        bg = "BgR4" },
}
local MAX_ROWS = 5

-- 运行时状态
local rowsL, rowsR = {}, {}          -- 行号 -> {unit=..., bg=...}
local selL, selR = nil, nil          -- 当前选中的行号
local unitL, unitR = nil, nil        -- 当前选中的单位（GameInfo 行）

local activePlayerID = Game.GetActivePlayer()
local activePlayer   = Players[activePlayerID]

-- 强权检测
local isSPEx = false
local isSPExID = "41450919-c52c-406f-8752-5ea34be32b2d"
for _, mod in pairs(Modding.GetActivatedMods()) do
	if mod.ID == isSPExID then isSPEx = true; break end
end

local function U(name) return GameInfo.Units[name] end
local function Ctl(id) return Controls[id] end

-- 文本键里自带 [COLOR_xxx]…[ENDCOLOR]（如单位名带青色），会盖掉 Label 的 Color0，
-- 这里去掉颜色标记，保留 ICON_ 之类的其它标记，让控件自身颜色生效。
local function PlainText(key)
	if not key then return "" end
	local s = Locale.ConvertTextKey(key)
	if not s then return "" end
	-- 注意 %w 不含下划线，[COLOR_POSITIVE_TEXT] 这类必须用 [%w_]
	s = s:gsub("%[COLOR_[%w_]+%]", "")
	s = s:gsub("%[ENDCOLOR%]", "")
	return s
end

--==========================================================================================
-- 是否已选过
--==========================================================================================
-- 精英化配对（右侧「→ 目标」只给这些显示）
local ELITE_OF = {
	UNIT_SPUE_VARANGIAN  = "UNIT_SPUE_VARANGIAN_GUARD",
	UNIT_SPUE_GENOAXBOW  = "UNIT_SPUE_GENOAXBOW_ELITE",
	UNIT_SPUE_SWISSGUARD = "UNIT_SPUE_SWISSGUARD_ELITE",
	UNIT_SPUE_ELMETI     = "UNIT_SPUE_ELMETI_ELITE",
	UNIT_SPUE_TABOR      = "UNIT_SPUE_TABOR_ELITE",
	UNIT_SPUE_HESSIAN    = "UNIT_SPUE_HESSIAN_ELITE",
}

-- 文明自动解锁的佣兵（不计入玩家的主动选择）
local CIV_AUTO = {
	["CIVILIZATION_BYZANTIUM"] = { "UNIT_SPUE_VARANGIAN", "UNIT_SPUE_GENOAXBOW" },
	["CIVILIZATION_FRANCE"]    = { "UNIT_SPUE_ELMETI" },
	["CIVILIZATION_GERMANY"]   = { "UNIT_SPUE_HESSIAN" },
	["CIVILIZATION_AUSTRIA"]   = { "UNIT_SPUE_HESSIAN" },
	["CIVILIZATION_CHINA"]     = { "UNIT_SPUE_SSPRIVATEER" },
	["CIVILIZATION_JAPAN"]     = { "UNIT_SPUE_FUNE" },
}

-- 本局各组是否已完成「玩家主动选择」
local g_medDone, g_enlDone = false, false

local function AutoSet(player)
	local set = {}
	local civ = GameInfo.Civilizations[player:GetCivilizationType()]
	if civ and CIV_AUTO[civ.Type] then
		for _, name in ipairs(CIV_AUTO[civ.Type]) do set[name] = true end
	end
	return set
end

-- 该组里是否有玩家主动选的（排除文明自动解锁的那些）
local function GroupChosen(player, data, autoSet)
	for _, d in ipairs(data) do
		if not autoSet[d.type] then
			local u = U(d.type)
			if u and player:HasPolicy(GameInfoTypes[u.PolicyType]) then return true end
		end
	end
	return false
end

local function GroupDone(side)
	if side == "L" then return g_medDone end
	return g_enlDone
end

-- 两组都选完才算完成；只选一组时仍可再次打开补选
function IsHasChoose(player)
	local autoSet = AutoSet(player)
	return GroupChosen(player, MED, autoSet)
		and GroupChosen(player, ENL, autoSet)
end

--==========================================================================================
-- 画面刷新
--==========================================================================================
local function HideAllBg(side)
	local list = (side == "L") and MED or ENL
	for _, d in ipairs(list) do
		local c = Ctl(d.bg)
		if c then c:SetHide(true) end
	end
end

local function ShowBig(side, entry)
	if not entry then return end
	local big = Ctl(side == "L" and "BigIconL" or "BigIconR")
	local nm  = Ctl(side == "L" and "NameL" or "NameR")
	if big then
		big:SetHide(false)
		-- NotificationFrameBase 是实心盘（可见 66px），图标必须 80 盖满，否则露出盘底
		IconHookup(entry.unit.PortraitIndex, 80, entry.unit.IconAtlas, big)
	end
	if nm then nm:SetText(PlainText(entry.unit.Description)) end
	if side == "L" then
		unitL = entry.unit
	else
		unitR = entry.unit
	end
end

local function HideAllHi(side)
	for i = 1, MAX_ROWS do
		local hi   = Ctl("Row" .. side .. i .. "Hi")
		local hi2  = Ctl("Row" .. side .. i .. "Hi2")
		local bar  = Ctl("Row" .. side .. i .. "Bar")
		if hi   then hi:SetHide(true)  end
		if hi2  then hi2:SetHide(true) end
		if bar  then bar:SetHide(true) end
	end
end

local function ShowHi(side, row)
	local hi   = Ctl("Row" .. side .. row .. "Hi")
	local hi2  = Ctl("Row" .. side .. row .. "Hi2")
	local bar  = Ctl("Row" .. side .. row .. "Bar")
	if hi   then hi:SetHide(false)  end
	if hi2  then hi2:SetHide(false) end
	if bar  then bar:SetHide(false) end
end

local function ApplySelection(side, row, force)
	local rows = (side == "L") and rowsL or rowsR
	local entry = rows[row]
	if not entry then return end

	-- 已完成的一组：玩家点击不产生任何反应（初始化时用 force 展示一次）
	if entry.locked and not force then return end

	HideAllBg(side)
	local bg = Ctl(entry.bg)
	if bg then bg:SetHide(false) end

	ShowBig(side, entry)

	HideAllHi(side)
	if not entry.locked then ShowHi(side, row) end

	if side == "L" then
		selL = row
		if entry.locked then unitL = nil end
	else
		selR = row
		if entry.locked then unitR = nil end
	end
end

-- 把可用单位填进名单行，多余的隐藏
local function BuildSide(side, data)
	-- 组标题：已完成的那组直接写「已完成」
	local gl = Ctl(side == "L" and "GroupLabelL" or "GroupLabelR")
	if gl then
		if GroupDone(side) then
			gl:SetText(Locale.ConvertTextKey(side == "L"
				and "TXT_KEY_SPUE_MERCENARY_ROW_MEDIEVAL_DONE"
				or "TXT_KEY_SPUE_MERCENARY_ROW_ENLIGHTENMENT_DONE"))
		else
			gl:SetText(Locale.ConvertTextKey(side == "L"
				and "TXT_KEY_SPUE_MERCENARY_ROW_MEDIEVAL"
				or "TXT_KEY_SPUE_MERCENARY_ROW_ENLIGHTENMENT"))
		end
	end

	local rows = {}
	if GroupDone(side) then
		-- 该组已选过：列出已获得的单位，锁定不可再选
		for _, d in ipairs(data) do
			local u = U(d.type)
			if u and activePlayer:HasPolicy(GameInfoTypes[u.PolicyType]) then
				rows[#rows + 1] = { unit = u, bg = d.bg, locked = true }
			end
		end
	else
		for _, d in ipairs(data) do
			local u = U(d.type)
			if u and not activePlayer:HasPolicy(GameInfoTypes[u.PolicyType]) then
				rows[#rows + 1] = { unit = u, bg = d.bg }
			end
		end
	end

	for i = 1, MAX_ROWS do
		local btn = Ctl("Row" .. side .. i)
		local row = rows[i]
		if btn then
			if row then
				btn:SetHide(false)
				local ic = Ctl("Row" .. side .. i .. "Icon")
				if ic then IconHookup(row.unit.PortraitIndex, 45, row.unit.IconAtlas, ic) end
				local nm = Ctl("Row" .. side .. i .. "Name")
				if nm then
					local text = PlainText(row.unit.Description)
					if row.locked then
						text = text .. Locale.ConvertTextKey("TXT_KEY_SPUE_MERC_ROW_TAKEN")
					end
					nm:SetText(text)
				end

				-- 永备化目标：只有真有精英版的才显示
				local up = Ctl("Row" .. side .. i .. "Up")
				if up then
					local target = ELITE_OF[row.unit.Type]
					if target and GameInfo.Units[target] then
						up:SetText("\226\134\146 " .. PlainText(GameInfo.Units[target].Description))
						up:SetHide(false)
					else
						up:SetText("")
						up:SetHide(true)
					end
				end

				-- 行间分隔条：最后一行不显示
				local sep = Ctl("Row" .. side .. i .. "Sep")
				if sep then
					sep:SetHide(i >= #rows)
				end

				if row.unit.Help then btn:SetToolTipString(Locale.ConvertTextKey(row.unit.Help)) end
			else
				btn:SetHide(true)
				local up = Ctl("Row" .. side .. i .. "Up")
				if up then up:SetHide(true) end
				local sep = Ctl("Row" .. side .. i .. "Sep")
				if sep then sep:SetHide(true) end
			end
		end
	end

	if side == "L" then rowsL = rows; selL = nil; unitL = nil
	else rowsR = rows; selR = nil; unitR = nil end

	HideAllHi(side)

	-- 默认选中第一行（已完成的一组用 force 允许展示）
	if rows[1] then
		ApplySelection(side, 1, true)
	else
		HideAllBg(side)
		local nm = Ctl(side == "L" and "NameL" or "NameR")
		if nm then nm:SetText("") end
		local big = Ctl(side == "L" and "BigIconL" or "BigIconR")
		if big then big:SetHide(true) end
	end
end

--==========================================================================================
-- 初始化
--==========================================================================================
function initializeDialog()
	local pPlayer = activePlayer
	local leader  = GameInfo.Leaders[pPlayer:GetLeaderType()]
	local civ     = GameInfo.Civilizations[pPlayer:GetCivilizationType()]

	-- 文明自动解锁（不计入玩家的主动选择）
	if civ and CIV_AUTO[civ.Type] then
		for _, name in ipairs(CIV_AUTO[civ.Type]) do
			local u = U(name)
			if u then pPlayer:SetHasPolicy(GameInfoTypes[u.PolicyType], true, true) end
		end
	end

	-- 逐一判定每组是否已完成主动选择
	local autoSet = AutoSet(pPlayer)
	g_medDone = GroupChosen(pPlayer, MED, autoSet)
	g_enlDone = GroupChosen(pPlayer, ENL, autoSet)

	if leader then
		IconHookup(leader.PortraitIndex, 128, leader.IconAtlas, Ctl("MercenaryUnitLeaderPortrait"))
	else
		print("Mercenary: leader not found")
	end

	if isSPEx then
		Ctl("IconButtonTop"):SetToolTipString(Locale.ConvertTextKey("TXT_KEY_SPUE_MERCENARY_BUTTON_ICON_LEADER_TOP_WP"))
	end

	BuildSide("L", MED)
	BuildSide("R", ENL)
end

--==========================================================================================
-- AI
--==========================================================================================
function OnAIGetAllUnit(player)
	if player == nil or player:IsBarbarian() or player:IsHuman() then return end
	local first = U(MED[1].type)
	if not first then return end
	local pEraID = player:GetCurrentEra()
	if (player:HasPolicy(GameInfoTypes["POLICY_COMMERCE"]) and not player:HasPolicy(GameInfoTypes[first.PolicyType]))
	or (isSPEx and pEraID >= GameInfoTypes["ERA_MEDIEVAL"] and not player:HasPolicy(GameInfoTypes[first.PolicyType])) then
		for _, d in ipairs(MED) do
			local u = U(d.type)
			if u and not player:HasPolicy(GameInfoTypes[u.PolicyType]) then
				player:SetHasPolicy(GameInfoTypes[u.PolicyType], true, true)
			end
		end
		for _, d in ipairs(ENL) do
			local u = U(d.type)
			if u and not player:HasPolicy(GameInfoTypes[u.PolicyType]) then
				player:SetHasPolicy(GameInfoTypes[u.PolicyType], true, true)
			end
		end
		print("AI Can Train Policy Units - Mercenary!")
	end
end

function OnAdoptPolicyBranch(playerID)
	local player = Players[playerID]
	if player == nil or player:IsBarbarian() then return end
	if not player:IsHuman() then
		OnAIGetAllUnit(player)
		return
	end
	showDialog()
end

GameEvents.PlayerAdoptPolicyBranch.Add(function(playerID, policybranchID)
	if GameInfoTypes["POLICY_BRANCH_COMMERCE"] == policybranchID then
		OnAdoptPolicyBranch(playerID)
	end
end)

if isSPEx then
	GameEvents.PlayerSetEra.Add(function(playerID, era)
		if era >= GameInfoTypes["ERA_MEDIEVAL"] then
			OnAdoptPolicyBranch(playerID)
		end
	end)
end

--==========================================================================================
-- 按钮回调
--==========================================================================================
function onApplyButton()
	-- 已完成的一组不再提交；未完成的一组必须选好，否则不允许关闭
	-- 列表为空说明该组已无可选，不再阻塞关闭
	local needL = (not g_medDone) and #rowsL > 0
	local needR = (not g_enlDone) and #rowsR > 0
	if needL and not unitL then return end
	if needR and not unitR then return end
	if not needL and not needR then hideDialog(); return end
	if unitL then activePlayer:SetHasPolicy(GameInfoTypes[unitL.PolicyType], true, true) end
	if unitR then activePlayer:SetHasPolicy(GameInfoTypes[unitR.PolicyType], true, true) end
	hideDialog()
end

function showDialog()
	-- 热座/多人下当前玩家可能已切换，开窗前刷新
	activePlayerID = Game.GetActivePlayer()
	activePlayer   = Players[activePlayerID]
	if IsHasChoose(activePlayer) then return end
	ContextPtr:SetHide(false)
	initializeDialog()
end

function hideDialog()
	ContextPtr:SetHide(true)
end

Ctl("OKButton"):RegisterCallback(Mouse.eLclick, onApplyButton)

for i = 1, MAX_ROWS do
	local idx = i
	local bl = Ctl("RowL" .. idx)
	if bl then bl:RegisterCallback(Mouse.eLclick, function() ApplySelection("L", idx) end) end
	local br = Ctl("RowR" .. idx)
	if br then br:RegisterCallback(Mouse.eLclick, function() ApplySelection("R", idx) end) end
end

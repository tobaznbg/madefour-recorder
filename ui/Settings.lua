-- ui/Settings.lua: made four Recorder in the game's own options (Options › AddOns › made four Recorder), as its own page
-- in the options' look (the standard list has no room for explanations): what the Recorder does, the master switch
-- "Recording", then the groups of record/Groups.lua in three sections, each checkbox with a grey line saying what it
-- records. /m4-recorder opens the page.
local _, ns = ...
local L = ns.L

local NAME = "made four Recorder"
local TEXT_W = 560
local category

local function build()
	local p = CreateFrame("Frame")
	p.name = NAME
	local items = {}   -- { region, x, gapBefore, height() } laid out top to bottom (layout)
	local function add(region, x, gap, h) items[#items + 1] = { r = region, x = x, gap = gap, h = h } return region end
	local function text(font, w)
		local s = p:CreateFontString(nil, "OVERLAY", font)
		if w then s:SetWidth(w); s:SetJustifyH("LEFT"); s:SetSpacing(3) end
		return s
	end
	local title = add(text("GameFontHighlightHuge"), 20, 14)
	if not title:GetFont() then title:SetFontObject("GameFontNormalLarge") end
	title:SetText(NAME)
	local about = add(text("GameFontHighlight", TEXT_W), 20, 12)
	about:SetText(L["The Recorder writes down on this computer what your character really does – ways, fights, quests and more. That makes plans and times more accurate. The data stays on your computer; it reaches our cloud only through made four Data, and only if you allowed the automatic sync there."])

	-- a checkbox row: the box at x, its label right of it, a grey line under the label
	local function row(x, gap, label, desc, labelFont)
		local holder = CreateFrame("Frame", nil, p)
		holder:SetSize(TEXT_W, 10)
		local cb = CreateFrame("CheckButton", nil, holder, "UICheckButtonTemplate")
		cb:SetPoint("TOPLEFT", 0, 4)
		cb:SetSize(26, 26)
		local l = holder:CreateFontString(nil, "OVERLAY", labelFont or "GameFontHighlight")
		l:SetPoint("TOPLEFT", 32, 0); l:SetText(label)
		local d = holder:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		d:SetPoint("TOPLEFT", l, "BOTTOMLEFT", 0, -3); d:SetWidth(TEXT_W - x - 40); d:SetJustifyH("LEFT"); d:SetText(desc)
		cb.label = l
		add(holder, x, gap, function() return math.max(22, (l:GetStringHeight() or 12) + 3 + (d:GetStringHeight() or 10)) end)
		return cb
	end

	local master = row(16, 18, L["Recording"], L["Record on this computer at all. Off: nothing is recorded."], "GameFontNormal")
	local boxes, heads = {}, {}
	local byKey = {}
	for _, g in ipairs(ns.GROUPS) do byKey[g.key] = g end
	for _, sec in ipairs(ns.SECTIONS) do
		local h = add(text("GameFontNormal"), 20, 22)
		h:SetText(sec.label)
		local rule = p:CreateTexture(nil, "ARTWORK"); rule:SetColorTexture(1, 1, 1, 0.1); rule:SetSize(TEXT_W - 160, 1)
		rule:SetPoint("LEFT", h, "RIGHT", 10, 0)
		heads[#heads + 1] = h
		for i, key in ipairs(sec.groups) do
			local g = byKey[key]
			local cb = row(32, i == 1 and 10 or 12, g.label, g.tip)
			cb:SetScript("OnClick", function(self) ns.SetGroup(g.key, self:GetChecked()) end)
			boxes[g.key] = cb
		end
	end

	local function layout()
		local y = 0
		for _, it in ipairs(items) do
			y = y - it.gap
			it.r:ClearAllPoints()
			it.r:SetPoint("TOPLEFT", p, "TOPLEFT", it.x, y)
			local h = it.h and it.h() or (it.r.GetStringHeight and it.r:GetStringHeight()) or 12
			if it.r.SetHeight and it.h then it.r:SetHeight(h) end
			y = y - h
		end
	end
	local function refresh()
		local on = ns.RecordingOn()
		master:SetChecked(on)
		for key, cb in pairs(boxes) do
			cb:SetChecked(ns.GroupOn(key)); cb:SetEnabled(on)
			cb.label:SetFontObject(on and "GameFontHighlight" or "GameFontDisable")
		end
		for _, h in ipairs(heads) do h:SetFontObject(on and "GameFontNormal" or "GameFontDisable") end
	end
	master:SetScript("OnClick", function(self) ns.SetRecording(self:GetChecked()); refresh() end)
	p:SetScript("OnShow", function()
		refresh(); layout()
		-- (text heights are exact only once drawn: once more on the next frame)
		C_Timer.After(0, layout)
	end)
	return p
end

local function register()
	if category then return end
	local p = build()
	if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
		category = Settings.RegisterCanvasLayoutCategory(p, NAME)
		Settings.RegisterAddOnCategory(category)
	elseif InterfaceOptions_AddCategory then
		InterfaceOptions_AddCategory(p)
		category = p
	end
end

-- (the game's options can not be opened by an addon in combat - "interface action failed": then right after it)
local afterFight
function ns.OpenSettings()
	if InCombatLockdown and InCombatLockdown() then
		if not afterFight then
			afterFight = CreateFrame("Frame")
			afterFight:SetScript("OnEvent", function(self)
				self:UnregisterEvent("PLAYER_REGEN_ENABLED")
				ns.OpenSettings()
			end)
		end
		afterFight:RegisterEvent("PLAYER_REGEN_ENABLED")
		ns.Print(L["The options open after the fight."])
		return
	end
	register()
	if Settings and Settings.OpenToCategory and category and category.GetID then
		Settings.OpenToCategory(category:GetID())
	elseif InterfaceOptionsFrame_OpenToCategory and category then
		InterfaceOptionsFrame_OpenToCategory(category)
		InterfaceOptionsFrame_OpenToCategory(category)
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", register)

-- dev/Names.lua (development only) - /m4-recorder dev names: asks the client for names in the game's language and keeps them in madefour_recorder_db:
--   questNames[id]  quests (madefour_recorder_quest_ids)  C_QuestLog.GetTitleForQuestID / RequestLoadQuestByID
--   itemNames[id]   items  (madefour_recorder_item_ids)   C_Item.GetItemNameByID / RequestLoadItemDataByID
--   npcNames[id]    NPCs   (madefour_recorder_npc_ids)    the first line of the creature's tooltip (unit hyperlink)
-- Written on /reload or logout. The server answers only part of a burst: unanswered ids are asked again, in up to
-- PASSES passes per kind, until none is left or a pass brings nothing new. Known names are skipped.
local _, ns = ...

local PER_TICK, TICK, WAIT, PASSES = 8, 0.1, 8, 6

local tip = CreateFrame("GameTooltip", "madefour_recorder_nametip", nil, "GameTooltipTemplate")
tip:SetOwner(WorldFrame, "ANCHOR_NONE")
local function npcName(id)
	local link = ("unit:Creature-0-0-0-0-%d-0000000000"):format(id)
	-- the client's tooltip data without a frame, where it has it
	if C_TooltipInfo and C_TooltipInfo.GetHyperlink then
		local ok, data = pcall(C_TooltipInfo.GetHyperlink, link)
		local line = ok and type(data) == "table" and data.lines and data.lines[1]
		local t = line and line.leftText
		if issecretvalue and issecretvalue(t) then t = nil end
		if type(t) == "string" and t ~= "" and t ~= RETRIEVING_DATA then return t end
	end
	tip:SetOwner(WorldFrame, "ANCHOR_NONE")   -- each time: a hidden tooltip loses its owner
	tip:ClearLines()
	tip:SetHyperlink(link)
	local t = _G["madefour_recorder_nametipTextLeft1"] and _G["madefour_recorder_nametipTextLeft1"]:GetText()
	if t and t ~= "" and t ~= RETRIEVING_DATA then return t end
end

local KINDS = {
	{ key = "questNames", ids = function() return madefour_recorder_quest_ids end, label = "Quests",
	  get = function(id) local t = C_QuestLog.GetTitleForQuestID(id); if t and t ~= "" then return t end end,
	  ask = function(id) C_QuestLog.RequestLoadQuestByID(id) end },
	{ key = "itemNames", ids = function() return madefour_recorder_item_ids end, label = "Gegenstände",
	  get = function(id) local t = C_Item.GetItemNameByID(id); if t and t ~= "" then return t end end,
	  ask = function(id) C_Item.RequestLoadItemDataByID(id) end },
	{ key = "npcNames", ids = function() return madefour_recorder_npc_ids end, label = "NPCs",
	  get = npcName, ask = function(id) npcName(id) end },
}

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

local function runKind(k, done)
	local db = madefour_recorder_db[k.key]
	local pending, pass, before = {}, 0, count(db)
	local function store(id)
		local t = k.get(id)
		if t then db[id] = t; pending[id] = nil; return true end
		return false
	end
	local ids = {}
	for _, id in ipairs(k.ids() or {}) do if not db[id] then ids[#ids + 1] = id end end
	print(("|cff7ab8ffmade four Recorder|r: %s: %d schon da, frage %d ab ..."):format(k.label, before, #ids))
	local runPass
	local function afterPass()
		for pid in pairs(pending) do store(pid) end
		local have, miss = count(db), count(pending)
		print(("|cff7ab8ffmade four Recorder|r: %s Durchgang %d: %d Namen, %d offen"):format(k.label, pass, have, miss))
		if miss > 0 and pass < PASSES and have > before then
			before = have
			local rest = {}
			for pid in pairs(pending) do rest[#rest + 1] = pid end
			table.sort(rest)
			runPass(rest)
		else
			done(have, miss)
		end
	end
	runPass = function(list)
		pass = pass + 1
		local pos, ticker = 1, nil
		ticker = C_Timer.NewTicker(TICK, function()
			for _ = 1, PER_TICK do
				local id = list[pos]
				if not id then ticker:Cancel(); C_Timer.After(WAIT, afterPass); return end
				pos = pos + 1
				if not store(id) then pending[id] = true; k.ask(id) end
			end
		end)
	end
	if #ids == 0 then done(before, 0) else runPass(ids) end
end

local function start()
	madefour_recorder_db = madefour_recorder_db or {}
	for _, k in ipairs(KINDS) do madefour_recorder_db[k.key] = madefour_recorder_db[k.key] or {} end
	local i = 0
	local function nextKind()
		i = i + 1
		local k = KINDS[i]
		if not k then
			madefour_recorder_db.questNamesAt = date("%Y-%m-%d %H:%M:%S")
			madefour_recorder_db.questNamesLocale = GetLocale()
			print("|cff7ab8ffmade four Recorder|r: fertig. Jetzt /reload (schreibt die Namen auf die Platte).")
			return
		end
		runKind(k, function(have, miss)
			print(("|cff7ab8ffmade four Recorder|r: %s fertig: %d Namen, %d ohne Antwort"):format(k.label, have, miss))
			nextKind()
		end)
	end
	nextKind()
end


ns.DevCommand("names", "ask the client for quest, item and NPC names in its language (dev/QuestIds.lua)", start)

-- record/Groups.lua: whether the Recorder records at all (the master switch) and what, in groups the player switches on
-- and off (Options › AddOns › made four Recorder, ui/Settings.lua). A switched-off group is not recorded at all. Login / logout ("in", "out") and the
-- client's secret values ("sec") are always kept: without them the rest cannot be read. All groups are on by default.
local _, ns = ...
local L = ns.L

ns.GROUPS = {
	{ key = "ways", label = L["Ways and places"], tip = L["Positions while moving, zones entered, flights, hearthstone."],
		kinds = { "pos", "zone", "fly", "hearth", "bind" } },
	{ key = "fights", label = L["Fights and kills"], tip = L["Fights, kills, dungeon bosses and what enemies cast there, rest after a fight, deaths, experience, level-ups."],
		kinds = { "fight", "kill", "boss", "ncast", "regen", "death", "rez", "xp", "lvl" } },
	{ key = "loot", label = L["Loot and gold"], tip = L["What you loot, and gold you win or spend."],
		kinds = { "loot", "gold" } },
	{ key = "quests", label = L["Quests"], tip = L["Quests taken, their progress, turned in, abandoned, and offered by NPCs."],
		kinds = { "qa", "qp", "qt", "qx", "qo", "qd" } },
	{ key = "world", label = L["World"], tip = L["NPCs seen and their respawns, vendors, trainers, flight masters, dialogs."],
		kinds = { "npc", "resp", "gos", "role", "vend", "train", "fp" } },
	{ key = "texts", label = L["Game texts"], tip = L["Quest, item, NPC and object texts in your game's language."],
		kinds = { "qtx", "item", "npcd", "objd" } },
	{ key = "char", label = L["Character"], tip = L["Your stats, reputation, skills, spells learned, eating and drinking, time away, casts."],
		kinds = { "ps", "rep", "skill", "learn", "eat", "afk", "cast" } },
	{ key = "perf", label = L["Addon performance"], tip = L["How much time per frame and memory our addons take, frame rate and latency – every 5 minutes, so we can keep them light."],
		kinds = { "perf" } },
	{ key = "errors", label = L["Addon errors"], tip = L["Lua errors and blocked actions of our addons, with the addon version – so we can fix them fast. Other addons are not looked at."],
		kinds = { "err", "blocked", "errsum" } },
}
-- the options page shows the groups in three sections
ns.SECTIONS = {
	{ label = L["Gameplay"], groups = { "ways", "fights", "loot", "quests" } },
	{ label = L["Game world"], groups = { "world", "texts" } },
	{ label = L["Your character"], groups = { "char" } },
	{ label = L["Technology"], groups = { "perf", "errors" } },
}
local groupOf = {}
for _, g in ipairs(ns.GROUPS) do for _, k in ipairs(g.kinds) do groupOf[k] = g.key end end

local function off() return type(madefour_recorder_db) == "table" and madefour_recorder_db.off or nil end

-- is this group recorded? (on unless the player switched it off)
function ns.GroupOn(key)
	local o = off()
	return not (o and o[key])
end
function ns.SetGroup(key, on)
	madefour_recorder_db = type(madefour_recorder_db) == "table" and madefour_recorder_db or {}
	madefour_recorder_db.off = madefour_recorder_db.off or {}
	madefour_recorder_db.off[key] = (not on) or nil
end
-- the master switch: recording on at all? (on unless the player switched it off)
function ns.RecordingOn()
	return not (type(madefour_recorder_db) == "table" and madefour_recorder_db.paused)
end
function ns.SetRecording(on)
	madefour_recorder_db = type(madefour_recorder_db) == "table" and madefour_recorder_db or {}
	madefour_recorder_db.paused = (not on) or nil
end

-- is this kind of event recorded? Nothing while recording is off; else kinds in no group (in, out, sec) always,
-- the others when their group is on
function ns.KindOn(kind)
	if not ns.RecordingOn() then return false end
	local g = groupOf[kind]
	return g == nil or ns.GroupOn(g)
end

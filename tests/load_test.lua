-- luajit tests/load_test.lua: loads made four Data and the Recorder against a stubbed game (unknown API returns
-- nothing), logs in, and checks that recorded events reach Data - also the hearth event, sent once its cooldown is read
local frames = {}
local function stubFrame()
	local f = { scripts = {}, events = {}, _shown = true }
	setmetatable(f, { __index = function(t, k)
		if type(k) == "string" and k:match("^[a-z_]") then return nil end
		return function() return nil end
	end })
	f.RegisterEvent = function(self, e) self.events[e] = true end
	f.RegisterUnitEvent = function(self, e) self.events[e] = true end
	f.SetScript = function(self, k, fn) self.scripts[k] = fn end
	f.CreateFontString = function() return stubFrame() end
	f.CreateTexture = function() return stubFrame() end
	f.IsShown = function(self) return self._shown end
	f.Show = function(self) self._shown = true end
	f.Hide = function(self) self._shown = false end
	f.GetText = function() return "" end
	frames[#frames + 1] = f
	return f
end
-- anything the game has and the stubs do not: callable, indexable, returns nothing
local anything
anything = setmetatable({}, { __call = function() return nil end, __index = function() return anything end })
setmetatable(_G, { __index = function(_, k)
	if type(k) == "string" and k:match("^madefour_") then return nil end   -- (our own globals: really unset)
	return anything
end })
CreateFrame = function() return stubFrame() end
UnitFullName = function() return "Tyra", "Forever" end
GetRealmName = function() return "Forever" end
GetServerTime = function() return 1796800000 end
GetTime = function() return 1000 end
GetLocale = function() return "deDE" end
date, time = os.date, os.time
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
local timers = {}
C_Timer = { After = function(_, fn) timers[#timers + 1] = fn end, NewTicker = function() return { Cancel = function() end } end }
local function runTimers() local t = timers; timers = {}; for _, fn in ipairs(t) do pcall(fn) end end
local handler = function(e) end
geterrorhandler = function() return handler end
seterrorhandler = function(fn) handler = fn end
debugstack = function() return "Interface/AddOns/madefour-recorder/record/X.lua:1: in function" end
issecretvalue = function() return false end
hooksecurefunc = function() end
C_Container = { GetItemCooldown = function() return 1000, 3600, 1 end }
GetBindLocation = function() return "Orgrimmar" end
UnitLevel, UnitXP, UnitXPMax = function() return 30 end, function() return 10 end, function() return 100 end
SlashCmdList = {}
local function load(dir, toc, name)
	local ns = {}
	for line in io.lines(dir .. "/" .. toc) do
		if not line:match("^#") and line:match("%S") then
			local f = dir .. "/" .. line:gsub("\\", "/"):gsub("%s+$", "")
			local chunk = assert(loadfile(f))
			chunk(name, ns)
		end
	end
	return ns
end
load("../madefour-data", "madefour-data.toc", "madefour-data")
local ns = load(".", "madefour-recorder.toc", "madefour-recorder")
local function fire(event, ...)
	for _, f in ipairs(frames) do
		if f.scripts.OnEvent and f.events[event] then pcall(f.scripts.OnEvent, f, event, ...) end
	end
end
ns.Record({ e = "kill", id = 1 })
local before = rawget(_G, "madefour_data_db")
assert(before == nil or not (before.chars and before.chars["Forever-Tyra"] and before.chars["Forever-Tyra"].recorder), "nothing before login")
fire("PLAYER_LOGIN")
runTimers()
ns.Record({ e = "kill", id = 3098, l = 2 })
local box = madefour_data_db.chars["Forever-Tyra"].recorder
assert(box and #box.events >= 1, "a kill reached Data")
local kill
for _, ev in ipairs(box.events) do if ev.e == "kill" then kill = ev end end
assert(kill and kill.id == 3098 and kill.s and kill.t, "the kill as a flat event with s and t")
-- hearth: sent once the cooldown was read, with sp and cd
fire("UNIT_SPELLCAST_SUCCEEDED", "player", "guid", 8690)
runTimers()
local hearth
for _, ev in ipairs(box.events) do if ev.e == "hearth" then hearth = ev end end
assert(hearth and hearth.sp == 8690 and hearth.to == "Orgrimmar", "hearth event reached Data")
assert(type(madefour_recorder_db) == "table", "own saved variables")
-- a group switched off: its kinds are not recorded; recording off: nothing at all
local n0 = #box.events
ns.SetGroup("fights", false)
ns.Record({ e = "kill", id = 1 })
ns.Record({ e = "zone", m = 1 })
assert(#box.events == n0 + 1 and box.events[#box.events].e == "zone", "fights off, ways still on")
ns.SetGroup("fights", true)
ns.SetRecording(false)
ns.Record({ e = "zone", m = 2 }); ns.Record({ e = "in", v = "x" })
assert(#box.events == n0 + 1, "recording off: nothing, not even in/out")
ns.SetRecording(true)
-- dungeon bosses (record/Dungeons.lua): in a 5-player instance a boss fight and the casts of hostile NPCs, once each
strsplit = rawget(_G, "strsplit") or function(sep, str)
	local out = {}
	for part in (str .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do out[#out + 1] = part end
	return unpack(out)
end
local unitGUID = { boss1 = "Creature-0-1-33-1-4275-0001", target = "Creature-0-1-33-1-4275-0001",
	nameplate3 = "Creature-0-1-33-1-3866-0002", party1 = "Player-1-0001" }
IsInInstance = function() return true, "party" end
GetInstanceInfo = function() return "Burg Schattenfang", "party", 1, "Normal", 5, 0, false, 33 end
UnitGUID = function(u) return unitGUID[u] end
UnitCanAttack = function(_, u) return u ~= "party1" end
fire("PLAYER_ENTERING_WORLD")
fire("ENCOUNTER_START", 604, "Archmage Arugal", 1, 5)
fire("UNIT_SPELLCAST_START", "boss1", "c1", 7588)
fire("UNIT_SPELLCAST_START", "target", "c2", 7588)          -- (the same NPC and spell: once)
fire("UNIT_SPELLCAST_CHANNEL_START", "nameplate3", "c3", 7621)
fire("UNIT_SPELLCAST_START", "party1", "c4", 133)           -- (a group member: not recorded)
fire("ENCOUNTER_END", 604, "Archmage Arugal", 1, 5, 1)
local boss, casts = nil, {}
for _, ev in ipairs(box.events) do
	if ev.e == "boss" then boss = ev end
	if ev.e == "ncast" then casts[#casts + 1] = ev end
end
assert(boss and boss.enc == 604 and boss.ids == "4275" and boss.ok == 1 and boss.inst == 33, "boss fight recorded")
assert(#casts == 2 and casts[1].id == 4275 and casts[1].sp == 7588 and casts[1].boss == 1
	and casts[2].id == 3866 and casts[2].ch == 1 and not casts[2].boss, "enemy casts once per NPC and spell")
IsInInstance = function() return false end
fire("ZONE_CHANGED_NEW_AREA")
fire("UNIT_SPELLCAST_START", "nameplate3", "c5", 999)
for _, ev in ipairs(box.events) do assert(not (ev.e == "ncast" and ev.sp == 999), "outside dungeons: no casts") end
SlashCmdList.MADEFOURRECORDER("")
SlashCmdList.MADEFOURRECORDER("dev")
SlashCmdList.MADEFOURRECORDER("overlay")   -- (the panel builds and fills once)
print("recorder load ok: " .. #box.events .. " events in Data")

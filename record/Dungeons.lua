-- record/Dungeons.lua: dungeon bosses for the made four app's dungeon book - which NPCs are a dungeon's bosses and what
-- the enemies there cast. What a boss drops comes with the "loot" events already (id = the boss's NPC id).
--   { e = "boss", enc = encounter id, n = encounter name, ids = "4275,4279" (NPC ids of the boss units), ok = 1 | 0,
--     d = fight time s, inst = instance id, df = difficulty id, m }
--       one per boss fight: at ENCOUNTER_END, or - a client without encounter events - at the fight's end when boss
--       units were engaged (then ok is not known)
--   { e = "ncast", id = NPC id, sp = spell id, ch = 1 (a channel), boss = 1 (a boss unit), inst = instance id }
--       a spell a hostile NPC began or cast in a dungeon, once per NPC and spell this session
-- Only in 5-player instances. The combat log is closed to addons on this client: casts come from the units' own cast
-- events (target, focus, mouseover, boss frames, nameplates). Secret values are never used.
local _, ns = ...
local secret, guidKind = ns.Secret, ns.GuidKind

local DG = { on = false, seen = {}, nSeen = 0, boss = {} }
local cur   -- the boss fight under way: { t0, enc, n, ids = { [npc] = true } }

local function instance()
	local _, _, df, _, _, _, _, id = GetInstanceInfo()
	return id, df
end

local function update()
	local inInst, kind = IsInInstance()
	DG.on = (not secret(inInst)) and inInst and kind == "party" or false
	if not DG.on then cur = nil end
end

local function npcOf(unit)
	local g = UnitGUID(unit)
	if not g or secret(g) then return end
	local kind, id = guidKind(g)
	if kind == "npc" then return id end
end

local function scanBosses()
	for i = 1, 5 do
		local id = npcOf("boss" .. i)
		if id then
			cur = cur or { t0 = GetTime(), ids = {} }
			cur.ids[id] = true
			DG.boss[id] = true
		end
	end
end

local function finish(ok)
	if not cur then return end
	local ids = {}
	for id in pairs(cur.ids) do ids[#ids + 1] = id end
	table.sort(ids)
	if cur.enc or #ids > 0 then
		local inst, df = instance()
		local m = ns.Where()
		ns.Record({ e = "boss", enc = cur.enc, n = cur.n, ids = table.concat(ids, ","), ok = ok,
			d = ns.Round(GetTime() - cur.t0, 1), inst = inst, df = df, m = m })
	end
	cur = nil
end

local function onCast(unit, spellID, channel)
	if not (DG.on and unit and spellID) or secret(spellID) or secret(unit) then return end
	if unit == "player" or unit == "pet" or unit:sub(1, 5) == "party" or unit:sub(1, 8) == "partypet" then return end
	local hostile = UnitCanAttack("player", unit)
	if secret(hostile) or not hostile then return end
	local id = npcOf(unit)
	if not id then return end
	local key = id .. ":" .. spellID
	if DG.seen[key] then return end
	DG.seen[key] = true
	DG.nSeen = DG.nSeen + 1
	if DG.nSeen > 2000 then wipe(DG.seen); DG.nSeen = 0 end
	local isBoss = DG.boss[id] or unit:sub(1, 4) == "boss"
	ns.Record({ e = "ncast", id = id, sp = spellID, ch = channel and 1 or nil, boss = isBoss and 1 or nil, inst = (instance()) })
end

local H = {
	PLAYER_ENTERING_WORLD = update,
	ZONE_CHANGED_NEW_AREA = update,
	ENCOUNTER_START = function(enc, name)
		if not DG.on then return end
		cur = { t0 = GetTime(), ids = {}, enc = (not secret(enc)) and enc or nil, n = (not secret(name)) and name or nil }
		scanBosses()
	end,
	ENCOUNTER_END = function(_, _, _, _, success)
		if not DG.on then return end
		scanBosses()
		finish((not secret(success)) and (success == 1 and 1 or 0) or nil)
	end,
	INSTANCE_ENCOUNTER_ENGAGE_UNIT = function() if DG.on then scanBosses() end end,
	-- (no encounter events: the fight with boss units ends with the player's fight)
	PLAYER_REGEN_ENABLED = function() if cur and not cur.enc then finish(nil) end end,
	UNIT_SPELLCAST_START = function(unit, _, spellID) onCast(unit, spellID) end,
	UNIT_SPELLCAST_SUCCEEDED = function(unit, _, spellID) onCast(unit, spellID) end,
	UNIT_SPELLCAST_CHANNEL_START = function(unit, _, spellID) onCast(unit, spellID, true) end,
}
local f = CreateFrame("Frame")
-- (one by one under pcall: a client may not know an event)
for ev in pairs(H) do pcall(f.RegisterEvent, f, ev) end
f:SetScript("OnEvent", function(_, ev, ...)
	local h = H[ev]
	if h then h(...) end
end)
ns.DungeonRec = DG   -- (tests)

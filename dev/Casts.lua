-- dev/Casts.lua (development only): records the player's own casts (read-only), to measure how long gathering a quest
-- object or opening something really takes on WoW Forever: spell ID and name, the cast time the
-- client reports (UnitCastingInfo), how it ended, and the object under the mouse when it started.
-- Saved in madefour_recorder_db.casts (written on /reload or logout). Recorded quietly; the chat line per
-- cast only with "/m4-recorder dev casts" (madefour_recorder_db.castChat), otherwise every spell would print one.

local f = CreateFrame("Frame")
local current

local function now() return GetTimePreciseSec and GetTimePreciseSec() or GetTime() end

f:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
f:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
f:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "player")
f:RegisterUnitEvent("UNIT_SPELLCAST_FAILED", "player")
f:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
f:SetScript("OnEvent", function(_, event, unit, castGUID, spellID)
	madefour_recorder_db = madefour_recorder_db or {}
	madefour_recorder_db.casts = madefour_recorder_db.casts or {}
	if event == "UNIT_SPELLCAST_START" then
		local name, _, _, startMs, endMs = UnitCastingInfo("player")
		local tip = GameTooltipTextLeft1 and GameTooltipTextLeft1:GetText()
		current = {
			guid = castGUID, spell = spellID, name = name or (GetSpellInfo and GetSpellInfo(spellID)),
			castMs = (startMs and endMs) and (endMs - startMs) or nil,
			object = tip, target = UnitName("target"), at = date("%H:%M:%S"), t0 = now(),
			map = C_Map.GetBestMapForUnit("player"),
		}
	elseif current and castGUID == current.guid then
		if event == "UNIT_SPELLCAST_SUCCEEDED" or event == "UNIT_SPELLCAST_INTERRUPTED" or event == "UNIT_SPELLCAST_FAILED" then
			current.result = event:gsub("UNIT_SPELLCAST_", ""):lower()
			current.realMs = math.floor((now() - current.t0) * 1000 + 0.5)
			current.t0 = nil
			table.insert(madefour_recorder_db.casts, current)
			if #madefour_recorder_db.casts > 500 then table.remove(madefour_recorder_db.casts, 1) end
			if madefour_recorder_db.castChat then
				print(("|cff7ab8ffmade four Recorder|r cast: %s (%s) %s ms, %s"):format(tostring(current.name), tostring(current.spell),
					tostring(current.castMs), current.result))
			end
			current = nil
		end
	end
end)

local _, ns = ...
ns.DevCommand("casts", "a chat line for every own cast on / off", function()
	madefour_recorder_db = madefour_recorder_db or {}
	madefour_recorder_db.castChat = not madefour_recorder_db.castChat or nil
	ns.Print("casts: " .. (madefour_recorder_db.castChat and "on" or "off"))
end)

-- core/Slash.lua: /m4-recorder - the options page; /m4-recorder status - what waits for the sync; /m4-recorder dev
-- <command> for development (dev/, left out of releases: there "dev" only says it is not available), among them
-- "overlay", the live panel (dev/Overlay.lua).
local _, ns = ...
local L = ns.L

SLASH_MADEFOURRECORDER1 = "/m4-recorder"
SlashCmdList.MADEFOURRECORDER = function(msg)
	local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
	cmd = (cmd or ""):lower()
	if cmd == "dev" then
		local name, args = (rest or ""):match("^(%S*)%s*(.-)$")
		local c = ns.dev[(name or ""):lower()]
		if c then c.fn(args) return end
		if next(ns.dev) == nil then ns.Print(L["Development commands are not part of this version."]) return end
		local names = {}
		for n, d in pairs(ns.dev) do names[#names + 1] = "  /m4-recorder dev " .. n .. " – " .. d.help end
		table.sort(names)
		ns.Print(L["Development commands:"] .. "\n" .. table.concat(names, "\n"))
		return
	end
	-- (a development command named directly, "/m4-recorder overlay", where the version has it)
	if ns.dev[cmd] then ns.dev[cmd].fn(rest) return end
	if cmd ~= "status" then ns.OpenSettings() return end
	-- the state: what waits for this character, and whether the automatic sync is allowed
	local D = madefour_data
	local box = D and D.CharKey() and madefour_data_db and madefour_data_db.chars and madefour_data_db.chars[D.CharKey()]
	local rec = box and box.recorder
	local n = rec and #(rec.events or {}) or 0
	ns.Print(L["%d events recorded on this computer, waiting to be synced. Automatic sync: %s."]:format(n,
		(D and D.Allowed("recorder", "x")) and L["on"] or L["off"]))
end

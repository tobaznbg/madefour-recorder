-- dev/Overlay.lua (development only): /m4-recorder dev overlay - a small movable panel, refreshed every second while
-- it is shown: per made four addon its time per frame (recent, worst) and memory, all addons against the game, frame
-- rate and latency; the Recorder itself: recording on, quiet (raid), events per minute, the last event, what waits in
-- made four Data and whether the sync is allowed. Position and shown state are kept (madefour_recorder_db.overlay).
-- Memory is measured only every MEM_EVERY seconds: UpdateAddOnMemoryUsage walks the memory of every loaded addon and
-- takes tens of milliseconds with large addon sets - once a second it was a stutter of its own.
local _, ns = ...
local L = ns.L

local panel, lines, ticker, history = nil, nil, nil, {}
local MEM_EVERY, memAt = 15, nil

local function ours()
	local out = {}
	local n = (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns()) or (GetNumAddOns and GetNumAddOns()) or 0
	local info = (C_AddOns and C_AddOns.GetAddOnInfo) or GetAddOnInfo
	local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
	for i = 1, n do
		local name = info and info(i)
		if name and loaded and loaded(i) and (name:find("^madefour%-")) then out[#out + 1] = name end
	end
	table.sort(out)
	return out
end

local function color(ms)   -- green / yellow / red by time per frame
	if ms >= 1 then return "|cffff5a4a" elseif ms >= 0.3 then return "|cffffd100" end
	return "|cff34c759"
end

local function refresh()
	local P, M = C_AddOnProfiler, Enum and Enum.AddOnProfilerMetric
	local now = GetTime()
	if UpdateAddOnMemoryUsage and (not memAt or now - memAt >= MEM_EVERY) then
		memAt = now
		pcall(UpdateAddOnMemoryUsage)
	end
	local out = {}
	for _, name in ipairs(ours()) do
		local short = name:gsub("^madefour%-", "")
		local r, p = 0, 0
		if P and M and P.GetAddOnMetric then r, p = P.GetAddOnMetric(name, M.RecentAverageTime) or 0, P.GetAddOnMetric(name, M.PeakTime) or 0 end
		local kb = GetAddOnMemoryUsage and GetAddOnMemoryUsage(name) or 0
		out[#out + 1] = ("%-10s %s%.3f|r ms  max %.1f  %s"):format(short, color(r), r, p,
			kb >= 1024 and ("%.1f MB"):format(kb / 1024) or ("%.0f KB"):format(kb))
	end
	if P and M and P.GetOverallMetric then
		out[#out + 1] = L["Addons %.2f ms  ·  game %.2f ms"]:format(P.GetOverallMetric(M.RecentAverageTime) or 0,
			P.GetApplicationMetric and P.GetApplicationMetric(M.RecentAverageTime) or 0)
	end
	local _, _, home, world = GetNetStats()
	out[#out + 1] = ("%.0f fps  ·  %d / %d ms"):format(GetFramerate and GetFramerate() or 0, home or 0, world or 0)
	-- the Recorder: events per minute from the last 60 s
	local st = ns.stats or { n = 0 }
	history[#history + 1] = { t = now, n = st.n }
	while #history > 1 and now - history[1].t > 60 do table.remove(history, 1) end
	local span = now - history[1].t
	local perMin = span > 5 and (st.n - history[1].n) * 60 / span or 0
	local state = not ns.RecordingOn() and ("|cffff5a4a" .. L["off"] .. "|r") or ((ns.Quiet and ns.Quiet()) and ("|cffffd100" .. L["quiet (raid / PvP)"] .. "|r") or ("|cff34c759" .. L["on"] .. "|r"))
	out[#out + 1] = L["Recorder %s  ·  %.0f/min  ·  %d this session"]:format(state, perMin, st.n)
	if st.last then out[#out + 1] = L["last: %s, %ds ago"]:format(st.last, math.floor(now - (st.at or now))) end
	local es = ns.errStats
	if es and es.n > 0 then
		out[#out + 1] = "|cffff5a4a" .. L["Errors: %d"]:format(es.n) .. "|r  " .. tostring(es.lastAddon or ""):gsub("^madefour%-", "")
			.. ": " .. tostring(es.last or ""):gsub("^.-:%d+: ", ""):sub(1, 60)
	end
	local D, char = madefour_data, madefour_data and madefour_data.CharKey()
	local box = char and madefour_data_db and madefour_data_db.chars and madefour_data_db.chars[char]
	local waiting = box and box.recorder and #(box.recorder.events or {}) or 0
	out[#out + 1] = L["Data: %d waiting  ·  sync %s"]:format(waiting,
		(D and D.Allowed("recorder", "x")) and ("|cff34c759" .. L["on"] .. "|r") or ("|cffff9a3c" .. L["off"] .. "|r"))
	lines:SetText(table.concat(out, "\n"))
	panel:SetHeight(lines:GetStringHeight() + 34)
end

local function build()
	panel = CreateFrame("Frame", "madefour_recorder_overlay", UIParent, "BackdropTemplate")
	panel:SetSize(300, 120)
	panel:SetFrameStrata("MEDIUM")
	panel:SetClampedToScreen(true)
	panel:SetMovable(true); panel:EnableMouse(true); panel:RegisterForDrag("LeftButton")
	if panel.SetBackdrop then
		panel:SetBackdrop({ bgFile = "Interface/Buttons/WHITE8X8", edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
			edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
		panel:SetBackdropColor(0.03, 0.03, 0.05, 0.85)
		panel:SetBackdropBorderColor(0.4, 0.4, 0.45, 0.9)
	end
	local db = madefour_recorder_db
	db.overlay = db.overlay or {}
	local pos = db.overlay
	panel:SetPoint(pos.point or "TOPLEFT", UIParent, pos.point or "TOPLEFT", pos.x or 20, pos.y or -200)
	panel:SetScript("OnDragStart", panel.StartMoving)
	panel:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		local point, _, _, x, y = self:GetPoint()
		pos.point, pos.x, pos.y = point, x, y
	end)
	local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	title:SetPoint("TOPLEFT", 10, -8); title:SetText("made four Recorder")
	lines = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	lines:SetPoint("TOPLEFT", 10, -24); lines:SetWidth(282); lines:SetJustifyH("LEFT"); lines:SetSpacing(2)
	panel:SetScript("OnShow", function() refresh(); ticker = C_Timer.NewTicker(1, refresh) end)
	panel:SetScript("OnHide", function() if ticker then ticker:Cancel(); ticker = nil end end)
	panel:Hide()
end

local function show(on)
	if not panel then build() end
	madefour_recorder_db.overlay.shown = on or nil
	if on then panel:Show() else panel:Hide() end
end

local function toggle()
	madefour_recorder_db = madefour_recorder_db or {}
	show(not (panel and panel:IsShown()))
end
ns.DevCommand("overlay", "live panel: time per frame, memory, fps, latency, what is recorded", toggle)

-- shown again after a /reload when it was open
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	local db = type(madefour_recorder_db) == "table" and madefour_recorder_db or nil
	if db and db.overlay and db.overlay.shown then C_Timer.After(2, function() show(true) end) end
end)

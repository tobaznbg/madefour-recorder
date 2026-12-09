-- record/Perf.lua: how the made four addons perform on this computer, as the game measures it - for our own operations
-- (which version costs how much, on which machines, in which situations). Every 5 minutes and at logout one event:
--   { e = "perf", ad = { { n = addon, v = its version, r = ms per frame recent, s = since login, p = worst frame ms, c5 = frames over
--     5 ms, kb = memory (only in the logout sample) }, ... }, all = all addons ms, app = the game ms, fps, lh = latency home ms, lw = world ms,
--     q = true in a raid / battleground / arena, last = true at logout,
--     f = frames since the previous sample, dt = its seconds, fs = frames since login, dts = its seconds }
-- (c5 counts since login: with fs it gives the share of slow frames. Counting frames needs one addition per frame -
-- the only OnUpdate of the Recorder, nanoseconds.)
-- Group "perf" (record/Groups.lua): the player can switch it off. Recorded in raids too (that is where it matters).
-- Memory (kb) only at logout: UpdateAddOnMemoryUsage walks the memory of every loaded addon and takes tens of
-- milliseconds with large addon sets - every 5 minutes that was a stutter caused by the measurement itself.
local _, ns = ...

local EVERY = 300

-- the frame counter (see above)
local frames, loginAt, prevFrames, prevAt = 0, nil, 0, nil
local counter = CreateFrame("Frame")
counter:SetScript("OnUpdate", function() frames = frames + 1 end)

local function round(v, n) local m = 10 ^ (n or 3) return math.floor((tonumber(v) or 0) * m + 0.5) / m end

local function ours()
	local out = {}
	local n = (C_AddOns and C_AddOns.GetNumAddOns and C_AddOns.GetNumAddOns()) or (GetNumAddOns and GetNumAddOns()) or 0
	local info = (C_AddOns and C_AddOns.GetAddOnInfo) or GetAddOnInfo
	local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
	for i = 1, n do
		local name = info and info(i)
		if name and loaded and loaded(i) and (name:find("^madefour%-")) then out[#out + 1] = name end
	end
	return out
end

local function sample(last)
	local P, M = C_AddOnProfiler, Enum and Enum.AddOnProfilerMetric
	if last and UpdateAddOnMemoryUsage then pcall(UpdateAddOnMemoryUsage) end
	local ad = {}
	for _, name in ipairs(ours()) do
		local a = { n = name, v = ns.AddonVersion(name) }
		if P and M and P.GetAddOnMetric then
			a.r = round(P.GetAddOnMetric(name, M.RecentAverageTime))
			a.s = round(P.GetAddOnMetric(name, M.SessionAverageTime))
			a.p = round(P.GetAddOnMetric(name, M.PeakTime), 1)
			a.c5 = P.GetAddOnMetric(name, M.CountTimeOver5Ms)
		end
		if last and GetAddOnMemoryUsage then a.kb = math.floor((GetAddOnMemoryUsage(name) or 0) + 0.5) end
		ad[#ad + 1] = a
	end
	local now = GetTime()
	local ev = { e = "perf", ad = ad, q = ns.Quiet and ns.Quiet() or nil, last = last or nil,
		f = frames - prevFrames, dt = prevAt and round(now - prevAt, 0) or nil, fs = frames, dts = loginAt and round(now - loginAt, 0) or nil }
	prevFrames, prevAt = frames, now
	if P and M and P.GetOverallMetric and P.GetApplicationMetric then
		ev.all = round(P.GetOverallMetric(M.RecentAverageTime))
		ev.app = round(P.GetApplicationMetric(M.RecentAverageTime))
	end
	ev.fps = GetFramerate and round(GetFramerate(), 0) or nil
	local _, _, home, world = GetNetStats()
	ev.lh, ev.lw = home, world
	ns.Record(ev)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LOGOUT")
f:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_LOGIN" then
		loginAt, prevAt, frames, prevFrames = GetTime(), GetTime(), 0, 0
		C_Timer.NewTicker(EVERY, function() pcall(sample, false) end)
	else
		pcall(sample, true)
	end
end)

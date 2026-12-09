-- record/Errors.lua: Lua errors and blocked actions of OUR addons (madefour-*), so we can fix them fast.
-- The Recorder puts its handler in front of the game's error handler (as BugGrabber does) and hands every error on
-- unchanged: the game's own error display stays as it is. Errors of other addons are not looked at.
--   { e = "err", a = addon folder, v = its version, msg = message (500 chars), st = stack (1500) }   first time a
--     message occurs in this session
--   { e = "blocked", a = addon folder, v = its version, fn = the protected function }   the game blocked an action of ours (taint)
--   { e = "errsum", list = { { a, v, msg (120 chars), n }, ... } }   at logout: how often each error occurred
-- Group "errors" (record/Groups.lua), on by default; kept in raids too.
local _, ns = ...

local MSG, STACK, SHORT = 500, 1500, 120
local seen, order = {}, {}   -- message -> { a, msg, n } for this session
ns.errStats = { n = 0 }      -- the overlay shows these

local function addonOf(text)
	return text and (text:match("AddOns[\\/](madefour%-[%w_%-]+)[\\/]"))
end

local function capture(msg)
	msg = tostring(msg or "")
	local stack = debugstack and debugstack(4, 12, 0) or ""
	local addon = addonOf(msg) or addonOf(stack)
	if not addon then return end
	local st = ns.errStats
	st.n, st.last, st.lastAddon = st.n + 1, msg, addon
	local s = seen[msg]
	if s then s.n = s.n + 1 return end
	s = { a = addon, msg = msg:sub(1, SHORT), n = 1 }
	seen[msg] = s
	order[#order + 1] = s
	ns.Record({ e = "err", a = addon, v = ns.AddonVersion(addon), msg = msg:sub(1, MSG), st = stack:sub(1, STACK) })
end

local busy = false
local prev = geterrorhandler and geterrorhandler()
if seterrorhandler and prev then
	seterrorhandler(function(msg, ...)
		if not busy then   -- (an error inside capture must not loop)
			busy = true
			pcall(capture, msg)
			busy = false
		end
		return prev(msg, ...)
	end)
end

local f = CreateFrame("Frame")
for _, e in ipairs({ "ADDON_ACTION_BLOCKED", "ADDON_ACTION_FORBIDDEN", "PLAYER_LOGOUT" }) do pcall(f.RegisterEvent, f, e) end
f:SetScript("OnEvent", function(_, event, addon, fn)
	if event == "PLAYER_LOGOUT" then
		if #order > 0 then
			local list = {}
			for _, s in ipairs(order) do list[#list + 1] = { a = s.a, v = ns.AddonVersion(s.a), msg = s.msg, n = s.n } end
			ns.Record({ e = "errsum", list = list })
		end
		return
	end
	if type(addon) == "string" and (addon:find("^madefour%-")) then
		ns.errStats.n = ns.errStats.n + 1
		ns.errStats.last, ns.errStats.lastAddon = "blocked: " .. tostring(fn), addon
		ns.Record({ e = "blocked", a = addon, v = ns.AddonVersion(addon), fn = tostring(fn or "?") })
	end
end)

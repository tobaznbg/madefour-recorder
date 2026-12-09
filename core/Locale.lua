-- core/Locale.lua: the texts of made four Recorder in the client's language. The code writes English (L["..."]);
-- locale/<code>.lua (only the client's own language counts) puts the translation next to it; without one the
-- English text shows. Format strings keep their placeholders in the same order.
local _, ns = ...
ns.L = setmetatable({}, { __index = function(_, key) return key end })
ns.LOCALE = GetLocale and GetLocale() or "enUS"
function ns.Translate(code, t)
	if code ~= ns.LOCALE and not (code == "esES" and ns.LOCALE == "esMX") then return end
	for k, v in pairs(t) do rawset(ns.L, k, v) end
end

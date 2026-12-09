-- core/Init.lua: made four Recorder - records what the character really does and hands every event to made four Data,
-- which keeps it on this computer and syncs it only when the player allowed that. Knows no other made four addon.
local ADDON, ns = ...
local meta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
ns.VERSION = meta and meta(ADDON, "Version") or "?"

-- the version of an installed addon (its toc), nil when unknown
function ns.AddonVersion(addon)
	if not (meta and addon) then return nil end
	local ok, v = pcall(meta, addon, "Version")
	return ok and v or nil
end
function ns.Print(msg) print("|cff7ab8ffmade four Recorder|r: " .. tostring(msg)) end

-- development commands: /m4-recorder dev <name> (the files in dev/, left out of releases)
ns.dev = {}
function ns.DevCommand(name, help, fn) ns.dev[name] = { help = help, fn = fn } end

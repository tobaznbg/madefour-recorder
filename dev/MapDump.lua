-- dev/MapDump.lua (development only): /m4-recorder dev maps writes every map's art layers and tile file ids (C_Map)
-- into madefour_recorder_db.maps, so the analysis tools can extract the same art from the game files. Read-only.
local _, ns = ...
local function DumpMaps()
	local maps = {}
	local count = 0
	for id = 1, 3000 do
		local info = C_Map.GetMapInfo(id)
		if info then
			local entry = { name = info.name, mapType = info.mapType, parent = info.parentMapID }
			local layers = C_Map.GetMapArtLayers(id)
			if layers and layers[1] then
				entry.layers = {}
				for i, l in ipairs(layers) do
					entry.layers[i] = {
						layerWidth = l.layerWidth, layerHeight = l.layerHeight,
						tileWidth = l.tileWidth, tileHeight = l.tileHeight,
						minScale = l.minScale, maxScale = l.maxScale,
						textures = C_Map.GetMapArtLayerTextures(id, i),
					}
				end
			end
			local ok, r = pcall(function()
				local l, rr, t, b = C_Map.GetMapRectOnMap(id, 947)
				return l and { l, rr, t, b } or nil
			end)
			if ok and r then entry.rect947 = r end
			maps[id] = entry
			count = count + 1
		end
	end
	madefour_recorder_db = madefour_recorder_db or {}
	madefour_recorder_db.maps = maps
	madefour_recorder_db.mapsDumpedAt = date("%Y-%m-%d %H:%M:%S")
	print(("|cff7ab8ffmade four Recorder|r: %d maps dumped (art file IDs). /reload writes them."):format(count))
end

local function dumpCmd()
	local ok, err = pcall(DumpMaps)
	if not ok then print("|cff7ab8ffmade four Recorder|r dump failed: " .. tostring(err)) end
end

-- in a cave: indoors, but not in a rest area (a city, an inn) or an instance (Guide.lua caveMode: no way guidance in a
-- quest's cave)

ns.DevCommand("maps", "dump every map's art layers and tile ids (written on /reload)", dumpCmd)

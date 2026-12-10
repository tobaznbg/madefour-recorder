-- German texts of made four Recorder (core/Locale.lua)
local _, ns = ...
ns.Translate("deDE", {
	["Development commands are not part of this version."] = "Entwicklungsbefehle sind in dieser Version nicht enthalten.",
	["Development commands:"] = "Entwicklungsbefehle:",
	["%d events recorded on this computer, waiting to be synced. Automatic sync: %s."] =
		"%d Ereignisse auf diesem Computer aufgezeichnet, warten auf den Abgleich. Automatischer Abgleich: %s.",
	["on"] = "an",
	["off"] = "aus",
	-- groups (record/Groups.lua) and the options page
	["Ways and places"] = "Wege und Orte",
	["Positions while moving, zones entered, flights, hearthstone."] = "Positionen in Bewegung, betretene Zonen, Flüge, Ruhestein.",
	["Fights and kills"] = "Kämpfe und Kills",
	["Fights, kills, dungeon bosses and what enemies cast there, rest after a fight, deaths, experience, level-ups."] = "Kämpfe, Kills, Dungeon-Bosse und was Gegner dort zaubern, Erholung nach dem Kampf, Tode, Erfahrung, Stufenaufstiege.",
	["Loot and gold"] = "Beute und Gold",
	["What you loot, and gold you win or spend."] = "Was du plünderst, und Gold, das du bekommst oder ausgibst.",
	["Quests"] = "Quests",
	["Quests taken, their progress, turned in, abandoned, and offered by NPCs."] = "Angenommene Quests, ihr Fortschritt, Abgaben, Abbrüche und was NPCs anbieten.",
	["World"] = "Welt",
	["NPCs seen and their respawns, vendors, trainers, flight masters, dialogs."] = "Gesehene NPCs und ihr Wiedererscheinen, Händler, Lehrer, Flugmeister, Dialoge.",
	["Game texts"] = "Spieltexte",
	["Quest, item, NPC and object texts in your game's language."] = "Quest-, Gegenstands-, NPC- und Objekttexte in der Sprache deines Spiels.",
	["Character"] = "Charakter",
	["Your stats, reputation, skills, spells learned, eating and drinking, time away, casts."] = "Deine Werte, Ruf, Fertigkeiten, gelernte Zauber, Essen und Trinken, Abwesenheit, Zauber.",
	["Recording"] = "Aufzeichnung",
	["The options open after the fight."] = "Die Optionen öffnen sich nach dem Kampf.",
	["Record on this computer at all. Off: nothing is recorded."] = "Überhaupt auf diesem Computer aufzeichnen. Aus: Es wird nichts aufgezeichnet.",
	["Gameplay"] = "Spielverlauf",
	["Game world"] = "Spielwelt",
	["Your character"] = "Dein Charakter",
	["The Recorder writes down on this computer what your character really does – ways, fights, quests and more. That makes plans and times more accurate. The data stays on your computer; it reaches our cloud only through made four Data, and only if you allowed the automatic sync there."] =
		"Der Recorder schreibt auf diesem Computer mit, was dein Charakter wirklich tut – Wege, Kämpfe, Quests und mehr. Damit werden Pläne und Zeiten genauer. Die Daten bleiben auf deinem Computer; in unsere Cloud gelangen sie nur über made four Data, und nur, wenn du dort den automatischen Abgleich erlaubt hast.",
	["Addon performance"] = "Leistung der Addons",
	["How much time per frame and memory our addons take, frame rate and latency – every 5 minutes, so we can keep them light."] =
		"Wie viel Zeit pro Frame und Speicher unsere Addons brauchen, Bildrate und Latenz – alle 5 Minuten, damit wir sie schlank halten können.",
	["Technology"] = "Technik",
	-- overlay
	["Addons %.2f ms  ·  game %.2f ms"] = "Addons %.2f ms  ·  Spiel %.2f ms",
	["quiet (raid / PvP)"] = "still (Raid/PvP)",
	["Recorder %s  ·  %.0f/min  ·  %d this session"] = "Recorder %s  ·  %.0f/min  ·  %d diese Sitzung",
	["last: %s, %ds ago"] = "zuletzt %s vor %ds",
	["Data: %d waiting  ·  sync %s"] = "Data: %d warten  ·  Abgleich %s",
	["Addon errors"] = "Fehler der Addons",
	["Lua errors and blocked actions of our addons, with the addon version – so we can fix them fast. Other addons are not looked at."] =
		"Lua-Fehler und blockierte Aktionen unserer Addons, mit der Addon-Version – damit wir sie schnell beheben können. Andere Addons werden nicht angesehen.",
	["Errors: %d"] = "Fehler: %d",
})

# made four Recorder

WoW Forever addon: records what your character really does (quests, fights, kills, loot, ways, times, the game's own
texts) on your computer and hands every event to [made four Data](https://github.com/tobaznbg/madefour-data), which
keeps it locally and syncs it with the made four cloud only when the player allowed that. Knows no other made four
addon. Options › AddOns › made four Recorder (or `/m4-recorder`): recording on / off and what is recorded, in groups; `/m4-recorder status` shows what waits for the sync; development commands: `/m4-recorder dev` (among them
`/m4-recorder dev overlay`, a live panel: CPU, memory, fps, latency, what is recorded).

Event kinds and fields: [record/Recorder.lua](record/Recorder.lua) (each kind with its fields where it is sent) and
[record/Groups.lua](record/Groups.lua) (which kinds belong to which group).
Dungeon bosses and what enemies cast in dungeons (for the dungeon book of the made four app):
[record/Dungeons.lua](record/Dungeons.lua).

Tests (LuaJIT, Lua 5.1 like the game): `luajit tests/load_test.lua && python3 tests/locale_check.py && python3 tests/toc_check.py`

# Development tracker

**Phase:** Pre-production and internal core combat test. Downloadable campaign builds: none. Measured human playtime: none.

- **Designed:** 8-chapter campaign spine, Ironhold progression, three different dwarven combat roles, distinct 16-bit silhouette rules and pixel dimensions. Scope targets are not implemented content.
- **Implemented:** Godot 4 project at 640×360 using nearest filtering and integer scaling. Internal lab with checked keyboard/controller bindings, three authored attack profiles, deterministic weight/stamina windows, frontal guard, perfect block, dodge windows and once-per-swing blocking of duplicate hits.
- **Tested:** Godot 4.7.2 headless editor import and project boot, plus 21 combat-model and eight scene checks. Not a physical gamepad, graphical frame-rate, native export or campaign playthrough test.
- **Art intake:** SpriteCook open catalog and licenses checked; one CC0 armour icon imported at original resolution inside a 32 px cell; wider pack compatibility remains under review. Generated three-dwarf lineup is a design reference, not final in-game sprites.
- **Next:** Build the first handcrafted Fallen Gate room, import and inspect production-scale pixel assets, replace the range dummy with the first enemy pattern, and test the initial combat → loot → shortcut loop.

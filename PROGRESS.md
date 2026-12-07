# Development tracker

**Phase:** Internal Fallen Gate play route. Downloadable campaign builds: none. Measured human playtime: none.

- **Designed:** 8-chapter campaign spine, Ironhold progression, three different dwarven combat roles, distinct 16-bit silhouette rules and pixel dimensions. Scope targets are not implemented content.
- **Implemented:** Godot 4 project at 640×360 using nearest filtering and integer scaling. Internal lab with checked keyboard/controller bindings, three authored attack profiles, deterministic weight/stamina windows, frontal guard, perfect block, dodge windows and once-per-swing blocking of duplicate hits.
- **Tested:** Godot 4.7.2 headless editor import and project boot, plus 21 combat-model and eight scene checks. Not a physical gamepad, graphical frame-rate, native export or campaign playthrough test.
- **Art intake:** SpriteCook open catalog and licenses checked; one CC0 armour icon imported at original resolution inside a 32 px cell; wider pack compatibility remains under review. The three-dwarf lineup is a design reference. Borin now has an in-game foot-aligned strip with four directions (east derived) and a south attack pose. It is not a full animation set. The sentinel and 32 px tiles/props are verified CC0 pack imports; visual harmonisation remains in progress.
- **Fallen Gate:** F5 enters the authored courier barracks. The freight winch opens a physical shortcut, the sentinel telegraphs a spear strike and blocks frontal light attacks, and the cache can only be claimed once before returning with forge iron. Stone and closed gates block movement and hits.
- **Tested this batch:** 49 headless assertions across combat model, lab input and authored route; the 20 route assertions include an assisted uninterrupted approach, no-damage guarded duel, cache, and exit. Reviewed three actual 640×360 rendered frames. No human balance/playtime validation or hardware/controller QA.
- **Next:** Give the cache reward a persistent inventory entry and a forge use. Add an equippable weapon sidegrade that alters combat profile, then start Borin’s direction-specific walking and attack cycles.

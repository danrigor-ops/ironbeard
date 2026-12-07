# IRONBEARD: Kingdom Beneath

A dark, top-down dwarven action RPG in Godot 4. Development, not a playable campaign release.

You return from a dangerous expedition with something tangible: an axe you can build around, a forge material that changes your kit, a rescued craftsperson, or a clue to a sealed wing. The eight-chapter campaign and 8–12-hour playtime are targets, not claims about this checkpoint.

## Internal combat lab

Open `project.godot` and press F6 only if the Forge Lab scene is selected, or F5 to start the lab normally. It is a diagnostic stage, not a look at final environments or characters.

| Action | Keyboard | Controller mapping |
| --- | --- | --- |
| Move | WASD | Left stick |
| Light / Heavy | J / K | X / Y |
| Guard / Dodge | L / Space | LB / A |
| Switch profile and reset dummy | Q | Start |

Run `godot --headless --script tests/combat_smoke.gd` for combat-model checks. See [design](GAME_DESIGN.md), [roadmap](ROADMAP.md), [tracker](PROGRESS.md), [asset licences](ASSET_MANIFEST.md), and [QA](QA_REPORT.md).

# IRONBEARD: Kingdom Beneath

A dark, top-down dwarven action RPG in Godot 4. Development, not a playable campaign release.

You return from a dangerous expedition with something tangible: an axe you can build around, a forge material that changes your kit, a rescued craftsperson, or a clue to a sealed wing. The eight-chapter campaign and 8–12-hour playtime are targets, not claims about this checkpoint.

## Internal Fallen Gate route

Open `project.godot` and press F5 for the courier-barracks route: open the freight shortcut, tackle the sentinel, recover the cache and return to the Ironhold workbench. Compare the two axes, forge the quicker Gatewright Axe with the recovered iron, and use either weapon in a no-loot drill. An automatic local checkpoint resumes at the entrance or workbench. From the workbench, enter the Signal Gallery to raise the relay and open the lower shortcut. The powered relay also opens the Lift Landing, where a counterweight puzzle leads to a story discovery. Take the main entry or discover the crew stair into the Gate Court, defeat the Gatekeeper, and unseal the Hollow Mines stair. Follow the stair into the Hollow Mines Pumpworks, where you can time a steam crossing or take a dry catwalk, open the return sluice and recover blacksteel. Refit it at the forge for perfect-block stamina or a cheaper dodge. Beyond the Pumpworks, rescue the lift crew by fighting the cable hauler or using its service isolator. The rescued crew opens the Lower Canal, where a callable ferry and a walkable return bridge connect the banks. Beyond the canal, the Devourer guards the road to Blackstone. A sounding-rail clue offers a tactical shortcut, not a mandatory key. The road leads to the Blackstone Bastion: use cover against the archer, recover the levy record, and open the granary gate. Inside the granary, use the loaded crate and dispatch scale to open the inner passage and inspect what happened to the grain. The inner passage reaches the Hollow Knight. Use the dispatch evidence to break its echo, or face both strikes and win with the stock kit. The stair opens the Sunken Halls Sluice Landing. Keep pressure to cross the floating deck or drain the chamber to take the lower causeway and read the evacuation register. Both banks control the water. On the Flooded Boulevard, brace against the raised span’s westward surge or follow the drained street past the refuge. Both paths can lower the permanent return bridge. At the Empty Memorial, parry the Drowned King’s cleave and leave the channel before the crest. Speak the names from the refuge to raise an extra shelter. At the first Emberforge room, balance feed and draft to temper one blank; a lower stone catwalk bypasses the hot runner. The Patternworks lets you choose a faster, narrower heavy attack or a longer, wider one, then compare against three plates. The Iron Colossus tests your timing against a piston and your spacing against a heat purge. Beat it with either temper or the stock axe. The Citadel of Ash starts at the Siege Terrace. Cross the marked courtyard without stopping, or end the curse at its sheltered binding vessel and use the lower service passage. At the Salvage Wings, keep the sealed orders and take the north span, or keep field supplies and take the south span. The unbound Eye opens a second entrance. The current route ends at the Ash General’s inner gate. Nineteen internal rooms and a forge station are not a campaign release. Open `scenes/forge_lab.tscn` and press F6 for the combat timing lab.

| Action | Keyboard | Controller mapping |
| --- | --- | --- |
| Move | WASD | Left stick |
| Light / Heavy | J / K | X / Y |
| Guard / Dodge | L / Space | LB / A |
| Interact in Fallen Gate | E | B |
| Enter Signal Gallery from Ironhold | R | RB |
| Switch axes / blacksteel tabs at the forge | K | Y |
| Retry, drill or return from drill, return from gallery / swap profile in lab | Q | Start |

Run `godot --headless --script tests/combat_smoke.gd` and `godot --headless --script tests/fallen_route_smoke.gd` for assisted checks. See [design](GAME_DESIGN.md), [roadmap](ROADMAP.md), [tracker](PROGRESS.md), [asset licences](ASSET_MANIFEST.md), and [QA](QA_REPORT.md).

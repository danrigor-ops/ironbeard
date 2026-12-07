# Game design: IRONBEARD

## Principles

1. **Weight is a decision, not input lag.** Start motion instantly, sell mass with clear anticipation, an active window, recovery and staged feedback. A slow hammer loses to a missed read, not to a dropped input. Use stable 60 Hz combat ticks and short late-recovery buffering.
2. **Come back different.** Each expedition changes a build, reveals a location or restores an Ironhold service. Show tradeoffs early: a quicker axe can beat a higher-level hammer on a fast target. No repeat farming required to access the next chapter.
3. **The mountain is legible.** Dungeons have landmarks, shortcuts and destinations visible from another floor. Machinery is an authored traversal problem, not a permanent trail of keys.
4. **The catastrophe was a decision.** Emberstone preserves work and intention. The crown made it preserve a whole kingdom without permission; the collapse scattered the royal order into people, machines and stone. The expedition begins as a reclamation but must decide what not to rebuild. Working kingdom name: Khar-Dum; canonical setting and names get an originality pass before release.

## Three playable dwarves

- **Borin Ironbeard**, Vanguard: tower shield and broadaxe; counter, bracing and cleave paths. Reads the opponent and stays in its face. Modest pursuit speed.
- **Durgan Stonebreaker**, Berserker: near body-height two-handed hammer, broad orange beard and squat silhouette. Rage, stagger and heavy commitment paths. Long recovery, highest single-hit potential.
- **Thrain Emberforge**, Guardian: squared rune maul and bronze mantle. Rune geometries, elemental pressure and damage-control paths. Best when he shapes a fight before it reaches him.

Design target: three branches and ≥20 nodes per hero; meaningful cross-path combinations and accessible respec. Shared campaign with different interactions and progression. Classes can earn overlapping weapon categories without erasing their defensive identities.

## Combat and rewards

Use three independent layers: fixed-step action/defense state, collision and hurt interfaces, then juice (sound, sprites, hit stop, shake, effect). Keep VFX separate from active hit geometry. Guard angle matters; perfect block is an opening, dodge invulnerability doesn't cover startup and recovery. Attack profiles specify anticipation, active/recovery time, stamina, reach, angle and damage. Add explicit breakable posture, enemy flanking/formation and readable telegraphs before filling content.

Use stable resource IDs for weapons, armour and loot rolls. A saved item holds base ID, instance ID, rarity, upgrade, affixes and runes; rolls are seeded, not rerolled on load. Effective gear changes the moves, counters or resistances you can lean on, not merely your item level. Keep best route equipment obtainable without grind. Lock +1 to +10 progression behind material tiers and recipes; give enough baseline materials through the route. Validate forge and loot operations so prices, materials or save/load cannot duplicate items. Real versioned slots, atomic writes and migrations must precede full content production.

The first sidegrade proves this before randomized loot. Gatewright costs the unique barracks ingot and favors quicker narrow openings instead of groups within Vanguard's wider swing. It is not an upgrade to all stats. Forge/toggle at a safe checkpoint; replay the sentinel without replenishing the cache. Later forge recipes should add choices, not a mandatory sequence of stat purchases.

The Signal Gallery is the first authored counterexample to a strict upgrade ladder. A narrow nine-tick opening rewards a quick axe from just outside the guard’s attack, while a perfect block creates time for either axe and a wider swing can reach at ranges the quicker axe can't. Lighting the relay raises a visible physical shutter and opens a shorter way back instead of awarding another identical ingot.

The Lift Landing is a quieter beat between encounters. A physical bridge puzzle leads to the first piece of documentary evidence, and the smith acknowledges what Borin found. This discovery reveals the crew stair into the Gate Court. The main route across the lift deck remains open without the log. The Gatekeeper alternates a long narrow hammer strike and a close wide chain, with punish windows after misses and perfect blocks. Defeat opens the Hollow Mines stair into the Pumpworks. The mine starts with a pressure hazard that can be timed on the direct path or bypassed on a longer dry catwalk. A relief valve disables the floor hazard, opens a useful shortcut and allows recovery of blacksteel. Blacksteel reshapes one shield fitting rather than replacing the two axe identities. Oath Brace refunds 12 stamina on a perfect block; Fleet Hinge reduces dodge cost from 24 to 18. One blank supports either configuration at the forge, not both at once. No mining grind or further currency is required to refit.

The Cable Gallery puts those choices in an actual encounter. The hauler locks a direction, charges through space, and can hit masonry, overrun the player, or be stopped with a perfect block. A longer service approach isolates power instead. Mara and the lift crew return by either route, but Ironhold remembers whether the machinery survived.

After the rescue, a two-bank ferry opens the Lower Canal; the saved hauler or a spare winch do the same work with different dialogue. A bridge lowered from the far bank makes the trip back faster, and wear on the sounding rail explains the Devourer’s feeding plate. The boss commits to a marked eruption and follows with a wider slam if the player stays close. The plate can redirect one burrow to the mechanism and produce a longer opening. There is no mandatory clue, equipment gate or repeat farming. Defeat unlocks the road to the Blackstone Bastion. Its archer commits to a direction and launches a bolt that pillars stop, making cover a visible exploration tool. The levy record contradicts the Crown and releases the granary gate. Inside, the player finds a full crate still stamped as delivered. The loaded crate has physical weight on the passage scale; the west winch guarantees recovery from wrong pushes. Reading the marks is separately optional evidence, not a key to the puzzle. The marks can break the Hollow Knight’s repeated cut at the witness seal. Without the marks, parry once on each warning or use spacing to beat the echo. Victory opens the sluice stair into Sunken Halls. In the Sluice Landing, both banks operate linked regulators: pressure floats a high iron deck, while draining drops that deck and exposes the low stone causeway. The drained waterline reveals a register documenting that 41 evacuees reached a door the Crown ordered closed. The choice is reversible without trapping either bank; the register persists separately and changes the forge return conversation. At the Flooded Boulevard, normal pressure raises the north span but pushes Borin west when the foam builds. Guard to brace, or run in slack water. Draining exposes the lower street and the names scratched at a refuge, which the Crown omitted from its memorial. Both courses reach the same stairs and a bridge that stays up above the water when lowered, so neither choice gates progression. The register counted the evacuees; the refuge names them. This optional evidence should matter at the Drowned King without making the fight or exploration routes redundant.

## Campaign spine

| Chapter | Authored reason to explore | Boss |
| --- | --- | --- |
| Fallen Gate | Follow the royal forge signal through a shuttered fortress; choose a rampart shortcut or a portcullis counterweight path. A cache grants the first meaningful gear choice. | Gatekeeper |
| Hollow Mines | Reconnect a dewatered lift canal, choose a route under the old ore carts and rescue the forge team. | Devourer |
| Castle Blackstone | Bolt holes, counterweight gates and patrols connect ramparts to a hidden granary route. Recover a record that contradicts the royal account. | Hollow Knight |
| Sunken Halls | Drain a flooded boulevard while preserving a safe pressure pocket; uncover the evacuation route the crown closed. | Drowned King |
| Emberforge | Regulate a live furnace across three workstations; pick a forge upgrade that supports a real build. | Iron Colossus |
| Citadel of Ash | Cut off the siege engines instead of fighting every patrol; choose which citadel wing can still be salvaged. | Ash General |
| Forgotten Kingdom | Decode how the first builders used Emberstone without the crown’s binding; turn its old safety measures into playable tools. | Ancient Warden |
| Throne Beneath | Break the binding in stages, decide what to preserve, then return to see the consequences in Ironhold. | Hollow King |

Design budget: roughly 60–90 min per chapter on average, weighted toward the later dungeons, including hub returns and bosses. Avoid enforced combat detours or oversized arenas to hit the target. Count observed first-time player time separately from estimates. Endgame expeditions, higher behavior-based difficulties and NG+ are after the credits, not counted in the campaign target.

## Art direction (mandatory)

Highly detailed SNES-inspired 16-bit dark fantasy across environments, menus and actors. 640×360 native, 32×32 world tiles, 48–64 px dwarf bodies, 64–96 px large enemies, 128+ px bosses and 32 px gear icons; weapon arcs can extend beyond the body cell. Use padded aligned animation frames with a consistent feet anchor. Directional upper-left key, cool stone shadow, warm metal edges, selective forge amber and rune teal, and intentional material contrast. Keep native hard edges, nearest-neighbor draw, pixel snapping and integer scaling. Make a torchlit walkway and forge legible without flattening them into vector shapes or over-darkening hazards.

Main silhouettes are nearly as wide as tall: stout silhouettes with short legs, heavy boots, engraved plates and oversized replica-fantasy armaments. Use distinct attack shapes, not a common programmed swing pasted on every weapon. Character animation contract: eight authored/derived facings after four-direction baseline is stable; idle, walk, run, light chains, heavy wind-up / impact / recovery, guard, roll, skill, hurt, death and victory. No frame shrinkage or blurred resampling.

Select compatible free SpriteCook packs first, then verified open alternatives. Authored procedural lighting, sparks/dust, fire and rune effects can fill gaps. Blood particles and shake/flashing need separate reduced/off settings. No non-dwarf paid image generation; no paid credits without authorisation; no geometric actors in release. Dark panel borders frame parchment/tooltips, with equipment color reinforced by rarity text.

# Asset manifest and intake

| Source | License evidence | Evaluation |
| --- | --- | --- |
| [SpriteCook official free GitHub library](https://github.com/SpriteCook/spritecook-free-game-assets) | Upstream repository lists CC0 1.0; verify exact file paths and retain upstream license before bundling | Top-down dungeon props and pixel inventory icons are credible candidates. Skip isometric buildings and non-matching smooth samples. |
| [SpriteCook public downloads](https://www.spritecook.ai/free-pixel-art-sprites) | Commercial game use; animated characters have a separate sample license restricting standalone redistribution | No sample-license characters included in the public project. Check individual ZIP terms before intake. CC0 inventory icons accepted for the Patternworks and forge. No matching complete menu/HUD frame kit was found in the public catalog. |
| [Kenney Tiny Dungeon](https://kenney.nl/assets/tiny-dungeon) | CC0, upstream 16×16 | Legal fallback candidate, not yet accepted. Integer 2× is allowed for technical tests but not a reason to ship a style mismatch. |
| [Kenney Pixel Adventure UI](https://kenney.nl/assets/ui-pack-pixel-adventure) | CC0 on upstream page | Legal UI candidate, not yet accepted. Compare actual panels in a dark mock scene at native size. |
| Three original playable dwarves | Project-owned art direction; reference is separate from runtime assets | Only the three playable characters may use image generation. Review style and ancestry before making usable discrete sprite frames. |

Do not copy an asset merely because a thumbnail is public. Record creator, source revision, exact files, SHA256, license copy and transformation before integration. Mandatory color, view, scale, transparent edges and light direction checks precede integration. Impact sound, ambience, and music require the same provenance checks.

## Imported file
- `art/vendor/spritecook/armour.png` — SpriteCook, [pinned source](https://github.com/SpriteCook/spritecook-free-game-assets/blob/cd0db67d6f849c8d84e406a436aac76b733a7dba/examples/inventory-icons/armour.png), CC0 1.0. Upstream legal text at `art/vendor/spritecook/LICENSE.txt`. SHA256 `e186914dae29ecc6626b6732f3ebd6f63f9fe551eded2d97777a260649a6c1ed`. Unmodified 21×19 PNG centered in a 32 px lab cell with no artwork resampling. This checks the import path, not approval of a complete UI or equipment set.

### Patternworks and forge UI
[SpriteCook CC0 inventory icon set](https://github.com/SpriteCook/spritecook-free-game-assets/tree/cd0db67d6f849c8d84e406a436aac76b733a7dba/examples/inventory-icons), pinned to `cd0db67d6f849c8d84e406a436aac76b733a7dba`. The set-specific permission is retained verbatim in `art/vendor/spritecook/LICENSE_INVENTORY.txt`, alongside the repository's CC0 legal text. These copied PNGs are displayed at native resolution in UI cells with in-engine tints. No asset-generation credits were spent.

| File | SHA256 | Game UI |
| --- | --- | --- |
| `axe.png` | `208340429d00f9cea1a144b79b1224df74266de9536d087e4aa047ff6b2fd759` | Forge weapon cards; weapon temper status and two benches |
| `cube.png` | `1a4b2e65b72c18ec9b4e51c411d8d48bc309d2c081658c67c6cd013ff0d46814` | Temper removal bench |
| `shield.png` | `1b79e0156153572ff40ab84900ac6db1483151923a4999a3fafb6a8b2554da78` | Blacksteel fitting cards |
| `scroll.png` | `73e33340096123d8f07b036ca912da7b32b6e408680f6da73700f28ad8e1627e` | Sealed orders choice, Citadel Salvage Wings |

## Fallen Gate small-scale evaluation set

[Dun­geon Crawl Stone Soup tile artists; uploaded by Chris Hamons](https://opengameart.org/content/dungeon-crawl-32x32-tiles). The exact linked full archive includes the [CC0 1.0 license](https://creativecommons.org/publicdomain/zero/1.0/) copied into `art/fallen/LICENSE_CRAWL.txt`. The entries below are unmodified copies; the scene tints some layers and displays the 32 px sentinel at integer 2× during art evaluation. Do not assume that licensing of other versions or packs is identical.

| Local file in `art/fallen/` | Archive member inside root folder | SHA256 |
| --- | --- | --- |
| `floor.png` | `dungeon/floor/crypt_domino_1b.png` | `9972709b90719e02036fe796c489c29b4d1c9fbd8cda2e72a2afd7beea5ee6b4` |
| `floor_plain.png` | `dungeon/floor/crypt_10.png` | `bf76781a0faab42b7003e0789436fe0621ae0ac34e0ca144f423c8297ed459d4` |
| `wall.png` | `dungeon/wall/stone_brick_1.png` | `b961824fe656bcf6362aea25e485cef33343e3e31fbdf5b4675717210a9ba8a0` |
| `gate.png` | `dungeon/doors/gate_closed_middle.png` | `f652820ee20df9ecd5fbb4544950670f8960842a36ab190549bf2d9a7e9ed86d` |
| `chest.png` | `dungeon/chest_2_closed.png` | `c5b2e643ae7b74cc518afbd16ca5b937e7239b8d72179737f9e6f644681a04f9` |
| `chest_open.png` | `dungeon/chest_2_open.png` | `a8d83466f11ea2b5c9b805bcdc31a30419ed7a8d806deb12d03ea5150d87633a` |
| `sentinel.png` | `monster/nonliving/iron_golem.png` | `6527899baff552ae87ff2fd5c504e676455c05415ad85dd9e5722c7aa2409ee8` |
| `hauler.png` | `monster/nonliving/guardian_golem.png` | `6ed5c241b2515c92c945a41a95d0d114b39eeff009bda09817f7556cd61e1f51` |
| `devourer.png` | `monster/animals/spiny_worm.png` | `6575961f0e23c506162b2a1a4ee6f4f6311e2744ce60d1b693336f8ec8ee27d1` |
| `blackstone_banner.png` | `dungeon/wall/banners/banner_1.png` | `f7f2a54223fe766d934dc32c5969cd9e401f8d643374381c737c6cb0ab98bfa1` |
| `blackstone_vines.png` | `dungeon/wall/brick_brown-vines_1.png` | `c243b7cc6ffe75a53c62374b770213057836c73066209c0998e5c4bd065e3782` |
| `blackstone_archer.png` | `monster/deep_elf_master_archer.png` | `c7d25fd67f8a900aed04d99a34bb5bd6eb2ab5ae1f7bf61f331844b012d108aa` |
| `granary_ration.png` | `item/food/bread_ration_new.png` | `92c9a6f809d70087d8deac8975f439641bf0767a6064a4f1c68b630e65036ef1` |
| `granary_crate.png` | `dungeon/large_box.png` | `0be908d2f539ba94a027b1b6e9cc82cad40846547246f5c79e2c5d2f981c40af` |
| `oath_knight.png` | `monster/death_knight.png` | `da1ddd4500b411966e39d84a2d8fe75d510736bebe3ba100ed9622215cb06800` |
| `drowned_king.png` | `monster/undead/wight_king.png` | `0bdf960f4ff6447c289bb9e65f30a621d869fc0053d1b33ab4b6adb8d84be282` |
| `ember_lava_0.png` | `dungeon/floor/lava_0.png` | `e886424c6ec09e9cb1c7983fb4286707844cf083e78b322540a0b70fbe792e04` |
| `ember_lava_1.png` | `dungeon/floor/lava_1.png` | `7f34c21a43b341d50d21a5b1fefaf8e526f21f946d0b7469006700ac30775ff6` |
| `ember_lava_2.png` | `dungeon/floor/lava_2.png` | `9ed5cdee742138b00e34a5e49eafd1dcdf0ff78f4206516495f2a55a27588521` |
| `iron_colossus.png` | `monster/nonliving/stone_golem.png` | `a28389f555424713caa2d5423926742fab3e112571fbebd3d1e534c6881c8894` |
| `ash_cracked_wall.png` | `dungeon/wall/metal_wall_cracked.png` | `61d58b3cf02ccbb9c5eeb7cba0cf41e65d3c5d7a14cb90a645cf8de493a6ab0e` |
| `ash_eye.png` | `monster/nonliving/orb_of_fire_new.png` | `63b3672186890841b0dc2a929feec9dedaf39ec204831f796017e9ed93435a50` |
| `ash_general.png` | `monster/hell_knight_new.png` | `8e0fb8f6a69f70a4d7e523b8e4ff0f09d24ca1301846617c31744fa83866e188` |
| `ancient_warden.png` | `monster/nonliving/crystal_guardian.png` | `bf69f591c14b519e3cf0a06bc77d71172fd5d63f03ab0102abeb49c14f093837` |
| `hollow_king.png` | `monster/undead/ancient_lich_new.png` | `59aa7f3e3d86c1c50d3616106f6c3d17d2fee1fb95ed1d215735112ed5accfcd` |
| `ironhold_grass.png` | `dungeon/floor/grass/grass_0_new.png` | `b4226e1cc007756eaaf40e02cc1b31fda61420d9d45b98ce6a22723d295e4b1d` |
| `ironhold_citizen.png` | `monster/deep_dwarf.png` | `16d97920e9e5af440584001ecb17db4e789e32fe48623fecbcce5105f8dc0f1f` |
| `torch0.png` | `dungeon/wall/torches/torch_0.png` | `4a84f6fa2fb5cc26d585128ffd9745d02d657e687f73614b19d1ea32a398d7c8` |
| `torch1.png` | `dungeon/wall/torches/torch_1.png` | `d61e6f49f19e885dc7483fe319255d229c711ae49bc061a58d5fe73eaceb7303` |
| `exit.png` | `dungeon/gateways/return.png` | `ae0dffd87e8db1bc20dc8f24fa7de9bd9b245faedf15fa401c56abb1ad5cca6b` |
| `grate.png` | `dungeon/floor/cage_0.png` | `09f9974ad9612868e409a5fe83e486accb6f639563ec23b4e4d2e2fb3d8154a3` |

Borin strip: original project character artwork created with ChatGPT image generation using the established Borin design, no external SpriteCook generation credits. The source 2×2 PNG has SHA256 `53078fac640ee623a4b8198be5a45af591df51ed5f8fe8b644096d920fad4ab0`. `tools/bake_borin.py` keys the temporary background, nearest-samples and aligns feet, then mirrors west to derive east. Runtime 360×72 strip contains south, west, north, south wind-up, east.

## Borin movement and combat upgrade
Original character-only ChatGPT image generation used Borin’s approved reference; no other cast, UI or environment art was generated. Locomotion source SHA256: `2955a04a2d393c44c4c05be00370042af1631f595b5f9cf99ee21a8d34ab7c3a`; attack source SHA256: `ef07e185cbb5b69925a785dd3b5cd00028e071d9b6ef3c9864d058a11e1af24e`. The runtime `art/fallen/borin_motion.png` is 288×504, SHA256 `053fa80625a6f5bcc6c3df1661d4f1e0144aabc5ecd86c94c414d89ba644885e`. A checked-in script removes the chroma background/spill, finds the three facings without chopping protruding weapons, aligns every pose to the foot line and uses a shared 80-color undithered palette. East is rendered from mirrored west; the south guard was mirrored during bake to preserve its shield side. Runtime swing trails and contact sparks are authored procedurally, not imported.

The blacksteel tabs reuse the documented SpriteCook armour icon. The two tints are rendered in-engine; neither creates a new externally sourced asset.

The Drowned King uses the documented CC0 wight sprite as an internal 128 px stand-in. Rising-channel foam and the visible flood crest are engine-drawn effects. No additional generation credits were used.

The Emberforge animates the three imported native 32 px lava frames and uses the previously documented walls and grates. The color modulation, heat indicator and embers are rendered in Godot.

The Iron Colossus displays the documented CC0 stone golem at integer 4× during encounter testing. The exposed core, purge radius and sparks are in-engine layers; the boss visual is not final.

The Citadel uses the CC0 cracked wall and orb listed above, with integer 2× orb scale. Ash, the fixed floor warning and the brief eruption are composited in Godot.

The Ash General uses the documented 32 px CC0 hell knight at integer 4× as a temporary encounter sprite. The solid/dashed rank and pulse effects are drawn in-engine using the actual attack rows. The field coffer reuses the verified SpriteCook CC0 cube as an interim supplies marker. No credits used.

The First Works uses existing CC0 floors, walls, gratings and the unchanged SpriteCook scroll icon for the stone rubbing. Relay geometry and labels are drawn in Godot; no new assets were purchased or generated.

The Echo Workshop draws a translucent copy of Borin’s existing atlas as the recording. The floor, grates and tuning post use existing licensed assets; the tuning prompt uses the unchanged SpriteCook CC0 scroll icon. No paid generation or new external imports.

The Ancient Warden uses the documented CC0 crystal guardian at integer 4× as an internal encounter sprite. The travelling current, real safe gaps and announcement are drawn in Godot. The grounding echo reuses Borin’s approved atlas. No paid generation or imports.

The Binding Vault reuses the existing licensed cracked wall, grates, orb and the unchanged CC0 SpriteCook scroll for the optional slate. Conduits, indicators and sparks are drawn in-engine. No new asset spending or generation.

The Hollow King uses the documented CC0 ancient lich at integer 4× as an internal encounter sprite only. The collars and lectern reuse existing assets, including the free SpriteCook scroll. Attack warning and line effects are rendered in-engine. No paid generation or imports.

Homecoming uses unchanged CC0 grass and dwarf tiles, existing SpriteCook scroll and axe icons, and a small bell animated in Godot. The citizen art is an internal stand-in. Credits reference both asset collections. No paid generation or imports.

The title, field manual and opening cards reuse the documented CC0 quarry wall, gate, two torch frames and unchanged SpriteCook axe and scroll icons. The pixel wordmark, frames and embers are drawn in Godot. No new credits, packs or purchases.

The Field Pack and armour rack reuse the existing free CC0 SpriteCook axe, shield, cube and armour icons at native size. No new purchases or generation.

Mara’s locker uses the existing licensed coffer and an in-engine tint of the existing free SpriteCook armour icon. No additional assets or spending.

The Training tab reuses the already documented free SpriteCook shield, armour and axe icons. No additional asset spend.

The internal combat lab reuses Borin’s existing atlas, the licensed CC0 sentinel and the same SpriteCook armour icon. The other two heroes use explicit debug markers until their own atlases are authored.

Durgan and Thrain’s original pixel atlases (288×504, four facings by seven 72×72 cells) are baked by tools/bake_dwarf_kits.py. No licensed third-party art was incorporated into the sheets. Credit: Ironbeard project. No paid generation.

Sound effects in `audio/field_audio.gd` are generated from original procedural recipes for Ironbeard. No external recordings, libraries, samples, or paid generation were used.

Rain Cistern reuses the already documented Blackstone stone, vine and banner textures, the licensed grate and entrance sprites, and in-engine water and metal accents. No new art pack, purchase, or generation.

The household book and common oven reuse existing coffer, ration, stone, and scroll assets with in-engine heat accents. No paid or third-party additions.

Spillway Refuge reuses previously licensed wall, vine, grate, stair and Ironhold citizen assets. Water fronts and indicators are native-resolution draw operations, not purchased or generated artwork.

The Quench Annex uses existing licensed forge stones, grate, stair, blank and axe sprites. The hot jig, rail inlays, and trough ripples are pixel-aligned engine drawing. No new third-party assets or generation.

The Emberforge Slag Yard reuses licensed forge stone, grate, stairs, coffer and hauler artwork. Scrap impact and attack warnings are engine-drawn; no new third-party assets or generation.

The Citadel Triage Post reuses the licensed stairs, clinic props, battlement tiles and citizen sprite. Ward timing strips, gate flashes and the medic’s follow indicator are rendered in-engine. No paid or new third-party art.

Nera’s clinic tab uses the existing licensed SpriteCook cube with distinct in-engine tints for the two fictional supplies. No new art pack or spending.

The Names Archive uses the already licensed walls, floor, grates, stair, coffer and scroll assets. The mirror orientations, beam and lens are engine-drawn at native resolution. No new art pack or paid generation.

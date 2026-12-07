# Asset manifest and intake

| Source | License evidence | Evaluation |
| --- | --- | --- |
| [SpriteCook official free GitHub library](https://github.com/SpriteCook/spritecook-free-game-assets) | Upstream repository lists CC0 1.0; verify exact file paths and retain upstream license before bundling | Top-down dungeon props and pixel inventory icons are credible candidates. Skip isometric buildings and non-matching smooth samples. |
| [SpriteCook public downloads](https://www.spritecook.ai/free-pixel-art-sprites) | Commercial game use; animated characters have a separate sample license restricting standalone redistribution | No sample-license characters included in the public project. Check individual ZIP terms before intake. Did not establish a suitable ready-made dark 32 px tileset, enemy set or UI from this catalog. |
| [Kenney Tiny Dungeon](https://kenney.nl/assets/tiny-dungeon) | CC0, upstream 16×16 | Legal fallback candidate, not yet accepted. Integer 2× is allowed for technical tests but not a reason to ship a style mismatch. |
| [Kenney Pixel Adventure UI](https://kenney.nl/assets/ui-pack-pixel-adventure) | CC0 on upstream page | Legal UI candidate, not yet accepted. Compare actual panels in a dark mock scene at native size. |
| Three original playable dwarves | Project-owned art direction; reference is separate from runtime assets | Only the three playable characters may use image generation. Review style and ancestry before making usable discrete sprite frames. |

Do not copy an asset merely because a thumbnail is public. Record creator, source revision, exact files, SHA256, license copy and transformation before integration. Mandatory color, view, scale, transparent edges and light direction checks precede integration. Impact sound, ambience, and music require the same provenance checks.

## Imported file
- `art/vendor/spritecook/armour.png` — SpriteCook, [pinned source](https://github.com/SpriteCook/spritecook-free-game-assets/blob/cd0db67d6f849c8d84e406a436aac76b733a7dba/examples/inventory-icons/armour.png), CC0 1.0. Upstream legal text at `art/vendor/spritecook/LICENSE.txt`. SHA256 `e186914dae29ecc6626b6732f3ebd6f63f9fe551eded2d97777a260649a6c1ed`. Unmodified 21×19 PNG centered in a 32 px lab cell with no artwork resampling. This checks the import path, not approval of a complete UI or equipment set.

# QA report

## Pre-production baseline

Godot 4.7.2 Linux headless: successful project import and boot; 21/21 combat-model assertions and 8/8 scene checks (native-size settings, keyboard movement/attacks, synthetic gamepad input, profile swap and vendor texture import). Coverage: three profile tradeoffs, frame boundaries, stamina and recovery, attack arc and range, per-target repeat-hit prevention, buffered heavy, guarded facing, guard break and dodge vulnerability edges.

Unverified: physical controller, graphical 60 FPS, Windows and Web exports, all campaign flows, saves, loot, crafting, production art/audio and first-time human playtime. Internal shapes are debug instrumentation only, not accepted art.

## Fallen Gate courier barracks

20/20 route checks cover masonry and closed-gate hit occlusion, actual walking to the winch, raised door collision, attack guard timing, an assisted undamaged fight reached on foot, loot duplication within one run, and return to the exit. Previously established 29 model/input checks still pass. Captured three actual 640×360 Godot frames (entry, sentinel telegraph, opened cache) on Linux software GL. These are fixture-based checks, not human duration or hardware performance evidence.

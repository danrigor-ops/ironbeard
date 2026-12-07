# QA report

## Pre-production baseline

Godot 4.7.2 Linux headless: successful project import and boot; 21/21 combat-model assertions and 8/8 scene checks (native-size settings, keyboard movement/attacks, synthetic gamepad input, profile swap and vendor texture import). Coverage: three profile tradeoffs, frame boundaries, stamina and recovery, attack arc and range, per-target repeat-hit prevention, buffered heavy, guarded facing, guard break and dodge vulnerability edges.

Unverified: physical controller, graphical 60 FPS, Windows and Web exports, all campaign flows, saves, loot, crafting, production art/audio and first-time human playtime. Internal shapes are debug instrumentation only, not accepted art.

## Fallen Gate courier barracks

20/20 route checks cover masonry and closed-gate hit occlusion, actual walking to the winch, raised door collision, attack guard timing, an assisted undamaged fight reached on foot, loot duplication within one run, and return to the exit. Previously established 29 model/input checks still pass. Captured three actual 640×360 Godot frames (entry, sentinel telegraph, opened cache) on Linux software GL. These are fixture-based checks, not human duration or hardware performance evidence.

## Checkpoints and first forge

29/29 focused assertions cover loading safe positions from disk, the chest/recipe duplication invariant, actual sidegrade frame/stamina/range behavior, write-error rollback, previous-file recovery, protection against unknown newer versions, and real keyboard equip/drill inputs. All four headless suites passed (78 assertions total). Five graphical Linux software-GL frames include both workbench states. Still untested: native Windows replacement behavior, browser persistence, multiple running processes, and human UX/balance.

## Borin state-driven animation

52/52 new assertions check the 28 populated foot-aligned atlas cells, silhouette differences, absence of green key spill, four facing selections, movement collision, guard pose, exact wind-up/contact/recovery boundaries and sidegrade arc/timing. All five headless suites passed (130 assertions). Rendered nine 640×360 Linux software-GL frames, including the two forge states and walking, guard, wind-up and contact poses; no target-hardware animation, human balance or performance claims.

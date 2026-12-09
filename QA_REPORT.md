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

## Fallen Gate Signal Gallery

The new focused suite covers the live 9-tick whiff opening (Gatewright lands; Vanguard is deflected at the same reaction point), the inverse 48 px range tradeoff, a no-damage Vanguard clear using real guard timing and movement, a physically blocked shutter, lever and shortened return, scene keyboard input, checkpoint v1 migration and persistent safe re-entry without spending or duplicating forge iron. This is assisted coverage, not a human balance or duration test.

21/21 new checks passed, with 151 assertions total across six Godot 4.7.2 headless suites. Three native 640×360 Linux software-GL screen captures cover entering, the floor-aligned warning and raising the latch. No production export or physical controller test.

## Fallen Gate Lift Landing

25 focused checks cover migration of a v2 equipped save, a relay-gated room transition, both wrong and correct counterweight totals, physical deck traversal, exit and re-entry, a story discovery without duplicate loot, and the smith's conditional callback. The successful run uses real walking and interaction processing, plus a simulated keyboard event on reload. Three native 640×360 graphical fixtures show initial puzzle, secured deck and the log. No new artwork was purchased or generated.

All seven Godot 4.7.2 headless suites passed: 176 assertions total. No first-time human playthrough, hardware input, or desktop/web export was verified.

## Gate Court and first Gatekeeper pass

25 focused assertions cover both court entrances, the optional shift-log path, death/retry through the proper doorway, physical cover, the two warning geometries, one uninterrupted assisted stock-axe victory and the opened stair on cold reload. All eight headless suites passed (201 assertions). Reviewed three native 640×360 Godot graphics fixtures for the hammer, chain and open stair. The boss uses a temporary 128 px view of the already documented CC0 sentinel texture. Hollow Mines, final boss artwork and first-time player balance are not verified.

## Hollow Mines Pumpworks

23 focused assertions cover warning and eruption timing, damage capped per pressure pulse, safe timed and catwalk routes, real collision at the sluice, a persistent valve, one-time salvage, real transitions, safe retry and schema migration. All nine Godot 4.7.2 headless suites passed (224 assertions). Three native gameplay fixture captures show the warned floor, steam burst, and safe room after salvage. This does not verify human difficulty, full campaign duration, browser persistence, or release builds.

## Blacksteel forge fitting

19 focused assertions cover v5 migration with salvage unspent, forge-only fitting, save rollback, one-time spending, no-op and invalid IDs, refit, cold reload, real keyboard tab/select/fit actions, and actual guard and dodge stamina math including caps and mutual exclusion. All ten Godot 4.7.2 headless suites passed (243 assertions). Three native 640×360 fixture renders cover locked, stock available, and fitted/refit states. No human balance test or release build was performed.

## Hollow Mines Cable Gallery

19 focused checks cover both routes, the live moving hauler, charge-to-wall collision, stamina behavior with each fitting, an uninterrupted stock-kit fight, pressure gating, the walkable shelter, rescue and route persistence, v6 migration and the follow-up at Ironhold. All eleven Godot 4.7.2 headless suites passed (262 assertions). Reviewed three native 640×360 fixture frames for charge warning, shutdown and rescue. No physical controller, first-time player or release validation.

## Hollow Mines Lower Canal

20 focused checks cover authentic crew gating, v7 save migration, both rescue-method callbacks with equal ferry access, true moving-platform carriage, move/interact spam over water, dock arrival and independent ferry calls, far-bank clue, shortcut collision, return and reload. All twelve Godot 4.7.2 headless suites passed (282 assertions). Reviewed three native 640×360 fixture frames showing docked ferry, crossing and the extended return bridge. This is a traversal checkpoint; no Devourer encounter or release build was tested.

## Hollow Mines Devourer Den

23 focused checks cover the optional lure and its finite use, actual burst damage and exposure, linked room transitions, death/retry, both patterns during an uninterrupted stock-axe clear without bait, walkable victory gate, replay protection and save migration. All thirteen Godot 4.7.2 headless suites passed (305 assertions). Reviewed three 640×360 graphical fixtures for ground warning, emergence and the open road. Devourer uses a documented 32 px CC0 sprite at 4× for now; no final boss animation, player timing or Castle Blackstone gameplay is verified.

## Castle Blackstone Bastion

19 focused checks cover the archer's committed aim, travel, cover occlusion, real perfect block and damage, a stock-kit clear, authentic story/gate progression and disk reload. The Devourer route test now checks a live transition into Blackstone. All fourteen Godot 4.7.2 headless suites passed (324 assertions). Reviewed three native 640×360 frames of the archer's aim, flight, and discovered record. The granary, Hollow Knight, first-time human playtime and release exports remain unfinished or unverified.

## Castle Blackstone Granary

20 focused checks cover push collision, slide timing, blocked moves, winch reset, the entire five-push walking route, physical gate release, independently captured dispatch evidence, doorway return and cold reload. The Bastion test now reaches the actual Granary. All fifteen Godot 4.7.2 headless suites passed (344 assertions). Reviewed three native frames of the crate, scale and dispatch marks. Artwork intake used exact CC0 crate and ration assets with recorded upstream hashes.

## Castle Blackstone Oath Hall

18 focused checks cover attack shapes, actual guard re-timing, one-time echo target lock, the optional dispatch-evidence alternative, navigation, death/retry and an uninterrupted stock-axe win with the oath intact. Checkpoint v12 preserves the victory and walkable sluice stair. All sixteen Godot 4.7.2 headless suites passed (362 assertions). Reviewed three native 640×360 visual fixtures; the Knight uses a documented 32 px CC0 asset at 4× until final boss presentation. No Sunken Halls or human balance test yet.


## Sunken Halls Sluice Landing

22 focused assertions cover v12 migration, actual transition from the Hollow Knight, walking both crossing routes, line-of-sight changes, switching from either safe bank, the submerged register gate, cold restore of valve state without losing evidence, and the physical return door. All seventeen Godot 4.7.2 headless suites passed (384 assertions). Three native Linux software-GL fixtures show the floating deck, the exposed causeway and the register. No public playable build, human duration test or hardware performance verification was performed.


## Flooded Boulevard

23 focused checks verify v13 migration, a real two-way room transition, the correct crossing collision in both modes, surge timing and shove, bracing, an undamaged assisted stock-fighter pressure crossing, the drained approach without a prior bridge, durable bridge and optional names on cold re-entry, and safe return. All eighteen Godot 4.7.2 headless suites passed (407 assertions). Three native Linux software-GL fixtures cover the surge, refuge and return bridge. No human balance test, campaign duration or public playable release was verified.


## Drowned King at the Empty Memorial

18 focused assertions cover v14 migration, physical entry, two attack types, flood commitment and both shelter options, the shield/flood distinction, KO rollback to the correct room, an undamaged assisted stock-axe clear without the refuge notes, and safe cold restoration of the open stair. All nineteen Godot 4.7.2 headless suites passed (425 assertions). Three native Linux software-GL fixtures show the memorial, tide warning and crest. The king uses a verified CC0 32 px sprite at 4× until the final boss visual pass. Emberforge, first-time balance, human duration and production builds remain unverified.


## Emberforge Furnace Floor

25 focused checks verify v15 migration, actual transition from the memorial, separately controlled heat targets, too-hot and too-cold feedback, unrestricted lower catwalk, burn timing on the heated runner, a continuous assisted solve with real movement, no duplicate material, permanent gate collision, safe cold replay, and KO recovery at the correct return doorway. All twenty Godot 4.7.2 headless suites passed (450 assertions). Three native Linux software-GL fixtures cover the heated runner, working-band indicator and opened press. No equipment temper effect, human balance, campaign duration or platform release was verified.


## Emberforge Patternworks

24 focused assertions verify v16 migration, transition from the recovered blank, actual heavy speed/cost/reach differences, live contact at the near/far/side plates, unchanged resource templates and light attacks, failed-save rollback, free clearing and refitting, cold persistence, and the same temper following either axe. All twenty-one Godot 4.7.2 headless suites passed (474 assertions). Three native Linux software-GL fixtures cover the benches and test hits. The three verified SpriteCook CC0 icons were imported unchanged. No first-time player testing or export verification was performed.


## Iron Colossus at Emberforge

18 focused checks cover v17 migration, physical entry and exit collision, timing and reach differences in actual encounters, the two phase timings, shield and purge behavior, an assisted zero-damage victory with the untempered stock axe, KO return, and safe cold restore. All twenty-two Godot 4.7.2 headless suites passed (492 assertions). Three native Linux software-GL fixtures show the piston wind-up, purge radius and exposed core. The CC0 boss sprite is temporary; no human duration or export result was verified.


## Citadel Siege Terrace

21 focused checks cover v18 migration, physical room transition, warning exposure, fixed aim and collision, single crest damage, an assisted safe direct crossing, covered vessel shutdown, immediate cancellation of a charging mark, real lower shortcut collision, cold restoration and correct return after a KO. All twenty-three Godot 4.7.2 headless suites passed (513 assertions). Three native Linux software-GL fixtures show the marked square, eruption and open service passage. No human duration, standalone build or hardware verification was performed.


## Citadel Salvage Wings

22 focused assertions verify v19 migration without an invented choice, distinct entry and exit points, preview and confirmation, cancellation by walking, rollback on a failed checkpoint, mutually exclusive actual collision, both approaches to the inner gate, and cold re-entry. All twenty-four Godot 4.7.2 headless suites passed (535 assertions). Three native Linux software-GL fixtures show the choice and each lowered span. The final player balance test, the next boss and release exports were not verified.


## Citadel Command Hall

22 focused checks cover v20 migration, actual entry and gate collision, one-step fixed lane damage, late and early warning, stock-axe assisted no-damage victory on both routes, safe KO return, full-health protection, save rollback, one-time dressing spend, cold restores and inconsistent save rejection. All twenty-five Godot 4.7.2 headless suites passed (557 assertions). Three 640×360 native Linux software-GL fixtures show the previewed ranks, first pulse and unsealed tunnel. Final boss art, real player duration and release exports remain unverified.

## Forgotten Kingdom / First Works

19 focused assertions cover v21 migration, room entry, actual crossing collision, relay tracing and wrong turns, two-feed opening, optional rubbing, backtracking, cold restoration and invalid save combinations. All twenty-six Godot 4.7.2 headless suites passed (576 assertions). Three native 640×360 software-GL fixture frames verify a one-feed warning, the completed seam and the readable rubbing. No human playtime or launch export was verified.

## Forgotten Kingdom / Echo Workshop

22 focused checks cover v22 migration, connected safe entry, real closed gate collision, default and tuned timing, timeout and retry, physical movement to both plates, breaking and completing the hold, true return path, cold restoration and impossible save rejection. All twenty-seven Godot 4.7.2 headless suites passed (598 assertions). Three native 640×360 software-GL fixtures show the optional tuner, simultaneous echo and player, and raised seal. No measured first-time duration, native exports or release validation.

## Forgotten Kingdom / Ancient Warden

19 focused checks cover v23 migration, the gate and fighter handoff, moving rather than instantaneous damage, single-hit shielding behavior, two phase timings, the real middle gap and its one-use recording, the lengthened punish window, KO return, cold restoration and invalid saves. Assisted stock-axe routes clear without damage both with and without grounding. All twenty-eight Godot 4.7.2 headless suites passed (617 assertions); three native 640×360 software-GL fixtures show the station, sweeping wall and unsealed stair. The CC0 boss art remains temporary. No measured first-time playtime or native exports.

## Throne Beneath / Binding Vault

21 focused checks cover v24 migration, walking the actual Warden stair, gate collision and impossible bypass, wrong-facing swings, charged and pale contact, cold partial restore, full passage, optional page reading and reset, ability to reach the threshold without evidence, and impossible save combinations. All twenty-nine Godot 4.7.2 headless suites passed (638 assertions); three native 640×360 software-GL fixtures capture the pale collar, a cut, and the revealed royal testimony. The Hollow King fight, measured playtime and release exports are pending.

## Throne Beneath / Hollow King

17 focused checks cover v25 migration, true entrance and exit geometry, retry with an intact binding checkpoint, phase protections, the fixed consecutive sigils, optional testimony, no-damage assisted stock-axe victories with and without it, cold victory restore and invalid prerequisites. All thirty Godot 4.7.2 headless suites passed (655 assertions); four native 640×360 software-GL fixture frames show the lectern, collars, second order and opened exit. The ending sequence, measured first-time duration and release exports are still pending.

## Ironhold / Homecoming

23 focused checks cover v26 migration, locked early access, the real post-victory stair, return to an intact forge, clean handoff, optional conditional lines, frozen movement on the credit panels, credits completion, cold checkpoint replay, leaving before the ending and invalid data rejection. All thirty-one Godot 4.7.2 headless suites passed (678 assertions). Five native 640×360 software-GL fixture frames cover the courtyard and every ending/credit page. No clean-save full campaign run, measured first-time duration, controller hardware test or release export was verified.

## Continuous clean-slot route

A single headless expedition starts in the barracks from an unused save path, walks the authored passages, takes the real doors, defeats all eight major bosses using Borin's stock axe, completes all four ending/credits pages, returns to the forge, and verifies the resulting ledger by cold load. The assist reads enemy cues, selects movement and facing, times actions, and solves puzzles immediately. It never seeds a checkpoint, relocates actors, edits HP, equips a sidegrade or applies a temper. This route covers the quiet crew rescue, repaired ferry bridge, carried archer damage, one-time field dressing and three-entry royal testimony.

The run logged 17,198 ticks (286.63 seconds of simulation at 60 Hz). This excludes real reading, puzzle discovery, menus, exploration and player trial and error. It is a regression metric for the connected development route, not an estimate of first-time playtime or proof of the 8–12-hour target. The test uses the expedition model, not live hardware, rendering or release exports.

All 32 headless suites passed (820 assertions, including 142 in this route).

## Boot and onboarding

22 checks cover the configured title, empty and valid slots, field manual, three opening cards, skip, real injected keyboard/controller events, live barracks motion, saved loadout, and incompatible/backup checkpoint handling. All 33 headless suites passed (842 assertions). Three native 640×360 Linux software-GL frames show the title, field manual and first intro card. The controller events were simulated, not a physical controller test.

## First-expedition guidance

16 checks cover actual scene movement from entry to winch, interaction and saved state, real spear/guard state guidance, correct cache and return targets, no prompts in drills or later rooms, and forge highlighting without spending. Confirming at the forge once crafts the sidegrade; confirming again equips it. Actual mapped actions carry it into Signal Gallery. All 34 suites passed (858 assertions), including the existing clean-slot campaign simulation. Reviewed four 640×360 Godot fixture frames. These checks verify behavior, not whether a first-time player understands the guidance.

## Field Pack and optional rack loot

19 focused checks cover v27 migration, retaining earlier boss victory without granting new gear, real interaction with the Gate Court rack, save rollback, one-time ownership, the body slot, live guard and roll differences, forbidden in-field changes, equipment propagation, reload and mapped Field Pack actions. All 35 headless suites passed (877 checks), including the stock open-to-credits route. Three native 640×360 fixtures show the rack, owned armour and the worn indicator. The internal pack is not the complete inventory/economy.

## Canal armour choice

19 focused checks cover v28 migration, real west-bank navigation and ferry ride, changed collision at the return bridge, safe changes only on shore, locker transaction rollback, no duplicate or automatic equip, either body option persisted, roll cost with Fleet Hinge, block damage, perfect guarding and cold return. All 36 headless suites passed (896 checks), including the stock-axe campaign. Three native 640×360 graphical fixtures show the locker and both body choices. This is an early equipment loop, not the planned loot economy or full item catalogue.

## Earned experience and training

20 targeted checks cover initial and max level boundaries, distinct XP facts without duplicate rewards, late-block and late-roll timing windows, actual stamina spent on heavy swings, v29 migration, invalid saves, write rollback, Training tab actions, restrictions on training outside the forge and cold reload. All 37 headless suites passed (916 checks), including the untrained stock route through credits. Three native 640×360 fixtures show available training, a selected option and a learned technique. This is Borin's initial training, not the complete class trees or 50 levels of campaign content.

## Durgan and Thrain class mechanics (lab only)

20 targeted checks verify first contact versus whiff, one charge or spend per swing, unblocked blows versus hazards, the actual powered heavy and one-hit ward, guard interactions, and switching all three class kits with mapped scene actions. All 38 headless suites passed (936 assertions), including the untrained Borin route through credits. Three native 640×360 frames show the internal lab status. These are not campaign, final art or three-class balance tests.

## Hero motion atlases

76 checks verify the matching atlas contract, all 56 individual poses with transparent margins, exact visible side-view mirroring, clean alpha, and distinct rear and raised-weapon cells. All 39 Godot suites passed (1,012 assertions). Three native 640×360 lab frames show Durgan's base stance, his raised hammer, and Thrain's rune-maul swing. These are first-pass lab assets, not validated campaign art or final hurt/death animation.

## Three selectable campaign dwarves and v31 checkpoint

All 39 Godot 4.7.2 suites passed with 1,031 assertions. Both additional assisted class runs passed 144 assertions each. Keyboard and controller-button events select heroes through the real title; reopening preserves kit and weapon. A failed start save leaves the selector open, and the launch rechecks before replacing a slot. Version 30 migrates to Borin without losing Gatewright. The three assisted, stock/untrained runs cleared opening to credits and cold-checked the same ledger: Borin 17,198, Durgan 17,253 and Thrain 17,159 simulation ticks. Only the starter kit is available at the forge for Durgan and Thrain. Three native software-GL frames were reviewed. No human playtime, class-specific build balance, physical controller or latest web export was verified.

## First Forge class recipes

38 focused Godot assertions cover valid v31 migration, impossible old recipe rejection, unavailable and wrong-class equipment, save rollback, actual craft/equip inputs, cold load, free swap, and a live class-specific heavy strike. All 40 standard suites passed (1,069 assertions), as did 578 additional checks across Durgan/Thrain stock and crafted routes. Both crafted routes used the actual first-return resource, kept the kit untrained and untempered, and reached credits with the chosen profile intact. Reviewed two native 640×360 forge screenshots. No physical controller, private Safari refresh, or human balance test was performed.

## Optional Brakehouse detour

37 focused assertions cover v32 migration, the shift-log gate, a live walk from Ironhold through the Gallery and Landing to the Brakehouse, the warning/pulse with timed roll and safe crossing, the reachable interlock, separate saved order and reward, failed-write rollback, cold redemption, and the resulting heavy/roll stamina costs. All 41 standard suites passed with 1,106 assertions; 578 additional class route checks passed without needing the detour. Native 640×360 fixture frames were reviewed for warning and isolation. No first-time playtime or updated web build was measured.

## Bellfoundry contract

30 focused checks cover v33 migration, relay gating, live traversal, unguarded first pull and perfect guard on the answer, a no-damage encounter with Thrain's stock maul, separate clapper and restoration facts, contract XP, the one-time treatment and controller-button mapping, write rollback and cold state. The 42 Godot suites passed with 1,136 assertions; 578 alternate class-route assertions passed without this optional annex. Reviewed native 640×360 first/second stroke and forge frames. No human playtime or refreshed web build was validated.

## Ironhold notice board and expedition journal

41 focused assertions cover real save-field mappings for eighteen story steps, unlocked/locked/open/return/done notices, consumed treatment display, and text fit at the native width. Mapped button/keyboard tests verify tab switching, row wrap, safe closing, no equipment writes, and no movement or heavy attack through the overlay. All 43 standard suites passed (1,177 assertions) plus 578 alternate class-route checks. Reviewed three software-GL frames from the Forge and live journal. No physical controller or human onboarding playtest was recorded.

## Counterload Junction and Ironhold relief lift

60 focused checks cover v34 migration, relief-valve gating, both approaches and actual gate collision, different charge damage, two legal stock-axe runs against the hauler, journal state, persisted chosen approach and separate forge commission, save retry, and the real T shortcut preserving valid court and gallery returns. All 44 standard suites passed (1,237 assertions), plus another 578 route assertions; the main route requires neither the survey nor the lift. Three native 640×360 warning and layout fixtures were visually reviewed. No human balance or browser refresh was validated.

## Lower mine rescue outcomes

31 focused assertions cover the surveyed disconnect gate, actual rescue and west bridge deployment, the preserved-hauler route across the span, the spare-winch ride for the combat route, the clue and one-use enhanced opening, and the journal callback. All 45 standard Godot suites passed (1,268 assertions) plus 578 additional route assertions. Three native software-GL fixtures show the disconnect, west-bank bridge and reinforced bait prompt. No human balance time or new browser release was validated.

## Field audio

62 focused assertions covered eleven distinct repeatable waveforms with zero endpoints and amplitude headroom, clean and blocked hit discrimination, active timing, no duplicate sustain effects, and single gate-opening cues. All 46 Godot suites passed (1,330 assertions), plus 578 separate alternate-route checks. A graphical Godot scene with the dummy audio device initialized four voices and started the expected parry stream. These are checks of synthesis and playback wiring, not a speaker or Safari listening test.

## Blackstone Rain Cistern

38 focused checks verified native tile dimensions, linked real collision gates, walking each puzzle section, reversibility, refusal of the unopened rear stair, both return routes, the continued archer requirement, and v35 migration and cold re-entry without duplicating progress. All 47 standard suites passed (1,368 assertions), plus 578 separate alternate class-route assertions. Reviewed four 640×360 fixture frames in the native software-GL runtime. No human puzzle timing or private Safari rebuild was performed.

## Bread Without a Stamp

21 focused checks cover v36 migration, evidence gating, walking the real hatch, preserving the main-scale gate, separate recovery and handover, write-failure rollback, one-time XP, and the oven interaction in the epilogue. Four native 640×360 frames reviewed, including the five-entry journal. No new Safari build or human chapter timing was tested. All 48 Godot suites passed (1,389 assertions), plus 578 alternate-route assertions.

## Sunken Halls Spillway Refuge

36 focused checks cover warning and orthogonal crest motion, real hazard damage once per pass, timed guard and dodge, both slack-water crossings on foot, real occluding grates, safe return, older saves, and the new refuge changing which points actually take tide damage. All 49 Godot suites passed (1,425 assertions), plus 578 separate alternate class-route assertions. Four native 640×360 software-GL frames reviewed. Human route timing and a mobile refresh of this exact build are pending.

## Ironhold keeper workbench and Sluicekeeper Coat

23 focused assertions cover v38 migration, forged ownership rejection, blocked-write rollback, once-only handover, equipped save reload, light and heavy costs, real dodge contact vs. missed or mistimed rolls, repeat contact protection, stock comparison and the accessible epilogue callback. All 50 Godot suites passed (1,448 assertions), plus 578 separate alternate character-route assertions. Reviewed four native 640×360 fixtures, including the five-item pack and six-entry journal. Phone preview unchanged; no human timing, physical device or hardware validation.

## Emberforge Quench Annex

23 focused assertions cover v39 migration, restricted ownership, the optional door and original exit, actual collision before/after the counterweight, cold failure on the long loop, hot carry on the short rail, control lock while carrying, reversible bench fitting and save/reload. All 51 Godot suites passed (1,471 assertions), plus 578 alternate-route assertions. Five native 640×360 fixtures reviewed under software GL. No new private preview, real-device tests or human time estimate.

## Private v40 touch preview

Godot 4.7.2 Web non-threaded release export from development checkpoint `e36851f`. The pack contains Quench Annex, Spillway Refuge, Ironhold, field audio and touch controls. Verified the versioned pack request and full streamed WASM decompression/validation, simulated launch and 15 touch press/release actions, plus 205 focused Godot assertions on the website source checkout. A representative v37 slot preserved Durgan, Crowfoot Hammer, Long Arc, the commissioned lift and the common oven without granting new rewards. Owner-only deployment confirmed. The shell simulation does not verify physical iPhone rendering, audio, touch feel or browser save persistence. No public playable release.

## Emberforge Slag Yard

23 focused assertions cover live fan timing, Close Quench versus stock at identical spacing, the short-reach tradeoff, a heavy flank interrupt, fixed lob telegraph, Long Arc versus stock from the rim, v40 save migration, collision and transition, retry, stock-axe victory and one-time 55 XP. All 52 standard Godot suites passed (1,494 assertions), plus 578 alternate-route assertions. Four native 640×360 fixtures reviewed. The phone preview, human timing and physical hardware validation were not updated.

## Citadel Triage Post

31 focused assertions cover save migration, staggered pulse warnings and damage, medic fallback, optional entry without selecting a salvage load, actual terrain and on-foot escort through both safe windows, the one-time handover and 65 XP, cold reload and epilogue dialogue. All 53 Godot suites passed (1,525 assertions), plus 578 alternate-route assertions. Four native 640×360 frames reviewed. Phone preview unchanged; human campaign timing unverified.

## Ironhold clinic

21 focused assertions cover v42 migration, invalid dose markers, real keyboard menu and field controls, forge-only recipe swaps, rollback after a failed write, capped healing, exact stamina gain, existing Bell dressing compatibility, cold reload and milestone-only refill. All 54 Godot suites passed (1,546 assertions), plus 578 alternate-route assertions. Five native 640×360 frames reviewed. The private phone build was not updated in this batch.

## Forgotten Names Archive

61 focused assertions include all eight mirror states, trace geometry, a genuinely sealed gate, reversible mirror control, a physical path to recover the record and its one-time 55 XP, v43 migration, cold re-entry and the Ironhold witness wall. Updating a clinic test's v42 fixture to remove all later fields corrected its initial schema mismatch. The clean rerun passed all 55 suites (1,607 assertions); 578 separate alternate-route assertions passed. Five 640×360 fixture frames reviewed. No new private deployment or human duration validation.

## Hollow King witness stone

30 focused checks cover all three acts, real floor access, the archive roll versus the confession, unlit and out-of-range cases, first versus second mark, a missed mark not spending the shelter, exact single-use mitigation and cold attempt reset. All 55 Godot suites passed (1,620 assertions); 578 separate alternate-route assertions passed. Four native frames were rendered and HUD readability checked. No physical-device or human duration result.

## Private phone preview v5

Exported the `073db59` source with the existing phone controls and save filename. Verified the new Web pack, streamed engine gzip/WASM, all 15 simulated button pairs, 309 native focused/reach-credits assertions on the export source and an isolated v40 checkpoint migration. The existing custom owner-only audience and live URL were verified unchanged. This is not a browser end-to-end hardware test, human playtime result or public release.

## Ironhold Second Shift

23 assertions check v44 migration, the credits prerequisite, lever reachability, fixed stripe and guard behavior, safe retreat, isolation from limited field medicine, all three stock loadouts, cold-reloaded records and replay. All 56 suites passed (1,643 assertions), plus 578 separate alternate-route assertions. Four native 640×360 fixture frames reviewed; no physical iPhone or human-duration result.

## Second Shift records board

37 Second Shift assertions now cover real stock-loadout runs, timing start/stop, modal interaction, fastest versus no-hit scores, weapon/temper isolation, independent dictionaries, impossible-run rejection and v45 migration. All 56 Godot suites passed (1,657 assertions), plus 578 alternate-route assertions. Reviewed five native frames, including an eight-row, fully unlocked board fixture. Private phone build is unchanged.

## Counterweight trial

43 focused assertions cover v46 compatibility, the Second Shift requirement, actual courtyard movement, rail locking, guarding versus a tram sweep, cutoff and reset, both brake orders, real stock-weapon clears for all three dwarves, retreat and record persistence. 57 Godot suites passed (1,700 assertions), plus 578 alternate-route assertions. Five native frames checked after matching the displayed rail to the moving contact bounds. This is assisted QA, not measured human playtime.

## Private phone preview v6

Exported `ddd03f1` with the same mobile controls and save filename. Verified compressed-engine delivery, cache-versioned pack and 15 simulated touch mappings. 246 assertions passed across Homecoming, Second Shift, Counterweight and the clean route on the export source. An isolated v44 post-credits save retained Durgan, Crowfoot, Long Arc, prior milestones and the ending while leaving trial wins unearned. The same URL is active with the same owner-only audience; no public playable release or physical iPhone result.

## Local campaign Trip Log

21 focused assertions passed: timed foreground splits, idle cap, practice exclusion, focus and suspension gaps, locale-independent formatting, explicit partial status, checkpoint persistence, fresh-run isolation and Field Pack controls. All 58 suites passed (1,721 assertions), plus 578 alternate-route assertions. Four native fixture frames checked (displayed sample times are synthetic). This makes first-time measurements easier but is not itself a measured playthrough.

## Blackstone Watch Loft

21 focused assertions cover collision, genuine projectile travel and crossings, clear order of events, taking the first rope from either side, a real damage hit, zero-damage escape, one-time XP, branch return and cold restoration. All 59 Godot suites passed (1,742 assertions), plus 578 alternate-route assertions. Four native fixture frames were reviewed; no human duration or device test.

## Blackstone Quarry Refuge

21 focused assertions verify v49 migration, the signed order prerequisite, closed and moving bridge collision, reversible routing, long-term anchor state, independent 55 XP and register, actual north balcony arrival, the untouched boss and evidence, cleanup of travel references and the witness-wall reaction. All 60 Godot suites passed (1,763 assertions), plus 578 alternate-route assertions. Reviewed five native fixture frames. No human duration validation.

## Private phone preview v7

Exported `d45c0c0` with the same mobile controls and checkpoint filename. Verified the versioned pack, compressed WASM, and 15 simulated touch press/release mappings. The exact export source passed 249 assertions across the Watch Loft, Quarry Refuge, Trip Log, Counterweight and the clean route. An isolated v47 slot kept Durgan, his fitted weapon and temper, both trial wins and both best times. The Trip Log marked the older run partial without inventing time; later Blackstone facts remained unearned. Verified the live URL and unchanged owner-only audience. This is not a physical iPhone test, verified human duration or a public playable release.

## Flooded Boulevard drain jets

Nine added checks cover a harmless warning, live damage, once-per-burst contact, a new burst, phase offset, the dry center, two stock no-damage crossings and no submerged jet alerts. All 60 suites passed (1,772 checks, 32 Boulevard), plus 578 across four alternate loadouts. Captured five 640×360 native fixtures and reviewed the two new hazard frames. Not a physical device, first-time duration or final artwork result.

## Drowned King backwash

Six added focused assertions verify the first crest respects the original lane, the reverse lane stays fixed, the second warning isn't a punish window, a stationary dwarf in danger takes actual return-wave damage, the king's longer recovery, and safe movement across both warnings. The stock-axe assisted win asserts that the backwash occurred. All 60 suites passed (1,778 assertions, 24 Memorial), plus 578 alternate-route assertions. Four 640×360 fixtures captured, with the reverse warning checked visually. No new phone deployment or human playtime result.

## Emberforge draft ram

Nine focused assertions cover the dormant state, pressure wake, actual strike line, invulnerability during windup, physically reachable narrow footing, stock no-damage clear, runner-only cooling, and safe retraction without a false kill. The previous press and lower-catwalk checks still pass. 60 Godot suites passed (1,787 assertions), plus 578 alternate-route assertions. Five native frames captured; no measured human duration or new phone build.

## Class signature training

33 added checks cover per-hero requirements and point spending, no duplicate learning, mask validation, v50 migration, a cold reload after a real forge purchase, the locked menu row and actual fighter effects. Reprisal expires and affects only one heavy contact, Furnace Blood gives one refund even across multiple targets, and Deep Inscription still ignores environmental damage and is consumed by one weapon hit. Three native interface captures show locked, available and learned states. All 60 suites (1,820 assertions) and 578 alternate-route checks passed. No hardware or human-duration claim.

## Private phone preview v8

Exported `287f5a7` with the same mobile controls, URL and checkpoint name. Verified the versioned pack, compressed browser engine, and all 15 simulated touch mappings. 286 assertions passed across the Boulevard, Memorial, Furnace, Training and clean campaign route on the export source. An isolated v50 save retained prior trials and times, its Blackstone branch and an existing training point purchase. It then learned Furnace Blood and restored it after a cold reload without losing Trip Log data. Fixture times are synthetic. Owner-only access was verified after deployment; no physical iPhone result or public release.

## Emberforge Pouring Walk

17 focused checks cover v51 migration, the first required transition, actual gate collision, moving versus stationary contact, reverse travel, one hit per pass, a safe recess, both stock routes, shared-fighter retry, one-time experience, enter Casting, cold shortcut and invalid out-of-order saves. The route fixtures now follow the new first crossing. Updated two older v50 training fixtures to remove newly added fields before migration. All 61 suites passed (1,841 assertions), plus 594 alternate-route assertions. Three native renders reviewed. No phone deployment or measured human duration.

- Casting service vent: 26 focused checks include walkable slate/vent, clue gate, one-use extension while damage remains, unmodified subsequent purge, stock axe victory. Full regression 61 suites / 1,849 checks (Godot 4.7.2).

- Private v9: exact export source e764617; 243 focused assertions, versioned pack, streamed engine, 15 simulated touch pairs and v51 slot migration passed. Site verified owner-only.

- Ash General reserve rank: 61 suites, 1,853 assertions; four new checks verify half-health commitment, fixed lanes, complete third warning, damage and delayed recovery. Both existing stock route tests passed. No physical controller or first-time duration test.

- Forge respec: 61/61 suites, 1,861 assertions. Eight new tests verified confirmation/cancellation, failed write rollback, XP invariance, single refund, reallocation and cold reload. Three native Training frames captured and inspected; the confirmation line is inside the panel. Physical iPhone/controller test pending.

- Ashworks Plate v53: 61 suites / 1,872 assertions, including 34 Slag Watch checks. Valid old award, invalid old equipped ID, forge equip, cold reload, unchanged parry/chip, and actual stamina tradeoff checked. Alternate Durgan/Thrain stock and forged campaigns passed 594 further assertions. Six-row inventory visual review pending; no human time inferred.

- Private v10: source 7b8b061, 268 exact export-source assertions, streamed WASM and 15 simulated touch mappings verified. v52 migration preserved progress, class and earned active time; plate ownership from the earned award, equipping and skill reset survived cold reload. Owner-only Site v10 deployment verified; actual Safari/device persistence remains pending.

### Field Pack comparison
61 headless suites / 1,881 assertions passed. Three new checks verify current/selected roll and heavy costs and that preview does not mutate the active fighter. No visual or human QA claimed.
- Guard comparison: 61 suites, 1,882 assertions; normal guard costs use the same combat routine and a clearly labelled 24-damage sample.
- Comparison panel layout: all six body armour comparison strings fit within 505 pixels at the actual 12px font size. 61 headless suites / 1,888 assertions. Native capture attempted but this session has no X11/Wayland display or xvfb-run; no rendered frame claimed.

- Return Step: all 61 headless suites passed (1,897 assertions), covering roll cost, one refund per successful dodge, prerequisite, legacy rejection and six-row selection. Native visual and physical iPhone validation pending.

- Stone Guard: 61 suites / 1,903 assertions passed. Verified normal block chip reduction, unchanged stamina cost, rear hits, prerequisite and v55 migration. Training cursor wraps to seventh row; visual scrolling review pending.

- Private web preview v11: 258 exact-export-source assertions, 15 simulated touch mappings and complete streamed WASM passed. Migrated v53 save preserved previously earned facts and accepted new training. Owner-only deployment verified; no physical iPhone or human duration test.

## Binding Vault service hatch
36 focused assertions passed: physical gate, harmless expiry, accessible on foot, save and reload, one-time 60 XP, late-stage witness-wall response and schema-56 migration that rejects a prematurely claimed register. All 61 suites passed (1,918 assertions); four additional assisted Durgan/Thrain stock/forged routes reached credits (148–149 checks each). No graphical, physical-device or human playtime verification in this batch.

## Return Aqueduct
Godot project import and 61 headless suites passed (1,955 assertions). 87 focused archive/route assertions include state timings, no repeated damage within a pulse, both physical pathways, grounding, returning, shared fighter replacement on defeat, and forwarding into the uncleared Echo Workshop. No graphical/device or human pacing claim.

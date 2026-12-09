# Private playtest: controls, saves and pacing

Only the owner-only preview is for playtesting. Public GitHub development commits are not a playable release. Record the preview build shown on its launch screen; a successful result applies to that build and device.

## Five-minute input and save check

- Open the private link in regular Safari, rotate to landscape and start the game. If you already have a run, use Continue and note the dwarf and location. Do not reset an existing run for this test.
- Hold a direction and tap Roll. Repeat while holding Guard, then release both. Movement should respond and stop on release. In the Field Pack, Roll opens the Trip Log rather than spending stamina.
- Hit a real checkpoint. For a fresh run, opening the barracks cache and reaching the Ironhold forge is a suitable early checkpoint. Note the dwarf, checkpoint and one acquired item or unlocked fact.
- Close the Safari tab, reopen the same link and choose Continue. Confirm the same dwarf, checkpoint and item/fact returned. The game restores a safe entrance, not exact coordinates. Report any failure with the build label, iPhone model, iOS version if known, and the last action.

## First-time campaign timing

- Use a fresh run only if you have no save you need to preserve. Record the build and dwarf. Start an external stopwatch at New Expedition and stop after closing the last credits page. Separately note long breaks, retries, and optional detours rather than guessing a clean main-story time.
- The **Trip Log** is under Field Pack → Roll (Space/A on keyboard/controller). It estimates active time by chapter, includes up to 45 seconds after input for reading or planned movement, pauses for focus loss or long gaps, excludes trials and stops after credits. Time persists at game checkpoints; the last unsaved interval can be lost if you quit. The log never sends data.
- At each boss or break, note the Trip Log split and what occupied the time: traversal, reading, a puzzle, repeated deaths, or a side route. At the end report both stopwatch time (minus breaks) and in-game time, plus the main boss or puzzle that took longest. A partial log is not a complete-playthrough result.
- Automated routes, fixture screenshots and Godot tick counts do not estimate a new player's completion time. Do not call the 8–12 hour target verified without real first-time results on a representative build.

### Private preview v12
Exported `25f170c` to the existing owner-only URL. Includes the Return Aqueduct and its harness and riveter, and the Binding Vault crew discovery and Hollow King brake. Six focused Godot suites passed against export source (446 assertions), plus older v53-slot migration, streamed WASM validation and 15 simulated touch mappings. This is not a public release or physical Safari test.

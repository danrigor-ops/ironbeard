extends SceneTree
const Journal = preload("res://progression/contract_journal.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Game = preload("res://scenes/fallen_gate.tscn")
const Pack = preload("res://scenes/field_pack.gd")
const Fighter = preload("res://combat/fighter.gd")

var good := 0
var bad := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func tap(event: InputEvent) -> void:
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame

func key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	return event

func pad(code: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	return event

func run() -> void:
	var data := Ledger.new_run(Ledger.Kit.BORIN)
	check(Journal.ids(data) == [Journal.MAIN] and Journal.entry(Journal.MAIN,data).title == "The missing courier","fresh run shows first objective without unposted jobs")
	data.sentinel = true
	data.cache = true
	check(Journal.entry(Journal.MAIN,data).title == "Back to the First Forge","cache on hand changes the routing")
	data.returned = true
	check(Journal.ids(data) == [Journal.MAIN,Journal.BELL,Journal.BRAKE],"Ironhold posts both optional jobs")
	check(Journal.entry(Journal.BELL,data).state == "LOCKED" and Journal.entry(Journal.BRAKE,data).state == "LOCKED","jobs show their prerequisites")
	data.signal = true
	check(Journal.entry(Journal.BELL,data).state == "OPEN" and Journal.entry(Journal.BRAKE,data).state == "LOCKED","relay unlocks only the bell")
	data.shift_log = true
	check(Journal.entry(Journal.BRAKE,data).state == "OPEN" and Journal.entry(Journal.BRAKE,data).first.contains("Lift Landing"),"shift log reveals the brakehouse directions")
	data.bell_clapper = true
	data.brake_record = true
	check(Journal.entry(Journal.BELL,data).state == "RETURN" and Journal.entry(Journal.BRAKE,data).state == "RETURN","recovered evidence is not shown as rewarded yet")
	var original := data.duplicate()
	Journal.entry(Journal.MAIN,data)
	Journal.entry(Journal.BELL,data)
	Journal.entry(Journal.BRAKE,data)
	check(data == original,"reading does not modify progression")
	data.brake_mantle = true
	data.bell_restored = true
	check(Journal.entry(Journal.BELL,data).state == "DONE" and Journal.entry(Journal.BRAKE,data).state == "DONE","settlement handovers complete the notices")
	check(Journal.entry(Journal.BELL,data).second.contains("ready"),"dressing availability is visible")
	data.bell_dressing_used = true
	check(Journal.entry(Journal.BELL,data).second.contains("used"),"spent dressing isn't shown as available")
	var final := data.duplicate()
	for step: Array in Journal.STEP:
		final[step[0]] = true
	check(Journal.entry(Journal.MAIN,final).state == "DONE","after ending, story row no longer points to another dungeon")
	for step: Array in Journal.STEP:
		check(Ledger.DEFAULTS.has(step[0]),"story row refers to a real save field: "+step[0])

	var late := final.duplicate()
	late.first_works_seam = true
	late.north_binding_cut = true
	check(Journal.NIGHT_CREW not in Journal.ids(late),"crew entry is hidden until the vault collars are resolved")
	late.south_binding_cut = true
	var entries := Journal.ids(late)
	check(entries.size() == 11 and entries.back() == Journal.NIGHT_CREW and entries[0] == Journal.MAIN,"late notices keep the main goal first and reach all eleven cards")
	check(Journal.entry(Journal.QUARRY,late).first.contains("granary") and Journal.entry(Journal.QUENCH,late).first.contains("Patternworks") and Journal.entry(Journal.TRIAGE,late).first.contains("Salvage Wings"),"mid-campaign notices name their actual access rooms")
	check(Journal.entry(Journal.AQUEDUCT,late).first.contains("First Works") and Journal.entry(Journal.NIGHT_CREW,late).state == "OPEN","late notices give a starting location")
	late.unbound_names = true
	check(Journal.entry(Journal.AQUEDUCT,late).second.contains("rack"),"archive discovery changes the aqueduct directions")
	late.aqueduct_harness = true
	check(Journal.entry(Journal.AQUEDUCT,late).second.contains("riveter"),"harness loot leaves the optional fight open")
	late.aqueduct_riveter = true
	late.vault_crew_register = true
	late.quarry_register = true
	late.quench_pattern = true
	late.triage_rescued = true
	check(Journal.entry(Journal.AQUEDUCT,late).state == "DONE" and Journal.entry(Journal.NIGHT_CREW,late).second.contains("south brake"),"late completions show their actual reward or tactic")
	check(Journal.entry(Journal.QUARRY,late).state == "DONE" and Journal.entry(Journal.QUENCH,late).state == "DONE" and Journal.entry(Journal.TRIAGE,late).state == "DONE","all new cards close on their own completion fact")
	check(Pack.journal_range(11,0) == Vector2i(0,6) and Pack.journal_range(11,10) == Vector2i(5,11),"the top and bottom keep six compact visible rows")
	for i in entries.size():
		var window := Pack.journal_range(entries.size(),i)
		check(window.x <= i and i < window.y and window.y-window.x <= 6,"selection stays inside the drawn list: %d" % i)
	var fits := true
	for id in entries:
		for snapshot in [final,late]:
			var card := Journal.entry(id,snapshot)
			fits = fits and ThemeDB.fallback_font.get_string_size(card.title,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x <= 340
			fits = fits and ThemeDB.fallback_font.get_string_size(card.first,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x <= 504
			fits = fits and ThemeDB.fallback_font.get_string_size(card.second,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x <= 504
	for step: Array in Journal.STEP:
		fits = fits and ThemeDB.fallback_font.get_string_size(step[2],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x <= 504
		fits = fits and ThemeDB.fallback_font.get_string_size(step[3],HORIZONTAL_ALIGNMENT_LEFT,-1,13).x <= 504
	check(fits,"all story hint lines fit the native journal width")
	var path := "user://journal-%s" % OS.get_process_id()
	var store := Store.new(path)
	check(store.save_checkpoint(data),"save real handover fixture")
	var game = Game.instantiate()
	game.save_path = path
	root.add_child(game)
	await process_frame
	await tap(pad(JOY_BUTTON_RIGHT_STICK))
	await tap(pad(JOY_BUTTON_Y))
	check(game.pack.open and game.pack.journal_page and game.expedition.at_forge and not game.fitting_tab,"controller opens journal without switching Forge tabs")
	await tap(key(KEY_W))
	check(game.pack.journal_selection == 2,"up wraps to third card")
	await tap(key(KEY_S))
	check(game.pack.journal_selection == 0,"down wraps back to active objective")
	await tap(key(KEY_E))
	check(store.load_checkpoint() == data and game.expedition.ledger.iron() == 1,"journal confirm doesn't craft, spend, or write")
	await tap(key(KEY_J))
	check(game.pack.training_page and not game.pack.journal_page,"training and journal are mutually exclusive")
	await tap(key(KEY_K))
	check(game.pack.journal_page and not game.pack.training_page,"jump from training into journal in one grip")
	await tap(key(KEY_I))
	check(not game.pack.open,"same field pack key closes journal")
	await tap(key(KEY_R))
	check(game.expedition.in_gallery,"field entry is still handled outside overlay")
	await tap(key(KEY_I))
	await tap(key(KEY_K))
	await tap(key(KEY_D))
	check(game.pack.journal_page and game.route.player == game.expedition.Gallery.ENTRY and game.route.fighter.phase == Fighter.Phase.IDLE,"reading pauses combat and movement in an expedition")
	game.expedition.ledger.data = late
	game.pack.journal_selection = 0
	await tap(key(KEY_W))
	check(game.pack.journal_selection == 10 and Pack.journal_range(11,game.pack.journal_selection).x == 5,"actual up input wraps into the last visible journal page")
	await tap(key(KEY_S))
	check(game.pack.journal_selection == 0 and store.load_checkpoint() == data,"actual down input wraps to the story without changing the saved game")
	game.queue_free()
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Ironhold contract journal: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

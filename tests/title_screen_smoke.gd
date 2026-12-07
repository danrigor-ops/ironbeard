extends SceneTree
const Title = preload("res://scenes/title_screen.tscn")
const TitleModel = preload("res://scenes/title_screen.gd")
const GameModel = preload("res://scenes/fallen_gate.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")

var good := 0
var bad := 0
var file_base: String

func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func scene_for(path: String) -> TitleModel:
	var title := Title.instantiate() as TitleModel
	title.save_path = path
	root.add_child(title)
	current_scene = title
	return title

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func button(id: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = id
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code,true)
	await process_frame
	key(code,false)
	await process_frame

func tap_button(id: JoyButton) -> void:
	button(id,true)
	await process_frame
	button(id,false)
	await process_frame

func clear_scene() -> void:
	if is_instance_valid(current_scene):
		current_scene.queue_free()
		await process_frame
		await process_frame

func _initialize() -> void:
	file_base = "user://title-test-%s-%s" % [OS.get_process_id(),Time.get_ticks_usec()]
	run.call_deferred()

func run() -> void:
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://scenes/title_screen.tscn","normal boot selects front menu")
	var title := scene_for(file_base+".fresh")
	await process_frame
	check(not title.can_continue and not title.slot_blocked and title.choice == 0,"fresh slot offers New Expedition")
	await tap(KEY_S)
	check(title.choice == 1,"WASD moves menu selection")
	await tap(KEY_E)
	check(title.page == TitleModel.Page.MANUAL,"actual E opens field manual")
	await tap(KEY_ESCAPE)
	check(title.page == TitleModel.Page.MENU and title.choice == 1,"Escape leaves manual without starting")
	await tap(KEY_UP)
	await tap(KEY_ENTER)
	check(title.page == TitleModel.Page.INTRO and title.intro_line == 0,"start opens first card instead of field")
	await tap_button(JOY_BUTTON_B)
	check(title.intro_line == 1,"mapped joypad B advances to card two")
	await tap(KEY_ENTER)
	check(title.intro_line == 2,"advance reaches Borin's objective")
	await tap_button(JOY_BUTTON_A)
	await physics_frame
	var game := current_scene as GameModel
	check(game != null,"last card switches actual current scene")
	if game == null:
		finish()
		return
	check(game.save_path == file_base+".fresh" and not game.expedition.at_forge and game.route.player == GameModel.Route.START,"same empty slot enters actual barracks")
	check(not FileAccess.file_exists(game.save_path),"reading story cards doesn't write the slot")
	var x := game.route.player.x
	key(KEY_D,true)
	for i in range(11):
		await physics_frame
	key(KEY_D,false)
	check(game.route.player.x > x+10,"movement events reach live barracks after launch")
	await clear_scene()

	title = scene_for(file_base+".skip")
	await process_frame
	await tap(KEY_E)
	check(title.page == TitleModel.Page.INTRO,"second fresh slot starts intro")
	await tap(KEY_Q)
	check(current_scene is GameModel,"skip opens barracks from first card")
	await clear_scene()

	var data := Ledger.DEFAULTS.duplicate()
	for id in ["sentinel","cache","returned","forged"]:
		data[id] = true
	data.equipped = "gatewright"
	var store := Store.new(file_base+".valid")
	check(store.save_checkpoint(data),"write representative legitimate saved expedition")
	title = scene_for(store.file)
	await process_frame
	check(title.can_continue and not title.slot_blocked,"saved slot offers Continue")
	await tap_button(JOY_BUTTON_START)
	game = current_scene as GameModel
	check(game != null and game.expedition.at_forge and game.expedition.ledger.data.equipped == "gatewright","Continue enters saved forge with same weapon and skips intro")
	check(store.load_checkpoint() == data,"opening saved expedition leaves checkpoint intact")
	await clear_scene()

	var path := file_base+".blocked"
	var file := FileAccess.open(path,FileAccess.WRITE)
	var future := '{"version":999999}'
	file.store_string(future)
	file.close()
	title = scene_for(path)
	await process_frame
	check(title.slot_blocked and title.choice == 1 and title.notice.contains("newer"),"newer checkpoint is clearly unavailable")
	await tap(KEY_UP)
	await tap(KEY_E)
	check(title.page == TitleModel.Page.MANUAL and not title.leaving and FileAccess.get_file_as_string(path) == future,"cannot start over incompatible data")
	await clear_scene()

	path = file_base+".recovery"
	FileAccess.open(path,FileAccess.WRITE).store_string("{}")
	check(Store.new(path+".previous").save_checkpoint(data),"write intact backup of damaged primary")
	title = scene_for(path)
	await process_frame
	check(title.can_continue and title.notice.contains("Recovered"),"usable backup offers Continue with recovery notice")
	await clear_scene()
	finish()

func finish() -> void:
	for case in [".fresh",".skip",".valid",".blocked",".recovery"]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(file_base+case+suffix))
	print("Title and onboarding: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

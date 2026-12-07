extends SceneTree
const Main = preload("res://scenes/forge_lab.tscn")
var failed := 0
var passed := 0

func _initialize() -> void:
	test.call_deferred()

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		printerr("FAIL: " + label)
		failed += 1

func key(which: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = which as Key
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func test() -> void:
	var lab := Main.instantiate()
	root.add_child(lab)
	await process_frame
	check(ProjectSettings.get_setting("display/window/size/viewport_width") == 640 and ProjectSettings.get_setting("display/window/size/viewport_height") == 360,"base canvas")
	check(str(ProjectSettings.get_setting("display/window/stretch/scale_mode")) == "integer" and ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter") == 0,"nearest and integer")
	check(InputMap.action_get_events("light").size() == 2 and InputMap.action_get_events("dodge").size() == 2,"two binding paths installed")
	check(lab.ARMOUR_ICON.get_size() == Vector2(21,19),"verified free import fits its 32 px icon cell without resampling")
	var start: Vector2 = lab.at
	key(KEY_D,true)
	for i in range(5): await physics_frame
	key(KEY_D,false)
	check(lab.at.x > start.x and lab.at.y == start.y,"keyboard drives real scene movement")
	key(KEY_K,true)
	await physics_frame
	await physics_frame
	key(KEY_K,false)
	check(lab.fighter.power == 1 and lab.fighter.stamina < 100,"keyboard heavy reaches actual action model")
	key(KEY_Q,true)
	await physics_frame
	await physics_frame
	key(KEY_Q,false)
	check(lab.selected == 1 and lab.fighter.profile.label == "Breaker Hammer","keyboard changes actual equipped profile")
	var press := InputEventJoypadButton.new()
	press.device = 0
	press.button_index = JOY_BUTTON_X
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	check(lab.fighter.power == 0 and lab.fighter.stamina < 100,"synthetic gamepad input reaches real attack")
	press.pressed = false
	Input.parse_input_event(press)
	print("Lab input: %d passed, %d failed" % [passed,failed])
	quit(int(failed > 0))

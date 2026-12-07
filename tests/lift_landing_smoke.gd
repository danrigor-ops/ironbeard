extends "res://tests/fallen_route_smoke.gd"
const Gallery = preload("res://world/signal_gallery.gd")
const Landing = preload("res://world/lift_landing.gd")
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Main = preload("res://scenes/fallen_gate.tscn")
var path := "user://lift-test-%s.json" % OS.get_process_id()

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var exp := Expedition.new(path)
	var version_two := Ledger.DEFAULTS.duplicate()
	version_two.erase("shift_log")
	version_two.erase("gatekeeper")
	version_two.erase("pump_bled")
	version_two.erase("blacksteel")
	version_two.erase("fitting")
	version_two.erase("crew_rescued")
	version_two.erase("crew_isolated")
	version_two.erase("canal_bridge")
	version_two.erase("devourer")
	version_two.version = 2.0
	version_two.sentinel = true
	version_two.cache = true
	version_two.returned = true
	version_two.forged = true
	version_two.equipped = "gatewright"
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(version_two))
	file.close()
	exp = Expedition.new(path)
	check(exp.at_forge and exp.ledger.data.version == Ledger.VERSION and exp.ledger.data.forged and exp.ledger.data.equipped == "gatewright" and not exp.ledger.data.shift_log,"v2 migrates with crafted equipment and no fabricated log")
	check(exp.enter_gallery(),"migrated save reaches the gallery")
	var g := exp.route as Gallery
	g.player = Gallery.LANDING_DOOR
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(exp.in_gallery and not exp.in_landing and g.status.contains("no power"),"unlit relay blocks entry at the landing door")
	g.restore_signal()
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(exp.in_landing and not exp.in_gallery and exp.ledger.data.signal,"lighting relay permits crossing into landing and saves relay")
	var lift := exp.route as Landing
	check(lift.player == Landing.ENTRY and lift.fighter.profile == Ledger.SIDEGRADE and lift.foe_state == Route.Sentry.DEAD,"enter the authored room with same fighter, no filler combat")
	check(not lift.walkable(Landing.DECK) and not lift.clear_line(Vector2(300,144),Vector2(377,144)),"raised deck blocks foot and attack paths")
	check(not lift.walkable(Vector2(336,48)),"shaft cannot be walked across away from deck")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(exp.in_gallery and exp.route == g and g.player == Gallery.LANDING_DOOR and g.rail_lit,"retreat returns to correct side of same gallery")
	exp.field_tick(Vector2.ZERO,"interact",false)
	lift = exp.route as Landing
	check(walk_to(lift,Landing.SOUTH),"walk to southern ratchet")
	for i in range(2): exp.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(lift,Landing.NORTH),"walk via bends to northern ratchet")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(lift.north+lift.south == 3 and not lift.shortcut_open,"right total on wrong side cannot release platform")
	check(walk_to(lift,Landing.SOUTH),"ratchets can be adjusted again")
	exp.field_tick(Vector2.ZERO,"interact",false)
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(lift,Landing.NORTH),"return to north ratchet for final balance")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(lift.north == 2 and lift.south == 1 and lift.shortcut_open and not lift.claimed,"right balance locks safe platform but does not grant discovery remotely")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(lift.shortcut_open and lift.north == 2,"solved platform cannot be reraised beneath the player")
	check(walk_to(lift,Landing.DECK) and walk_to(lift,Landing.LOG),"cross physical deck on foot and reach shift log")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(lift.claimed and lift.status == Landing.LOG_QUOTE and exp.ledger.data.shift_log,"reading log reveals the clue and saves its discovery")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(exp.ledger.iron() == 0 and not exp.dirty,"rereading the log cannot generate loot or pending saves")
	check(walk_to(lift,Landing.ENTRY),"walk back over the secured deck")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(exp.in_gallery and exp.route.status.contains("recovered"),"landing return offers discovery-dependent guidance")
	check(walk_to(g,Gallery.SHUTTER) and walk_to(g,Gallery.HATCH),"linked return crosses the lower shutter")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(exp.at_forge and exp.note.contains("wasn't an accident"),"shift log changes smith's callback after physical return")
	var cold := Expedition.new(path)
	check(cold.at_forge and cold.ledger.data.shift_log and cold.ledger.data.signal,"checkpoint safely restarts at forge and preserves discovery")
	var game := Main.instantiate()
	game.save_path = path
	root.add_child(game)
	await process_frame
	game.expedition.enter_gallery()
	game.route = game.expedition.route
	game.route.player = Gallery.LANDING_DOOR
	var press := InputEventKey.new()
	press.physical_keycode = KEY_E
	press.pressed = true
	Input.parse_input_event(press)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	check(game.expedition.in_landing and game.route is Landing and game.route.claimed and game.route.walkable(Landing.DECK),"real E input selects landing scene renderer and restores cleared deck")
	game.queue_free()
	await process_frame
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.shift_log = true
	check(not Ledger.valid(impossible),"save validation disallows a found log before the relay")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Lift Landing: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

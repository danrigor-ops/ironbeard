extends SceneTree
const Expedition = preload("res://progression/expedition.gd")
const Route = preload("res://world/fallen_route.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Fighter = preload("res://combat/fighter.gd")
const Scene = preload("res://scenes/fallen_gate.tscn")

var passed := 0
var failed := 0
var location := "user://forge-test-%s" % OS.get_process_id()

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		printerr("FAIL: " + label)

func set_text(path: String, data: String) -> void:
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(data)
	f.close()

func E(code: int, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code as Key
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: int) -> void:
	E(code,true)
	await physics_frame
	await physics_frame
	E(code,false)
	await physics_frame

func run() -> void:
	var g := Expedition.new(location)
	check(not g.at_forge and g.ledger.iron() == 0 and g.store.issue.is_empty(),"clean initial expedition")
	check(not g.use_forge() and not g.equip("gatewright"),"no forging or equipping a locked weapon in field")
	g.route.player = Route.WINCH
	g.field_tick(Vector2.ZERO,"interact",false)
	var loaded := Expedition.new(location)
	check(loaded.route.shortcut_open and loaded.route.walkable(Route.DOOR),"cold reload restores the physical door")
	check(loaded.route.player == Route.START and not loaded.route.claimed,"checkpoint restores a safe entrance, not a mid-fight position")
	g.route.foe_hp = 1
	g.route.foe_state = Route.Sentry.STAGGER
	g.route.resolve_hit(1,false)
	g.route.player = Route.CHEST
	g.field_tick(Vector2.ZERO,"interact",false)
	loaded = Expedition.new(location)
	check(loaded.route.foe_state == Route.Sentry.DEAD and loaded.route.claimed and loaded.ledger.iron() == 1,"defeated sentinel, chest and forge material survive a new session")
	loaded.route.player = Route.CHEST
	loaded.field_tick(Vector2.ZERO,"interact",false)
	check(loaded.ledger.iron() == 1 and not loaded.use_forge(),"opening again gives nothing and returns are required")
	loaded.route.player = Route.EXIT
	loaded.field_tick(Vector2.ZERO,"interact",false)
	check(loaded.at_forge and Expedition.new(location).at_forge,"return to Ironhold is a cold-load checkpoint")
	var staged_dir := ProjectSettings.globalize_path(location+".new")
	DirAccess.make_dir_absolute(staged_dir+".hold")
	# A directory at the staging filename makes an attempted transaction fail without replacing the save.
	DirAccess.rename_absolute(staged_dir+".hold",staged_dir)
	check(not loaded.use_forge() and loaded.ledger.iron() == 1 and not loaded.ledger.data.forged,"write failure rolls back forge in memory")
	check(Expedition.new(location).ledger.iron() == 1,"write failure does not consume disk inventory")
	DirAccess.remove_absolute(staged_dir)
	check(loaded.use_forge() and loaded.ledger.iron() == 0 and loaded.ledger.weapon_ids().size() == 2,"forge consumes exactly one iron and adds one weapon")
	check(not loaded.use_forge(),"one-time recipe cannot be fabricated twice")
	check(loaded.ledger.equipped() == Ledger.STOCK,"crafting does not force the loadout")
	check(loaded.equip("gatewright") and not loaded.equip("invalid"),"known equipment can equip, unknown IDs cannot")
	loaded = Expedition.new(location)
	check(loaded.ledger.equipped() == Ledger.SIDEGRADE and loaded.ledger.iron() == 0,"the equipped weapon and spent inventory survive cold restart")
	loaded.reset_or_drill()
	check(loaded.drill and loaded.route.fighter.profile == Ledger.SIDEGRADE and loaded.route.foe_hp == 65 and loaded.route.claimed,"drill uses equipped profile and brings back no loot")
	loaded.route.player = Route.CHEST
	loaded.field_tick(Vector2.ZERO,"interact",false)
	check(loaded.ledger.iron() == 0,"drill cannot farm iron")
	var f := loaded.route.fighter
	f.attack(0)
	for i in range(7): f.step()
	check(f.phase == Fighter.Phase.ACTIVE and f.stamina == 89 and f.strike(f.facing*46.0,1) == 0,"sidegrade actually changes startup, stamina and range")
	loaded.reset_or_drill()
	check(loaded.at_forge and loaded.equip("vanguard"),"drill leaves freely and stock axe is still available")
	check(Expedition.new(location).ledger.equipped() == Ledger.STOCK,"re-equipping stock saves as well")

	var game := Scene.instantiate()
	game.save_path = location
	root.add_child(game)
	await process_frame
	check(game.expedition.at_forge,"main scene shows the forge when opening a returned save")
	await tap(KEY_D)
	await tap(KEY_E)
	check(game.forge_selected == 1 and game.expedition.ledger.equipped() == Ledger.SIDEGRADE,"physical keys choose and equip through the forge UI")
	await tap(KEY_Q)
	check(game.expedition.drill and game.route.fighter.profile == Ledger.SIDEGRADE,"physical shortcut loads equipped drill")
	game.queue_free()
	await process_frame
	set_text(location,"{incomplete")
	var repaired := Expedition.new(location)
	check(repaired.store.recovered and repaired.ledger.data.forged,"corrupt primary falls back to a valid previous checkpoint")
	check(repaired.equip("gatewright"),"recovered slot can be updated")
	check(not Expedition.new(location).store.recovered,"checkpoint healed on the next proper write")
	set_text(location,'{"version":99}')
	var future := Expedition.new(location)
	check(future.store.issue.contains("newer") and not future.store.save_checkpoint(Ledger.DEFAULTS),"future format does not get downgraded")
	check(FileAccess.get_file_as_string(location) == '{"version":99}',"unrecognised future content survives unchanged")
	var invalid := Ledger.DEFAULTS.duplicate()
	invalid.cache = true
	check(not Ledger.valid(invalid),"a forged/chest state cannot skip the earlier gate")
	check(not Ledger.valid({"version":1}),"incomplete documents are invalid")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(location+suffix))
	print("Forge checkpoints: %s passed, %s failed." % [passed,failed])
	quit(int(failed > 0))

extends "res://tests/fallen_route_smoke.gd"
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Fittings = preload("res://combat/shield_fitting.gd")
const Main = preload("res://scenes/fallen_gate.tscn")
var path := "user://fitting-test-%s.json" % OS.get_process_id()

func _initialize() -> void:
	run.call_deferred()

func fixture() -> Dictionary:
	var data := Ledger.DEFAULTS.duplicate()
	for flag in ["sentinel","cache","returned","signal","gatekeeper","pump_bled","blacksteel"]:
		data[flag] = true
	return data

func write(data: Dictionary) -> void:
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code,true)
	await physics_frame
	await physics_frame
	key(code,false)
	await physics_frame

func run() -> void:
	var v5 := fixture()
	v5.erase("fitting")
	v5.erase("crew_rescued")
	v5.erase("crew_isolated")
	v5.erase("canal_bridge")
	v5.erase("devourer")
	v5.version = 5
	write(v5)
	var ex := Expedition.new(path)
	check(ex.at_forge and ex.ledger.data.fitting == Fittings.NONE and ex.ledger.blacksteel_stock() == 1,"v5 save migrates with salvage still unspent")
	var bad_data := fixture()
	bad_data.blacksteel = false
	bad_data.fitting = Fittings.BRACE
	check(not Ledger.valid(bad_data),"invalid fitted piece without found stock rejected")
	bad_data = fixture()
	bad_data.fitting = "unverified"
	check(not Ledger.valid(bad_data),"unknown fitting IDs rejected")
	check(not ex.fit_blacksteel("unverified") and ex.ledger.blacksteel_stock() == 1,"bad ID has no side effect at forge")
	ex.reset_or_drill()
	check(not ex.fit_blacksteel(Fittings.BRACE) and ex.route.fighter.fitting == Fittings.NONE,"cannot fit a shield in combat")
	ex.reset_or_drill()
	var stage := ProjectSettings.globalize_path(path+".new")
	DirAccess.make_dir_absolute(stage)
	check(not ex.fit_blacksteel(Fittings.BRACE) and ex.ledger.blacksteel_stock() == 1 and Expedition.new(path).ledger.blacksteel_stock() == 1,"failed checkpoint rolls back stock and fitting")
	DirAccess.remove_absolute(stage)
	check(ex.fit_blacksteel(Fittings.BRACE) and ex.ledger.blacksteel_stock() == 0 and ex.ledger.iron() == 1,"first fit spends exactly one blacksteel and no iron")
	check(not ex.fit_blacksteel(Fittings.BRACE),"same fitting is a no-op")
	ex.reset_or_drill()
	var f := ex.route.fighter
	f.stamina = 40
	f.aim(Vector2.RIGHT)
	f.guard(true)
	check(f.take_damage(25,Vector2.RIGHT) == "perfect" and f.stamina == 52 and f.hp == 100,"Oath Brace refunds twelve stamina after a real perfect block")
	f.stamina = 95
	check(f.take_damage(25,Vector2.RIGHT) == "perfect" and f.stamina == 100,"refund clamps at stamina maximum")
	f.stamina = 22
	check(not f.dodge(Vector2.UP),"Brace does not also grant the cheaper dodge")
	f.guard_age = Fighter.PARRY_TICKS
	f.stamina = 40
	check(f.take_damage(24,Vector2.RIGHT) == "blocked" and f.stamina == 28,"ordinary guard does not earn refund")
	ex.reset_or_drill()
	check(ex.fit_blacksteel(Fittings.FLEET) and ex.ledger.blacksteel_stock() == 0,"refit uses same blank and does not duplicate stock")
	ex = Expedition.new(path)
	check(ex.ledger.data.fitting == Fittings.FLEET and ex.ledger.blacksteel_stock() == 0,"slot and stock survive cold restart")
	ex.reset_or_drill()
	f = ex.route.fighter
	f.stamina = 20
	check(f.dodge(Vector2.UP) and f.stamina == 2,"Fleet Hinge can dodge below the normal cost")
	while f.phase == Fighter.Phase.DODGE: f.step()
	f.aim(Vector2.RIGHT)
	f.guard(true)
	check(f.take_damage(25,Vector2.RIGHT) == "perfect" and f.stamina == 2,"Fleet does not accumulate the previous Brace refund")
	var game := Main.instantiate()
	game.save_path = path
	root.add_child(game)
	await process_frame
	await tap(KEY_K)
	check(game.fitting_tab and game.fitting_selected == 1,"forge input opens fitting tab on current piece")
	await tap(KEY_A)
	await tap(KEY_E)
	check(game.expedition.ledger.data.fitting == Fittings.BRACE,"physical keyboard inputs select and refit")
	await tap(KEY_K)
	check(not game.fitting_tab,"same action returns to axes")
	game.queue_free()
	await process_frame
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Blacksteel fittings: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

extends SceneTree
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Fighter = preload("res://combat/fighter.gd")
const Kit = Ledger.Kit
const Game = preload("res://scenes/fallen_gate.tscn")

var ok := 0
var bad := 0

func check(result: bool, label: String) -> void:
	if result:
		ok += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	for hero: String in [Kit.DURGAN,Kit.THRAIN]:
		var path := "user://hero-recipe-%s-%s" % [OS.get_process_id(),hero]
		var data := Ledger.new_run(hero)
		var id: String = Ledger.SIDE_IDS[hero]
		var stock: Ledger.Profile = Ledger.STOCKS[hero]
		var side: Ledger.Profile = Ledger.SIDES[hero]
		var store := Store.new(path)
		var old := data.duplicate()
		old.version = 31
		for version in range(31+1,Ledger.VERSION+1):
			for key in Ledger.ADDITIONS[version]:
				old.erase(key)
		var expected_migration := data.duplicate()
		expected_migration.journey_partial = true
		check(Ledger.normalize(old) == expected_migration,"valid v31 migration: "+hero)
		var broken := old.duplicate()
		broken.forged = true
		broken.equipped = id
		broken.sentinel = true
		broken.cache = true
		broken.returned = true
		check(Ledger.normalize(broken).is_empty(),"v31 could never have a recipe for "+hero)
		check(store.save_checkpoint(data),"save fresh hero "+hero)
		var ex := Expedition.new(path)
		check(not ex.use_forge() and not ex.equip(id),"cannot craft or equip before courier return")
		for flag in ["sentinel","cache","returned"]:
			data[flag] = true
		check(store.save_checkpoint(data),"completed courier checkpoint")
		ex = Expedition.new(path)
		check(ex.at_forge and ex.ledger.iron() == 1 and not ex.equip(id),"can't equip owned starter's sidegrade before crafting")
		var bad_stage := ProjectSettings.globalize_path(path+".new")
		DirAccess.make_dir_absolute(bad_stage)
		check(not ex.use_forge() and ex.ledger.iron() == 1 and ex.ledger.weapon_ids().size() == 1 and store.load_checkpoint() == data,"staging failure retains both memory and disk")
		DirAccess.remove_absolute(bad_stage)
		var game = Game.instantiate()
		game.save_path = path
		root.add_child(game)
		await process_frame
		check(game.forge_selected == 1,"first forge highlights available recipe")
		await tap(KEY_E)
		check(game.expedition.ledger.equipped() == stock and game.expedition.ledger.iron() == 0,"first confirm crafts without auto-equip")
		check(not game.expedition.use_forge() and not game.expedition.equip("gatewright"),"can't craft twice or equip Borin's axe")
		await tap(KEY_E)
		check(game.expedition.ledger.equipped() == side,"second confirm equips")
		check(Expedition.new(path).ledger.equipped() == side,"forged profile survives cold restart")
		await tap(KEY_Q)
		var f: Fighter = game.route.fighter
		check(game.expedition.drill and f.profile == side and f.kit.id == hero,"drill uses alternate profile with original combat mechanic")
		f.aim(Vector2.RIGHT)
		if hero == Kit.DURGAN:
			check(side.heavy.x < stock.heavy.x and side.heavy.z < stock.heavy.z and side.reach_px.y < stock.reach_px.y,"Crowfoot is compact and recovers faster")
			f.kit.fury = Kit.FULL_FURY
		else:
			check(side.arc_cosine.y < stock.arc_cosine.y and side.stamina_cost.y < stock.stamina_cost.y and side.heavy.x > stock.heavy.x,"Kilnward buys spread and stamina with a slower swing")
		check(f.attack(1),"alternate heavy starts")
		for i in range(side.heavy.x):
			f.step()
		var delta := Vector2(40,0) if hero == Kit.DURGAN else Vector2(18,36)
		var damage := f.strike(delta,7)
		check(damage == side.heavy.w+(Kit.FURY_BONUS if hero == Kit.DURGAN else 0),"new heavy deals intended damage at test angle")
		check(f.kit.fury == 0 if hero == Kit.DURGAN else f.kit.ward,"Fury spend/ward inscription still fires")
		await tap(KEY_Q)
		await tap(KEY_A)
		await tap(KEY_E)
		check(game.expedition.ledger.equipped() == stock and not game.expedition.use_forge(),"can return to starter without restoring the resource")
		await tap(KEY_D)
		await tap(KEY_E)
		await tap(KEY_R)
		check(game.expedition.in_gallery and game.route.fighter.profile == side,"entered campaign field with the selected upgrade")
		game.queue_free()
		await process_frame
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Class forge recipes: %d passed, %d failed." % [ok,bad])
	quit(int(bad > 0))

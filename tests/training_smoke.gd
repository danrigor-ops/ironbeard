extends SceneTree
const Game = preload("res://scenes/fallen_gate.tscn")
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Discipline = preload("res://progression/discipline.gd")
const Fighter = preload("res://combat/fighter.gd")

var good := 0
var bad := 0

func check(ok: bool, label: String) -> void:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)

func _initialize() -> void:
	run.call_deferred()

func tap(action: String) -> void:
	Input.action_press(action)
	for i in range(2):
		await physics_frame
	Input.action_release(action)
	await physics_frame

func late_guard(mask: int) -> String:
	var f := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,mask)
	f.aim(Vector2.RIGHT)
	f.guard(true)
	for i in range(8):
		f.step()
	return f.take_damage(24,Vector2.RIGHT)

func late_roll(mask: int) -> String:
	var f := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,mask)
	f.dodge(Vector2.RIGHT)
	for i in range(11):
		f.step()
	return f.take_damage(24,Vector2.ZERO)

func run() -> void:
	var ledger := Ledger.new()
	check(ledger.level() == 1 and ledger.experience() == 0 and ledger.training_points() == 0,"fresh run does not have points")
	check(not ledger.learn(Discipline.BRACE),"training requires experience")
	check(Discipline.level_for(99) == 1 and Discipline.level_for(100) == 2 and Discipline.level_for(230) == 3,"first level thresholds")
	check(Discipline.level_for(1000000) == Discipline.CAP,"level cap is bounded")
	check(ledger.capture_route(true,true,true,true) and ledger.level() == 2 and ledger.experience() == 100 and ledger.training_points() == 1,"real first expedition facts award one usable point")
	check(not ledger.capture_route(true,true,true,true) and ledger.experience() == 100,"same expedition cannot be farmed")
	check(ledger.capture_signal() and ledger.capture_shift_log() and ledger.capture_gatekeeper() and ledger.level() == 3 and ledger.experience() == 240,"story discovery and a distinct boss contribute new XP")
	check(ledger.learn(Discipline.BRACE) and not ledger.learn(Discipline.BRACE) and ledger.learn(Discipline.STEP) and not ledger.learn(Discipline.HEW),"distinct techniques spend one point each, never twice")
	var invalid := ledger.snapshot()
	invalid.discipline_mask = Discipline.ALL
	check(not Ledger.valid(invalid),"checkpoint cannot spend more points than earned")
	invalid.discipline_mask = 2.5
	check(not Ledger.valid(invalid),"fractional masks are rejected")
	check(late_guard(0) == "blocked" and late_guard(Discipline.BRACE) == "perfect","actual guard response changes at the earned timing edge")
	check(late_roll(0) == "hit" and late_roll(Discipline.STEP) == "evaded","rolled hazard response changes at earned timing edge")
	var trained := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.HEW)
	var normal := Fighter.new(Ledger.STOCK)
	trained.stamina = normal.attack_cost(1)-4
	normal.stamina = trained.stamina
	check(trained.attack_cost(0) == normal.attack_cost(0) and not normal.attack(1) and trained.attack(1) and trained.stamina == 0,"heavy economy changes a real action without buffing light")
	var path := "user://training-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	var old := ledger.snapshot()
	old.version = 29
	old.erase("discipline_mask")
	old.erase("hero")
	old.erase("brake_record")
	old.erase("brake_mantle")
	old.erase("bell_clapper")
	old.erase("bell_restored")
	old.erase("bell_dressing_used")
	old.erase("survey_mode")
	old.erase("survey_lift")
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var ex := Expedition.new(path)
	check(ex.at_forge and ex.ledger.experience() == 240 and ex.ledger.training_points() == 2 and ex.route.fighter.discipline_mask == 0,"v29 migration credits XP but assigns no technique")
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(path+".new"))
	check(not ex.learn_discipline(Discipline.BRACE) and ex.ledger.training_points() == 2 and ex.route.fighter.discipline_mask == 0,"write failure cannot grant or charge training")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".new"))
	var game := Game.instantiate()
	game.save_path = path
	root.add_child(game)
	await physics_frame
	await tap("field_pack")
	await tap("light")
	check(game.pack.open and game.pack.training_page and game.expedition.at_forge,"training tab opens without attacking")
	await tap("move_down")
	await tap("interact")
	check(game.expedition.ledger.training_points() == 1 and game.route.fighter.discipline_mask == Discipline.STEP,"mapped selection buys the requested technique")
	await tap("field_pack")
	await tap("switch_profile")
	check(game.expedition.drill and game.route.fighter.discipline_mask == Discipline.STEP and not game.expedition.learn_discipline(Discipline.HEW),"training follows practice but cannot be purchased in it")
	check(game.expedition.ledger.experience() == 240,"practice start does not add experience")
	var cold := Expedition.new(path)
	check(cold.at_forge and cold.route.fighter.discipline_mask == Discipline.STEP and cold.ledger.training_points() == 1,"trained technique survives full reload and restores fighter")
	game.queue_free()
	await process_frame
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Earned experience and training: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

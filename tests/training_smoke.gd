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

func heavy_contact(f: Fighter, target := 81) -> int:
	f.aim(Vector2.RIGHT)
	if not f.attack(1):
		return 0
	for i in range(80):
		if f.phase == Fighter.Phase.ACTIVE: break
		f.step()
	return f.strike(Vector2(24,0),target)

func check_signatures() -> void:
	for hero: String in Ledger.Kit.IDS:
		var state := Ledger.new_run(hero)
		for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper"]:
			state[key] = true
		var l := Ledger.new()
		check(l.restore(state) and l.training_points() == 2,"class starts from the same two earned points: "+hero)
		check(not l.learn(Discipline.SIGNATURE),"signature is gated by the class prerequisite: "+hero)
		check(l.learn(Discipline.prerequisite(hero)) and l.learn(Discipline.SIGNATURE) and l.training_points() == 0,"each signature spends a separate point: "+hero)
		var copy := l.snapshot()
		check(Ledger.valid(copy) and not l.learn(Discipline.SIGNATURE),"trained class is valid and cannot learn twice: "+hero)
		copy.discipline_mask = Discipline.SIGNATURE
		check(not Ledger.valid(copy),"checkpoint rejects missing class prerequisite: "+hero)
		var v50 := l.snapshot()
		v50.version = 50
		for v in range(51,Ledger.VERSION+1):
			for key in Ledger.ADDITIONS[v]: v50.erase(key)
		check(Ledger.normalize(v50).is_empty(),"v50 cannot claim a v51 technique: "+hero)
		v50.discipline_mask = Discipline.prerequisite(hero)
		var migrated := Ledger.normalize(v50)
		check(not migrated.is_empty() and migrated.version == Ledger.VERSION and migrated.discipline_mask == Discipline.prerequisite(hero),"v50 keeps old training but never grants the signature: "+hero)
	var reprisal := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.SIGNATURE|Discipline.BRACE)
	reprisal.aim(Vector2.RIGHT)
	reprisal.guard(true)
	check(reprisal.take_damage(24,Vector2.RIGHT) == "perfect" and reprisal.reprisal_ticks == 60,"Borin's perfect guard arms the counter")
	reprisal.guard(false)
	check(heavy_contact(reprisal) == reprisal.current.w+8 and reprisal.reprisal_ticks == 0 and reprisal.strike(Vector2(24,0),82) == reprisal.current.w,"only the next heavy contact receives reprisal")
	var late := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.SIGNATURE|Discipline.BRACE)
	late.aim(Vector2.RIGHT)
	late.guard(true)
	late.take_damage(24,Vector2.RIGHT)
	late.guard(false)
	for i in range(60): late.step()
	check(heavy_contact(late) == late.current.w,"reprisal is not banked after one second")
	var fury := Fighter.new(Ledger.STOCKS[Ledger.Kit.DURGAN],Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.STEP|Discipline.SIGNATURE,Ledger.Kit.DURGAN)
	fury.stamina = 72
	fury.kit.fury = 3
	var cost := fury.attack_cost(1)
	check(heavy_contact(fury) == fury.current.w+Ledger.Kit.FURY_BONUS and fury.stamina == 72-cost+12 and fury.kit.fury == 0,"full Fury grants the usual hit and 12 stamina once")
	fury.strike(Vector2(24,0),82)
	check(fury.stamina == 72-cost+12,"same swing cannot refund a second target")
	var ward := Fighter.new(Ledger.STOCKS[Ledger.Kit.THRAIN],Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.HEW|Discipline.SIGNATURE,Ledger.Kit.THRAIN)
	check(heavy_contact(ward) > 0 and ward.kit.ward,"Thrain still has to land a heavy to inscribe the ward")
	ward.take_damage(7,Vector2.ZERO)
	check(ward.hp == 93 and ward.kit.ward,"radial hazards still bypass the ward without consuming it")
	ward.take_damage(18,Vector2.LEFT)
	check(ward.hp == 89 and not ward.kit.ward,"deep ward absorbs 14 from exactly one weapon hit")

func check_masteries() -> void:
	for hero: String in Ledger.Kit.IDS:
		var state := Ledger.new_run(hero)
		for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer"]:
			state[key] = true
		var l := Ledger.new()
		check(l.restore(state) and l.training_points() == 3,"campaign level four opens the third point: "+hero)
		check(not l.learn(Discipline.MASTERY),"mastery requires the class signature")
		check(l.learn(Discipline.prerequisite(hero)) and not l.learn(Discipline.MASTERY) and l.learn(Discipline.SIGNATURE) and l.learn(Discipline.MASTERY) and l.training_points() == 0,"mastery spends a point after signature: "+hero)
		var save := l.snapshot()
		check(Ledger.valid(save),"mastery is valid with the earned points and prerequisite")
		save.version = 59
		check(Ledger.normalize(save).is_empty(),"v59 cannot contain mastery: "+hero)
		save.discipline_mask &= ~Discipline.MASTERY
		check(Ledger.normalize(save).get("discipline_mask",-1) == save.discipline_mask,"v59 keeps the earlier signature")
		check(ThemeDB.fallback_font.get_string_size(Discipline.details(Discipline.MASTERY,hero)[1],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x <= 505,"mastery description fits the native panel")
	var borin := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.BRACE|Discipline.SIGNATURE|Discipline.MASTERY)
	borin.aim(Vector2.RIGHT)
	borin.guard(true)
	borin.take_damage(24,Vector2.RIGHT)
	borin.guard(false)
	borin.attack(0)
	for i in range(40):
		if borin.phase == Fighter.Phase.ACTIVE: break
		borin.step()
	check(borin.strike(Vector2(24,0),101) == borin.current.w+5 and borin.reprisal_ticks == 0 and borin.strike(Vector2(24,0),102) == borin.current.w,"Borin spends reprisal once on the fast counter")
	var durgan := Fighter.new(Ledger.STOCKS[Ledger.Kit.DURGAN],Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.STEP|Discipline.SIGNATURE|Discipline.MASTERY,Ledger.Kit.DURGAN)
	durgan.aim(Vector2.RIGHT)
	durgan.guard(true)
	check(durgan.take_damage(24,Vector2.RIGHT) == "perfect" and durgan.kit.fury == 1 and durgan.hp == 100,"Durgan earns Fury from a perfect block rather than taking the hit")
	for i in range(10): durgan.step()
	check(durgan.take_damage(24,Vector2.RIGHT) == "blocked" and durgan.kit.fury == 1,"ordinary blocks do not also build Fury")
	var thrain := Fighter.new(Ledger.STOCKS[Ledger.Kit.THRAIN],Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.HEW|Discipline.SIGNATURE|Discipline.MASTERY,Ledger.Kit.THRAIN)
	heavy_contact(thrain)
	var stamina := thrain.stamina
	thrain.take_damage(7,Vector2.ZERO)
	check(thrain.kit.ward and thrain.stamina == stamina,"environmental hits cannot spend the ward or grant stamina")
	thrain.take_damage(18,Vector2.LEFT)
	check(not thrain.kit.ward and thrain.hp == 89 and thrain.stamina == stamina+10,"ward absorption still works and restores stamina once")
	thrain.take_damage(9,Vector2.LEFT)
	check(thrain.stamina == stamina+10,"a second hit cannot refund the spent ward")

func run() -> void:
	check_signatures()
	check_masteries()
	var stone := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.BRACE|Discipline.STONE_GUARD)
	var stock_guard := Fighter.new(Ledger.STOCK)
	stone.guard(true)
	stock_guard.guard(true)
	for i in range(12):
		stone.step()
		stock_guard.step()
	check(stone.take_damage(25,Vector2.DOWN) == "blocked" and stock_guard.take_damage(25,Vector2.DOWN) == "blocked","stone guard applies only on normal frontal blocks")
	check(stone.hp == 97 and stock_guard.hp == 95 and stone.stamina == stock_guard.stamina,"stone guard reduces chip by two without changing block stamina")
	stone.take_damage(10,Vector2.UP)
	stock_guard.take_damage(10,Vector2.UP)
	check(stone.hp == 87 and stock_guard.hp == 85,"rear hits receive no stone guard protection")
	var defense_ledger := Ledger.new()
	defense_ledger.capture_route(true,true,true,true)
	defense_ledger.capture_signal()
	defense_ledger.capture_shift_log()
	defense_ledger.capture_gatekeeper()
	check(not defense_ledger.learn(Discipline.STONE_GUARD) and defense_ledger.learn(Discipline.BRACE) and defense_ledger.learn(Discipline.STONE_GUARD),"stone guard needs shield timing and a second point")
	var old_stone := defense_ledger.snapshot()
	old_stone.version = 55
	old_stone.erase("vault_crew_register")
	old_stone.erase("aqueduct_harness")
	old_stone.erase("aqueduct_riveter")
	check(Ledger.normalize(old_stone).is_empty(),"older checkpoints cannot claim stone guard")
	old_stone.discipline_mask = Discipline.BRACE
	check(Ledger.normalize(old_stone).get("discipline_mask") == Discipline.BRACE,"v55 preserves earlier shield timing")
	var return_step := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.STEP|Discipline.RETURN_STEP)
	check(return_step.dodge(Vector2.DOWN),"return step begins a paid roll")
	return_step.step()
	return_step.step()
	check(return_step.take_damage(20,Vector2.UP) == "evaded" and return_step.stamina == 82,"successful roll refunds six stamina")
	check(return_step.take_damage(20,Vector2.UP) == "evaded" and return_step.stamina == 82,"multiple contacts cannot multiply the refund")
	for i in range(18): return_step.step()
	check(return_step.dodge(Vector2.DOWN),"another paid roll is available")
	return_step.step()
	return_step.step()
	var before_roll := return_step.stamina
	check(return_step.take_damage(20,Vector2.UP) == "evaded" and return_step.stamina == before_roll+6,"new roll permits a single new reward")
	var r := Ledger.new()
	r.capture_route(true,true,true,true)
	r.capture_signal()
	r.capture_shift_log()
	r.capture_gatekeeper()
	check(not r.learn(Discipline.RETURN_STEP) and r.learn(Discipline.STEP) and r.learn(Discipline.RETURN_STEP),"return step requires late step and a second point")
	var old_return := r.snapshot()
	old_return.version = 54
	old_return.erase("vault_crew_register")
	old_return.erase("aqueduct_harness")
	old_return.erase("aqueduct_riveter")
	check(Ledger.normalize(old_return).is_empty(),"v54 cannot claim return step")
	old_return.discipline_mask = Discipline.STEP
	check(Ledger.normalize(old_return).get("discipline_mask") == Discipline.STEP,"v54 retains existing late step")
	var bad_return := r.snapshot()
	bad_return.discipline_mask = Discipline.RETURN_STEP
	check(not Ledger.valid(bad_return),"return step without prerequisite rejected")
	var breath := Fighter.new(Ledger.STOCK,Ledger.Fittings.NONE,Ledger.Gear.NONE,Discipline.HEW|Discipline.BREATH)
	var plain := Fighter.new(Ledger.STOCK)
	breath.stamina = 40
	plain.stamina = 40
	for i in range(6):
		breath.step()
		plain.step()
	check(breath.stamina == 43 and plain.stamina == 42,"measured breath restores one extra stamina per six ready ticks")
	breath.guard(true)
	for i in range(6): breath.step()
	check(breath.stamina == 43,"measured breath does not regenerate while guarding")
	var b := Ledger.new()
	b.capture_route(true,true,true,true)
	b.capture_signal()
	b.capture_shift_log()
	b.capture_gatekeeper()
	check(not b.learn(Discipline.BREATH) and b.learn(Discipline.HEW) and b.learn(Discipline.BREATH),"breath requires heavy economy and a second point")
	var v53 := b.snapshot()
	v53.version = 53
	v53.erase("vault_crew_register")
	v53.erase("aqueduct_harness")
	v53.erase("aqueduct_riveter")
	check(Ledger.normalize(v53).is_empty(),"legacy save cannot claim new technique")
	v53.discipline_mask = Discipline.HEW
	check(Ledger.normalize(v53).get("discipline_mask") == Discipline.HEW,"v53 keeps old skill")
	var invalid_breath := b.snapshot()
	invalid_breath.discipline_mask = Discipline.BREATH
	check(not Ledger.valid(invalid_breath),"breath without prerequisite rejected")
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
	for version in range(29+1,Ledger.VERSION+1):
		for key in Ledger.ADDITIONS[version]:
			old.erase(key)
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
	await tap("move_up")
	check(game.pack.training_selection == 7,"training can cycle backward to the class mastery row")
	await tap("interact")
	check(game.expedition.ledger.training_points() == 2,"locked class mastery cannot spend a point through the UI")
	await tap("move_down")
	await tap("move_down")
	await tap("interact")
	check(game.expedition.ledger.training_points() == 1 and game.route.fighter.discipline_mask == Discipline.STEP,"mapped selection buys the requested technique")
	await tap("field_pack")
	await tap("switch_profile")
	check(game.expedition.drill and game.route.fighter.discipline_mask == Discipline.STEP and not game.expedition.learn_discipline(Discipline.HEW),"training follows practice but cannot be purchased in it")
	check(game.expedition.ledger.experience() == 240,"practice start does not add experience")
	var cold := Expedition.new(path)
	check(cold.at_forge and cold.route.fighter.discipline_mask == Discipline.STEP and cold.ledger.training_points() == 1,"trained technique survives full reload and restores fighter")
	var v51_path := path+"-signature"
	var v50 := ledger.snapshot()
	v50.version = 50
	for v in range(51,Ledger.VERSION+1):
		for key in Ledger.ADDITIONS[v]: v50.erase(key)
	v50.discipline_mask = Discipline.BRACE
	var seed := FileAccess.open(v51_path,FileAccess.WRITE)
	seed.store_string(JSON.stringify(v50))
	seed.close()
	var signature_run := Expedition.new(v51_path)
	check(signature_run.at_forge and signature_run.learn_discipline(Discipline.SIGNATURE),"an existing v50 forge save can learn its new signature")
	var reloaded := Expedition.new(v51_path)
	check(reloaded.route.fighter.discipline_mask == (Discipline.BRACE|Discipline.SIGNATURE) and reloaded.ledger.training_points() == 0,"cold Continue restores the purchased signature and spent point")
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(v51_path+".new"))
	check(not reloaded.reset_training() and reloaded.route.fighter.discipline_mask == (Discipline.BRACE|Discipline.SIGNATURE) and reloaded.ledger.training_points() == 0,"failed respec write restores both skills and points")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(v51_path+".new"))
	check(reloaded.reset_training() and reloaded.route.fighter.discipline_mask == 0 and reloaded.ledger.training_points() == 2 and reloaded.ledger.experience() == 240,"respec refunds both points but never changes XP")
	check(not reloaded.reset_training() and reloaded.learn_discipline(Discipline.HEW) and reloaded.learn_discipline(Discipline.STEP),"can reallocate but cannot refund twice")
	var respecced := Expedition.new(v51_path)
	check(respecced.route.fighter.discipline_mask == (Discipline.HEW|Discipline.STEP) and respecced.ledger.training_points() == 0,"cold reload retains new training choice")
	check(not game.expedition.reset_training(),"cannot respec during a drill")
	var reset_game := Game.instantiate()
	reset_game.save_path = v51_path
	root.add_child(reset_game)
	await physics_frame
	await tap("field_pack")
	await tap("light")
	await tap("guard")
	check(reset_game.pack.reset_pending and reset_game.expedition.ledger.training_points() == 0,"first guard press only asks for confirmation")
	await tap("move_down")
	check(not reset_game.pack.reset_pending and reset_game.expedition.ledger.training_points() == 0,"moving selection cancels confirmation")
	await tap("guard")
	await tap("guard")
	check(not reset_game.pack.reset_pending and reset_game.expedition.ledger.training_points() == 2 and reset_game.route.fighter.discipline_mask == 0,"second deliberate guard press applies respec")
	reset_game.queue_free()
	await process_frame
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(v51_path+suffix))
	game.queue_free()
	await process_frame
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Earned experience and training: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

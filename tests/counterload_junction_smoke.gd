extends SceneTree
const Exp = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Journal = preload("res://progression/contract_journal.gd")
const Survey = Exp.Survey
const Mine = Exp.Mine
const Court = Exp.Court
const Game = preload("res://scenes/fallen_gate.tscn")
const Fighter = Survey.Fighter

var ok := 0
var bad := 0

func _initialize() -> void:
	run.call_deferred()

func check(result: bool, label: String) -> bool:
	if result:
		ok += 1
	else:
		bad += 1
		printerr("FAIL: "+label)
	return result

func walk(ex: Exp, points: Array) -> bool:
	for at: Vector2 in points:
		for i in range(400):
			var delta := at-ex.route.player
			if delta.length() < 2 or ex.route.fighter.hp <= 0:
				break
			ex.field_tick(delta.normalized(),"",false)
		if not check(ex.route.player.distance_to(at) < 2, "walked to %s (%s)" % [at,ex.route.player]):
			return false
	return true

func tap(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	ev.pressed = false
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	await physics_frame

func run() -> void:
	var data := Ledger.new_run(Ledger.Kit.BORIN)
	for key in ["shortcut","sentinel","cache","returned","signal","gatekeeper","pump_bled"]:
		data[key] = true
	var old := data.duplicate()
	old.version = 34
	for version in range(34+1,Ledger.VERSION+1):
		for key in Ledger.ADDITIONS[version]:
			old.erase(key)
	var expected_migration := data.duplicate()
	expected_migration.journey_partial = true
	check(Ledger.normalize(old) == expected_migration,"prior v34 has no survey or false shortcut")
	var invalid := data.duplicate()
	invalid.survey_lift = true
	check(not Ledger.valid(invalid),"lift without a recovered survey is impossible")
	check(Journal.entry(Journal.SURVEY,data).state == "OPEN","journal surfaces opened annex")
	var unbled := Mine.new()
	unbled.player = Mine.SURVEY_DOOR
	unbled.interact()
	check(not unbled.survey_requested,"unrelieved mine pressure locks entry")
	for mode: String in [Survey.BRACED,Survey.DIRECT]:
		await exercise(mode,data)
	print("Counterload Junction: %d passed, %d failed." % [ok,bad])
	quit(int(bad > 0))

func exercise(mode: String,data: Dictionary) -> void:
	var path := "user://survey-%s-%s" % [OS.get_process_id(),mode]
	var store := Store.new(path)
	check(store.save_checkpoint(data),"write valid pressure-relieved start")
	var ex := Exp.new(path)
	check(not ex.enter_survey_lift() and ex.enter_gallery(),"no fast travel before commission")
	ex._enter_landing(ex.route as Exp.Gallery)
	ex._enter_court(ex.route as Exp.Landing)
	ex._enter_mine(ex.route as Court)
	if not walk(ex,[Vector2(80,208),Vector2(208,208),Vector2(208,240),Vector2(496,240),Vector2(496,272),Mine.SURVEY_DOOR]):
		cleanup(path)
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	if not check(ex.route is Survey,"actual Pumpworks door reaches optional arena"):
		cleanup(path)
		return
	var survey := ex.route as Survey
	var fixture := Survey.new()
	fixture.mode = mode
	fixture.player = fixture.enemy-Vector2(29,0)
	fixture.foe_direction = Vector2.LEFT
	fixture.foe_state = Survey.Sentry.WINDUP
	fixture.rushing = true
	fixture.rush_ticks = 5
	fixture.step(Vector2.ZERO)
	check(fixture.fighter.hp == (79 if mode == Survey.BRACED else 66),"chosen rail changes charge damage")
	var lever := Survey.GROUND if mode == Survey.BRACED else Survey.POWER
	if not walk(ex,[Vector2(144,176),Vector2(144,lever.y),lever]):
		cleanup(path)
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(survey.mode == mode and survey.walkable(Survey.HAUL_GATE) == (mode == Survey.DIRECT),"controls change the real haulage gate")
	var approach := [Vector2(208,48),Vector2(336,48),Vector2(336,176)] if mode == Survey.BRACED else [Survey.HAUL_GATE,Vector2(336,208),Vector2(340,176)]
	if not walk(ex,approach):
		cleanup(path)
		return
	var saw_charge := false
	for i in range(1400):
		if survey.foe_state == Survey.Sentry.DEAD or survey.fighter.hp <= 0:
			break
		var delta := survey.enemy-survey.player
		if survey.rushing:
			saw_charge = true
		survey.fighter.aim(delta)
		var guard := survey.rushing and delta.length() <= 39
		var hit := survey.foe_state in [Survey.Sentry.STAGGER,Survey.Sentry.RECOVER] and survey.foe_ticks >= 14 and delta.length() <= 48 and survey.fighter.phase == Fighter.Phase.IDLE
		ex.field_tick(delta.normalized() if not survey.rushing and delta.length() > 42 else Vector2.ZERO,"light" if hit else "",guard)
	if not check(saw_charge and survey.foe_state == Survey.Sentry.DEAD and survey.fighter.hp > 0,"legal attacks beat the charging hauler in "+mode+" (%d/%d)" % [survey.fighter.hp,survey.foe_hp]):
		cleanup(path)
		return
	if not walk(ex,[Vector2(survey.player.x,112),Vector2(464,112),Survey.MARK]):
		cleanup(path)
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(store.load_checkpoint().survey_mode == mode and not ex.ledger.data.survey_lift,"plate saves chosen route without gifting the lift")
	check(Journal.entry(Journal.SURVEY,ex.ledger.data).state == "RETURN","contract now calls for a return to the forge")
	ex.reset_or_drill()
	check(ex.route is Mine and ex.route.player == Mine.SURVEY_DOOR,"retreat to the real Pumpworks gate")
	ex.reset_or_drill()
	ex.reset_or_drill()
	ex.reset_or_drill()
	var stage := ProjectSettings.globalize_path(path+".new")
	DirAccess.make_dir_absolute(stage)
	ex.reset_or_drill()
	check(ex.at_forge and not ex.ledger.data.survey_lift and store.load_checkpoint().survey_mode == mode,"failed commission preserves the survey without gifting fast travel")
	DirAccess.remove_absolute(stage)
	var game = Game.instantiate()
	game.save_path = path
	root.add_child(game)
	await process_frame
	check(game.expedition.ledger.data.survey_lift and game.expedition.at_forge,"cold forge handover commissions the lift")
	await tap(KEY_T)
	check(game.route is Mine and game.route.shortcut_open and game.expedition.court_return is Court and game.expedition.court_return.foe_state == Court.Sentry.DEAD,"mapped lift preserves cleared mine, court and return chain")
	await tap(KEY_Q)
	check(game.route is Court and not game.expedition.at_forge,"lift still has a safe return route")
	game.queue_free()
	cleanup(path)

func cleanup(path: String) -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))

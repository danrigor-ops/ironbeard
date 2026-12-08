extends SceneTree
const Exp = preload("res://progression/expedition.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Bell = Exp.Bell
const Gallery = Exp.Gallery
const Fighter = Bell.Fighter
const Game = preload("res://scenes/fallen_gate.tscn")

var ok := 0
var bad := 0

func check(flag: bool, label: String) -> bool:
	if flag:
		ok += 1
	else:
		bad += 1
		printerr("FAIL: "+label)
	return flag

func walk(ex: Exp, points: Array) -> bool:
	for at: Vector2 in points:
		for i in range(400):
			var delta := at-ex.route.player
			if delta.length() < 2 or ex.route.fighter.hp <= 0:
				break
			ex.field_tick(delta.normalized(),"",false)
		if not check(ex.route.player.distance_to(at) < 2, "walked to %s" % at):
			return false
	return true

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var path := "user://bell-contract-%s" % OS.get_process_id()
	var data := Ledger.new_run(Ledger.Kit.THRAIN)
	for key in ["shortcut","sentinel","cache","returned","signal"]:
		data[key] = true
	var old := data.duplicate()
	old.version = 33
	for version in range(34,Ledger.VERSION+1):
		for key in Ledger.ADDITIONS[version]:
			old.erase(key)
	var expected_migration := data.duplicate()
	expected_migration.journey_partial = true
	check(Ledger.normalize(old) == expected_migration,"older v33 gets neither the contract nor free medicine")
	var impossible := data.duplicate()
	impossible.bell_dressing_used = true
	check(not Ledger.valid(impossible),"medicine cannot exist before the bell is restored")
	var gallery := Gallery.new()
	gallery.player = Gallery.BELL_DOOR
	gallery.interact()
	check(not gallery.bell_requested,"unlit shutter keeps annex closed")
	var fixture := Bell.new()
	fixture.player = fixture.enemy-Vector2(45,0)
	fixture.foe_direction = Vector2.LEFT
	fixture.foe_state = Bell.Sentry.WINDUP
	fixture.foe_ticks = 1
	fixture.step(Vector2.ZERO)
	check(fixture.answering and fixture.foe_state == Bell.Sentry.WINDUP and fixture.fighter.hp == 83,"first unguarded blow initiates answering strike")
	fixture.fighter.aim(Vector2.RIGHT)
	for i in range(16):
		fixture.step(Vector2.ZERO)
	fixture.step(Vector2.ZERO,"",true)
	check(fixture.foe_state == Bell.Sentry.STAGGER and fixture.fighter.hp == 83,"fresh guard catches the answer and opens a clean punish")
	var store := Store.new(path)
	check(store.save_checkpoint(data),"write legitimate powered gallery checkpoint")
	var ex := Exp.new(path)
	check(ex.enter_gallery() and not ex.use_bell_dressing(),"no treatment before the contract")
	if not walk(ex,[Vector2(368,272),Vector2(368,240),Vector2(464,240),Vector2(464,272),Gallery.BELL_DOOR]):
		finish(path)
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	if not check(ex.route is Bell and not ex.in_gallery,"real door starts the optional fight"):
		finish(path)
		return
	var b := ex.route as Bell
	var held := Bell.new()
	held.player = Bell.CLAPPER
	held.interact()
	check(not held.claimed,"rack cannot award the clapper before the fight")
	# Approach normally; parry the first pull and punish with the stock Rune Maul.
	for i in range(1250):
		if b.foe_state == Bell.Sentry.DEAD or b.fighter.hp <= 0:
			break
		var toward := b.enemy-b.player
		b.fighter.aim(toward)
		var guard := b.foe_state == Bell.Sentry.WINDUP and b.foe_ticks <= 3
		var strike := b.foe_state == Bell.Sentry.STAGGER and b.foe_ticks > 16 and toward.length() < 51 and b.fighter.phase == Fighter.Phase.IDLE
		ex.field_tick(toward.normalized() if toward.length() > 44 else Vector2.ZERO,"light" if strike else "",guard)
	if not check(b.foe_state == Bell.Sentry.DEAD and b.fighter.hp == 100,"actual stock maul clears both-stroke sentry unharmed (%s %s %d %d %s)" % [b.player,b.enemy,b.fighter.hp,b.foe_hp,b.status]):
		finish(path)
		return
	if not walk(ex,[Vector2(b.player.x,112),Vector2(464,112),Bell.CLAPPER]):
		finish(path)
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(store.load_checkpoint().bell_clapper and not ex.ledger.data.bell_restored and ex.ledger.experience() == 185,"clapper persists separately and awards one contract's XP")
	ex.reset_or_drill()
	check(ex.in_gallery and ex.route.player == Gallery.BELL_DOOR,"retreat returns to actual foundry door")
	ex.reset_or_drill()
	check(ex.at_forge and ex.ledger.data.bell_restored and store.load_checkpoint().bell_restored,"forge handover restores the bell on disk")
	check(not ex.use_bell_dressing(),"cannot waste medicine in Ironhold")
	check(ex.enter_gallery(),"depart again with the packed infirmary dressing")
	check(not ex.use_bell_dressing(),"full health doesn't waste dressing")
	ex.route.fighter.take_damage(40,Vector2.ZERO)
	var stage := ProjectSettings.globalize_path(path+".new")
	DirAccess.make_dir_absolute(stage)
	check(not ex.use_bell_dressing() and ex.route.fighter.hp == 60 and not ex.ledger.data.bell_dressing_used,"failed write neither heals nor spends")
	DirAccess.remove_absolute(stage)
	check(ex.use_bell_dressing() and ex.route.fighter.hp == 90 and ex.ledger.data.bell_dressing_used,"one dose heals up to 30")
	check(not ex.use_bell_dressing() and store.load_checkpoint().bell_dressing_used and ex.route.fighter.hp == 90,"dose stays used, including after reopening")
	var ui_path := path+".ui"
	var ui := ex.ledger.snapshot()
	ui.bell_dressing_used = false
	check(Store.new(ui_path).save_checkpoint(ui),"isolated mapped-input fixture")
	var game = Game.instantiate()
	game.save_path = ui_path
	root.add_child(game)
	await process_frame
	check(game.expedition.enter_gallery(),"mapped-input field loaded")
	game.route = game.expedition.route
	game.route.fighter.take_damage(20,Vector2.ZERO)
	var event := InputEventJoypadButton.new()
	event.button_index = JOY_BUTTON_LEFT_STICK
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	check(game.route.fighter.hp == 100 and Store.new(ui_path).load_checkpoint().bell_dressing_used,"L3 spends and caps actual live healing")
	game.queue_free()
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ui_path+suffix))
	finish(path)

func finish(path: String) -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Bellfoundry contract: %d passed, %d failed." % [ok,bad])
	quit(int(bad > 0))

extends "res://tests/fallen_route_smoke.gd"
const Gallery = preload("res://world/signal_gallery.gd")
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Game = preload("res://scenes/fallen_gate.tscn")
var path := "user://gallery-test-%s.json" % OS.get_process_id()

func _initialize() -> void:
	run.call_deferred()

func fixture(weapon: Ledger.Profile) -> Gallery:
	var g := Gallery.new()
	g.fighter = Fighter.new(weapon)
	g.fighter.aim(Vector2.RIGHT)
	g.player = g.enemy - Vector2(44,0)
	g.foe_direction = Vector2.LEFT
	return g

func quick_opening(g: Gallery) -> void:
	g.foe_state = Route.Sentry.WINDUP
	g.foe_ticks = 1
	g.step(Vector2.ZERO)
	g.step(Vector2.ZERO,"light")
	for i in range(14): g.step(Vector2.ZERO)

func run() -> void:
	var quick := fixture(Ledger.SIDEGRADE)
	var stock := fixture(Ledger.STOCK)
	quick_opening(quick)
	quick_opening(stock)
	check(quick.foe_hp == Gallery.WATCH_HP-13 and quick.fighter.hp == 100,"short whiff opening fits the quicker axe")
	check(stock.foe_hp == Gallery.WATCH_HP and stock.block_flash > 0,"same reaction is too late for the stock axe")
	stock = fixture(Ledger.STOCK)
	stock.player = stock.enemy-Vector2(48,0)
	stock.foe_state = Route.Sentry.RECOVER
	stock.foe_ticks = 26
	stock.step(Vector2.ZERO,"light")
	for i in range(11): stock.step(Vector2.ZERO)
	check(stock.foe_hp == Gallery.WATCH_HP-16,"stock reach lands at 48 pixels")
	quick = fixture(Ledger.SIDEGRADE)
	quick.player = quick.enemy-Vector2(48,0)
	quick.foe_state = Route.Sentry.RECOVER
	quick.foe_ticks = 26
	quick.step(Vector2.ZERO,"light")
	for i in range(11): quick.step(Vector2.ZERO)
	check(quick.foe_hp == Gallery.WATCH_HP,"quicker axe cannot reach the same space")
	var exp := Expedition.new(path)
	check(not exp.enter_gallery(),"gallery is gated by expedition return, not craft")
	var legacy := Ledger.DEFAULTS.duplicate()
	legacy.erase("signal")
	legacy.erase("shift_log")
	legacy.erase("gatekeeper")
	legacy.erase("pump_bled")
	legacy.erase("blacksteel")
	legacy.erase("fitting")
	legacy.erase("crew_rescued")
	legacy.erase("crew_isolated")
	legacy.erase("canal_bridge")
	legacy.erase("devourer")
	legacy.version = 1
	legacy.shortcut = true
	legacy.sentinel = true
	legacy.cache = true
	legacy.returned = true
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	exp = Expedition.new(path)
	check(exp.at_forge and exp.ledger.data.version == Ledger.VERSION and not exp.ledger.data.signal and exp.ledger.iron() == 1,"V1 migration preserves progress and seeds unlit signal")
	check(exp.enter_gallery() and exp.route.fighter.profile == Ledger.STOCK and not exp.drill,"stock axe is allowed into the gallery without spending iron")
	var g := exp.route as Gallery
	check(not g.walkable(Gallery.SHUTTER) and not g.clear_line(Vector2(383,241),Vector2(430,241)),"lower shutter physically blocks passage and attacks")
	g.player = Gallery.LATCH
	g.interact()
	check(not g.rail_lit and not g.shortcut_open,"guard prevents raising signal even if bypassed")
	g.player = Gallery.ENTRY
	check(walk_to(g,Vector2(336,112)),"walk northwest bends to the upper approach")
	var ticks := 0
	while g.foe_state != Route.Sentry.DEAD and g.fighter.hp > 0 and ticks < 900:
		ticks += 1
		var direction := g.enemy-g.player
		var parry := g.foe_state == Route.Sentry.WINDUP and g.foe_ticks <= 3
		var attack := g.foe_state == Route.Sentry.STAGGER and g.foe_ticks > 11 and direction.length() <= 51.0
		g.fighter.aim(direction)
		exp.field_tick(direction.normalized() if direction.length() > 37 else Vector2.ZERO,"light" if attack and g.fighter.phase == Fighter.Phase.IDLE else "",parry)
	check(g.foe_state == Route.Sentry.DEAD and g.fighter.hp == 100,"stock axe clears via guard and punish, no perfect gear requirement")
	check(walk_to(g,Gallery.LATCH),"latch is reached on foot after the duel")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(g.rail_lit and g.walkable(Gallery.SHUTTER),"latch opens the real lower shortcut")
	check(exp.ledger.data.signal and exp.ledger.iron() == 1,"signal saved without duplicating or spending forge stock")
	check(walk_to(g,Gallery.SHUTTER) and walk_to(g,Gallery.HATCH),"quick way home traverses the raised shutter")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(exp.at_forge and exp.note.contains("lit"),"return hatch leads back to the forge")
	exp = Expedition.new(path)
	check(exp.at_forge and exp.ledger.data.signal,"cold reload returns to safe forge with signal lit")
	check(exp.enter_gallery() and exp.route.player == Gallery.ENTRY and exp.route.foe_state == Route.Sentry.DEAD and exp.route.shortcut_open,"re-entry restores safe entrance and completed room, not midfight pose")
	exp.reset_or_drill()
	check(exp.at_forge and exp.ledger.iron() == 1,"return shortcut preserves forge balance")
	var corrupt := Ledger.DEFAULTS.duplicate()
	corrupt.signal = true
	check(not Ledger.valid(corrupt),"validation rejects gallery completion before the courier return")
	var game := Game.instantiate()
	game.save_path = path
	root.add_child(game)
	await process_frame
	var event := InputEventKey.new()
	event.physical_keycode = KEY_R
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame
	check(game.expedition.in_gallery and game.route is Gallery,"scene input R opens the real gallery from the forge")
	game.queue_free()
	await process_frame
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Signal Gallery: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

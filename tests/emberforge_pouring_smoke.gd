extends "res://tests/emberforge_casting_smoke.gd"

func _initialize() -> void:
	var v51 := old_save(51)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank"]:
		v51[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(v51))
	f.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.pouring_brake,"v51 retains blank but earns no imaginary brake")
	var patterns := enter_patterns(ex)
	if patterns == null: quit(1); return
	patterns.player = Patterns.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Pouring
	if r == null: quit(1); return
	check(r.fighter == patterns.fighter and r.player == Pouring.ENTRY and ex.journey_segment() == 4,"first entry carries the actual fighter and Emberforge split")
	check(not r.walkable(Pouring.OUTLET) and r.walkable(Vector2(304,110)) and r.walkable(Vector2(368,177)),"closed gate and two rail refuges have actual collision")
	r.player = Vector2(250,144)
	r.step(Vector2.ZERO)
	check(r.fighter.hp == 100,"parked shuttle is not a damage hitbox")
	r.rail_tick = Pouring.WAIT
	r.step(Vector2.ZERO)
	check(r.fighter.hp == 80 and r.direction() == 1.0 and r.player.x > 250,"moving shuttle clips a dwarf on the rail and pushes with its travel")
	r.step(Vector2.ZERO)
	check(r.fighter.hp == 80,"the same pass cannot clip twice")
	r.rail_tick = Pouring.WAIT+Pouring.MOVE
	r.step(Vector2.ZERO)
	r.rail_tick = 2*Pouring.WAIT+Pouring.MOVE
	r.player = Vector2(390,144)
	r.step(Vector2.ZERO)
	check(r.fighter.hp == 60 and r.direction() == -1.0 and r.player.x < 390,"opposite pass has its own damage contact and movement")
	r.rail_tick = Pouring.WAIT+29
	r.player = Vector2(304,112)
	r.step(Vector2.ZERO)
	check(r.fighter.hp == 60 and not r.contact().has_point(r.player),"north recess is safe next to the actual moving shuttle")
	var upper := Pouring.new()
	upper.player = Vector2(208,144)
	for i in range(120):
		if upper.player.x >= 424.0: break
		upper.step(Vector2.RIGHT)
	check(upper.player.x >= 424.0 and upper.fighter.hp == 100,"stock dwarf can cross the short rail in one well-timed walk")
	r.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == patterns and patterns.fighter.hp == 100 and ex.pouring_return == null,"retry restores the shared fighter and clears travel references")
	ex.field_tick(Vector2.ZERO,"interact",false)
	r = ex.route as Pouring
	var xp := ex.ledger.experience()
	check(walk_to(r,Vector2(336,240)) and walk_to(r,Pouring.BRAKE) and r.fighter.hp == 100,"a stock dwarf can bypass the rails safely on foot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.brake_set and ex.ledger.data.pouring_brake and r.direction() == 0.0 and r.walkable(Pouring.OUTLET) and not ex.dirty,"far brake stops the shuttle and opens the actual gate")
	check(ex.ledger.experience() == xp+30 and not ex.ledger.capture_pouring_brake(),"far brake experience is awarded only once")
	check(walk_to(r,Pouring.OUTLET),"opened gate is reachable")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Casting and ex.route.fighter.hp == 100 and ex.patterns_return == patterns,"exit leads into Casting without a temper or damage")
	var cold := Expedition.new(path)
	check(cold.ledger.data.pouring_brake and enter_casting(cold) is Casting and cold.pouring_return == null,"cold re-entry uses the earned direct path")
	var invalid := Ledger.DEFAULTS.duplicate()
	invalid.pouring_brake = true
	check(not Ledger.valid(invalid),"no Pouring Walk brake before the Ember Blank")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Emberforge Pouring Walk: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

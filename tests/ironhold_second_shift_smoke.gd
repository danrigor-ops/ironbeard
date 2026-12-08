extends "res://tests/ironhold_homecoming_smoke.gd"
const Shift = preload("res://world/ironhold_second_shift.gd")

func fight_press(ex: Expedition, s: Shift) -> bool:
	var saw_fan := false
	var saw_stripe := false
	for i in range(2600):
		if s.mastered or s.fighter.hp <= 0: break
		var to_press := s.enemy-s.player
		var reach := minf(43.0,s.fighter.profile.reach_px.x-2)
		var move := to_press.normalized() if to_press.length() > reach else Vector2.ZERO
		var guard := false
		if s.foe_state == Route.Sentry.WINDUP:
			move = Vector2.ZERO
			if s.pattern == Shift.Move.FAN:
				saw_fan = true
				guard = s.foe_ticks <= 3
			else:
				saw_stripe = true
				if s.in_stripe(s.player):
					move = Vector2.LEFT if s.stripe_vertical else Vector2.UP
					if not s.walkable(s.player+move*16):
						move = -move
		var light := s.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER] and s.foe_ticks >= s.fighter.profile.light.x+2 and to_press.length() <= reach and s.fighter.phase == Fighter.Phase.IDLE
		s.fighter.aim(to_press)
		ex.field_tick(move,"light" if light else "",guard)
	if not s.mastered:
		print("shift fixture: wave=%d hp=%d press=%d at %s player %s" % [s.wave,s.fighter.hp,s.foe_hp,s.enemy,s.player])
	return s.mastered and s.fighter.hp == 100 and saw_fan and saw_stripe

func enter_shift(ex: Expedition) -> Shift:
	if not ex.enter_homecoming(): return null
	var home := ex.route as Home
	if not walk_to(home,Home.SHIFT): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Shift

func _initialize() -> void:
	var stripe := Shift.new()
	stripe.wave = 1
	stripe.active = true
	stripe.foe_state = Route.Sentry.WATCH
	stripe.player = Shift.PRESS+Vector2(-45,8)
	stripe.step(Vector2.ZERO)
	check(stripe.pattern == Shift.Move.STRIPE and stripe.in_stripe(stripe.player),"the second round locks a stripe to the marked floor")
	var mark := stripe.stripe_rect()
	stripe.player += Vector2(0,-Shift.HALF_STRIPE-2)
	stripe.foe_ticks = 1
	stripe.step(Vector2.ZERO)
	check(stripe.stripe_rect() == mark and stripe.fighter.hp == 100,"moving across the visible edge evades a fixed stripe")
	stripe.player = mark.get_center()
	stripe.foe_state = Route.Sentry.WINDUP
	stripe.foe_ticks = 1
	stripe.fighter.aim(Vector2.RIGHT)
	stripe.step(Vector2.ZERO,"",true)
	check(stripe.fighter.hp == 68 and stripe.foe_state == Route.Sentry.RECOVER,"frontal guard cannot stop the environmental stripe")
	stripe.foe_state = Route.Sentry.WINDUP
	var prior_hp := stripe.foe_hp
	stripe.resolve_hit(10,true)
	check(stripe.foe_hp == prior_hp and stripe.block_flash > 0,"even a heavy hit must wait for the press to vent")
	var seed := old_save(44)
	for key in ["sentinel","cache","returned","forged","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam","workshop_seal","ancient_warden","north_binding_cut","south_binding_cut","hollow_king"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var early := Expedition.new(path)
	check(early.ledger.data.version == Ledger.VERSION and not early.ledger.data.second_shift,"v44 player never inherits a trial win")
	check(enter_shift(early) == null and early.route is Home,"defeating the king without completing the credits leaves the trial closed")
	var invalid := early.ledger.snapshot()
	invalid.second_shift = true
	check(not Ledger.valid(invalid) and not early.ledger.capture_second_shift(),"trial records require finished credits")
	if not open_ending(early,early.route as Home):
		printerr("FAIL: missing bell route")
		quit(1)
		return
	for i in range(Home.LAST_PAGE+1):
		early.field_tick(Vector2.ZERO,"interact",false)
	check(early.ledger.data.homecoming_seen and walk_to(early.route,Home.SHIFT),"complete the credits and walk to the newly-opened door")
	early.field_tick(Vector2.ZERO,"interact",false)
	var run := early.route as Shift
	if run == null:
		printerr("FAIL: trial door did not transition")
		quit(1)
		return
	check(run.fighter.hp == 100 and not run.active and not run.recorded and run.player == Shift.ENTRY,"separate practice room has a fresh fighter and awaits explicit start")
	check(walk_to(run,Shift.START_PRESS),"trial lever is physically reachable")
	early.field_tick(Vector2.ZERO,"interact",false)
	check(run.active and run.wave == 0 and run.foe_hp == Shift.HP[0],"lever starts the first round")
	run.fighter.hp = 75
	check(not early.use_field_treatment() and not early.use_bell_dressing(),"practice cannot consume campaign supplies")
	run.fighter.hp = 0
	early.reset_or_drill()
	check(early.route is Home and early.route.player == Home.SHIFT and early.route.fighter.hp == 100 and not early.ledger.data.second_shift,"defeat returns safely to the door without awarding completion")
	early.field_tick(Vector2.ZERO,"interact",false)
	run = early.route as Shift
	check(walk_to(run,Shift.START_PRESS),"return to the lever after a failed attempt")
	early.field_tick(Vector2.ZERO,"interact",false)
	check(fight_press(early,run),"Borin clears both real rounds with a stock axe and no damage")
	check(early.ledger.data.second_shift and not early.dirty and not early.ledger.capture_second_shift(),"one persistent mark is recorded and cannot be awarded twice")
	var current_key := Shift.Records.key_for("vanguard","none")
	var mark_ticks := run.trial_ticks
	check(mark_ticks > 0 and early.ledger.data.shift_records[current_key] == {"best":mark_ticks,"clean":mark_ticks},"starting at the lever, both rounds yield separate clear and no-hit times")
	check(walk_to(run,Shift.BOARD) and run.trial_ticks == mark_ticks,"walking after victory leaves the finish time unchanged")
	early.field_tick(Vector2.ZERO,"interact",false)
	check(run.board_open and run.table.size() == 6 and run.table[0].best == mark_ticks and run.table[0].current,"actual board shows all available builds and highlights the active one")
	var before_board := run.player
	early.field_tick(Vector2.UP,"heavy",false)
	check(run.board_open and run.player == before_board and run.trial_ticks == mark_ticks,"the board is modal; its inputs cannot move or attack")
	early.field_tick(Vector2.ZERO,"interact",false)
	check(not run.board_open,"Interact closes the comparison board")

	check(walk_to(run,Shift.START_PRESS),"lever is still usable after victory")
	early.field_tick(Vector2.ZERO,"interact",false)
	check(early.route is Shift and early.route != run and (early.route as Shift).active and (early.route as Shift).recorded,"replay resets the fight, not the mark")
	var cold := Expedition.new(path)
	check(cold.ledger.data.second_shift and cold.enter_homecoming() and (cold.route as Home).shift_mastered,"cold reload shows the courtyard's earned mark")
	check(int(cold.ledger.data.shift_records[current_key].clean) == mark_ticks,"cold reload keeps the exact clean finish")
	var fast := Ledger.new()
	check(fast.restore(cold.ledger.snapshot()),"the record can be copied into an independent checkpoint")
	check(fast.record_shift(mark_ticks-1,false) and fast.data.shift_records[current_key].clean == mark_ticks,"a faster damaged run cannot erase the slower clean record")
	check(not fast.record_shift(mark_ticks+120,false) and not fast.record_shift(0,true),"slower or invalid runs cannot overwrite a personal best")
	fast.data.equipped = "gatewright"
	fast.data.weapon_temper = Ledger.Temper.LONG
	check(fast.record_shift(1950,true) and fast.data.shift_records.has("gatewright:long_arc"),"a different weapon and temper gets its own record")
	check(cold.ledger.data.shift_records.size() == 1 and cold.ledger.data.shift_records[current_key].best == mark_ticks,"copies do not share nested record dictionaries")
	var corrupt := fast.snapshot()
	corrupt.shift_records["gatewright:long_arc"].clean = 1949
	check(not Ledger.valid(corrupt),"a no-hit time faster than the fastest clear is rejected")
	corrupt = fast.snapshot()
	corrupt.shift_records["berserker:none"] = {"best":1,"clean":0}
	check(not Ledger.valid(corrupt),"records belonging to another dwarf are rejected")
	corrupt = cold.ledger.snapshot()
	corrupt.version = 45
	for v in range(46,Ledger.VERSION+1):
		for field in Ledger.ADDITIONS[v]:
			corrupt.erase(field)
	var migrated := Ledger.normalize(corrupt)
	check(not migrated.is_empty() and migrated.second_shift and migrated.shift_records.is_empty(),"a v45 completion preserves its board mark but does not invent a timed run")

	var saved := early.ledger.snapshot()
	for hero in [Ledger.Kit.DURGAN,Ledger.Kit.THRAIN]:
		saved.hero = hero
		saved.equipped = Ledger.STARTER_IDS[hero]
		saved.second_shift = false
		saved.shift_records = {}
		write_seed(alt_path,saved)
		var other := Expedition.new(alt_path)
		var room := enter_shift(other)
		check(room != null and walk_to(room,Shift.START_PRESS),"stock class can reach the lever: "+hero)
		other.field_tick(Vector2.ZERO,"interact",false)
		check(fight_press(other,room),"stock class clears with both warnings and no damage: "+hero)
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Ironhold Second Shift: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

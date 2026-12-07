extends "res://tests/forgotten_workshop_smoke.gd"
const Warden = preload("res://world/forgotten_warden_sanctum.gd")

func enter_warden(ex: Expedition, shop: Workshop) -> Warden:
	if shop == null or not walk_to(shop,Workshop.OUTLET): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Warden

func make_current(shared: bool) -> Warden:
	var r := Warden.new()
	r.echo_ready = shared
	r.wave_next = true
	r.player = r.enemy+Vector2(-40,0)
	r.step(Vector2.ZERO)
	return r

func assist(ex: Expedition, r: Warden) -> bool:
	var saw_hammer := false
	var saw_north := false
	var saw_south := false
	var saw_crossing := false
	for i in range(4200):
		if r.foe_hp <= 0 or r.fighter.hp <= 0: break
		var toward := r.enemy-r.player
		var movement := toward.normalized() if toward.length() > 40.0 else Vector2.ZERO
		var timing := false
		if r.foe_state == Route.Sentry.WINDUP:
			movement = Vector2.ZERO
			if r.move == Warden.Move.HAMMER:
				saw_hammer = true
				timing = r.foe_ticks <= 3
			else:
				saw_north = saw_north or r.wave_north
				saw_south = saw_south or not r.wave_north
				saw_crossing = saw_crossing or r.wave_x >= 0
				var target_y := Warden.CENTER if r.shared_wave else r.gap_y()
				if absf(r.player.y-target_y) > 3.0:
					var dy := signf(target_y-r.player.y)
					movement = Vector2(-0.85,dy).normalized() if absf(r.player.x-r.enemy.x) < 41 and absf(r.player.y-r.enemy.y) < 57 else Vector2(0,dy)
		var punish := r.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER] and r.foe_ticks >= 12 and toward.length() <= 49.0
		r.fighter.aim(toward)
		var prior_hp := r.fighter.hp
		ex.field_tick(movement,"light" if punish and r.fighter.phase == Fighter.Phase.IDLE else "",timing)
		if r.fighter.hp < prior_hp: print("hit iteration %s move %s boss %s player %s wave x %s gap %s" % [i,r.move,r.foe_hp,r.player,r.wave_x,r.gap_y()])
	if r.foe_hp != 0 or r.fighter.hp != 100:
		print("assisted: boss %s player %s position %s -> %s state %s" % [r.foe_hp,r.fighter.hp,r.player,r.enemy,r.status])
	return saw_hammer and saw_north and saw_south and saw_crossing and r.foe_hp == 0 and r.fighter.hp == 100

func _initialize() -> void:
	var call := make_current(false)
	check(call.move == Warden.Move.CURRENT and not call.wave_north and call.foe_ticks == 56 and not call.safe_gap(Warden.CENTER),"first ungrounded sweep warns south before it moves")
	call.foe_ticks = 1
	call.step(Vector2.ZERO)
	check(call.wave_x == Warden.WAVE_START and call.fighter.hp == 100,"warning turns into a moving wall, not instant damage")
	for i in range(44): call.step(Vector2.ZERO,"",true)
	check(call.fighter.hp == 69 and call.wave_hit and call.wave_x < call.player.x,"the moving wall hits once, even through a held shield")
	while call.wave_x >= 0.0: call.step(Vector2.ZERO)
	check(call.foe_ticks == 52 and call.foe_state == Route.Sentry.RECOVER,"ordinary sweep leaves a normal punish window")
	call = make_current(true)
	check(call.echo_spent and not call.echo_ready and call.shared_wave and call.safe_gap(Warden.CENTER) and call.safe_gap(Warden.SOUTH),"echo adds a physical middle gap without removing the side gap")
	call.foe_ticks = 1
	for i in range(50): call.step(Vector2.ZERO)
	check(call.fighter.hp == 100 and call.foe_ticks == 75,"waiting in the actual rift avoids the wall and earns a longer opening")
	call.player = Warden.STATION
	call.interact()
	check(not call.echo_ready,"the grounding station cannot be reused after firing")
	var half := make_current(false)
	half.foe_hp = 90
	half.foe_state = Route.Sentry.WATCH
	half.wave_next = true
	half.step(Vector2.ZERO)
	check(half.wave_north and half.foe_ticks == 47 and half.safe_gap(Warden.NORTH),"at half health the second direction is announced with shorter warning but still has a gap")
	var seed := old_save(23)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam","workshop_seal"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.ancient_warden,"v23 migration leaves the Warden alive")
	var shop := enter_shop(ex)
	var r := enter_warden(ex,shop)
	if r == null:
		printerr("FAIL: workshop did not reach the sanctum")
		quit(1)
		return
	check(r.player == Warden.ENTRY and r.fighter == shop.fighter and not r.walkable(Warden.OUTLET),"the connected Warden room carries the same fighter and physically seals the stair")
	r.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == shop and shop.fighter.hp == 100 and shop.player == Workshop.OUTLET and ex.works_return.fighter == shop.fighter,"safe retry renews the shared fighter throughout the return chain")
	r = enter_warden(ex,shop)
	check(walk_to(r,Vector2(304,176)),"approach the Warden from the safe entrance")
	check(assist(ex,r) and not r.echo_spent,"assisted stock-axe route clears all attacks undamaged without an echo")
	check(ex.ledger.data.ancient_warden and not ex.dirty and walk_to(r,Warden.OUTLET),"victory persists and opens the real stair")
	var cold := Expedition.new(path)
	r = enter_warden(cold,enter_shop(cold))
	check(r.foe_state == Route.Sentry.DEAD and r.wave_x < 0 and r.walkable(Warden.OUTLET),"cold restore retains victory, not live current")
	write_seed(alt_path,seed)
	var alt := Expedition.new(alt_path)
	r = enter_warden(alt,enter_shop(alt))
	check(walk_to(r,Warden.STATION),"the echo station is reachable before the first threat")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.echo_ready and not r.echo_spent and not alt.ledger.data.first_works_rubbing,"any player can ground the current using the lesson from the workshop")
	check(walk_to(r,Vector2(304,176)) and assist(alt,r) and r.echo_spent,"echo-assisted battle is also clearable and consumes the station")
	var invalid := alt.ledger.snapshot()
	invalid.workshop_seal = false
	check(not Ledger.valid(invalid),"save validation rejects victory before the workshop")
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Forgotten Ancient Warden: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

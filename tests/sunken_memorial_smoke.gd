extends "res://tests/sunken_boulevard_smoke.gd"
const Furnace = preload("res://world/emberforge_furnace.gd")
const Memorial = preload("res://world/sunken_memorial.gd")

func enter_memorial(ex: Expedition) -> Memorial:
	var street := enter_boulevard(ex)
	if street == null: return null
	street.player = Boulevard.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Memorial

func tide_ready(point: Vector2) -> Memorial:
	var r := Memorial.new()
	r.player = point
	r.next_attack = Memorial.Attack.TIDE
	r.step(Vector2.ZERO)
	return r

func _initialize() -> void:
	var west := tide_ready(Vector2(405,150))
	check(west.attack == Memorial.Attack.TIDE and west.tide == Memorial.NORTH_TIDE and west.foe_ticks == 59,"north approach locks a readable tide channel")
	west.player = Vector2(405,192)
	west.foe_ticks = 1
	west.step(Vector2.ZERO)
	check(west.fighter.hp == 100 and west.tide == Memorial.NORTH_TIDE and west.wash == 18,"switching channels after the warning escapes without retargeting")
	var main := tide_ready(Vector2(370,170))
	main.foe_ticks = 1
	main.step(Vector2.ZERO)
	check(main.fighter.hp == 100 and main.sheltered(main.player),"default raised stone shelters within the threatened channel")
	var side := tide_ready(Vector2(431,148))
	check(side.tide_threatens(side.player),"lowered optional refuge does not protect")
	side.fighter.aim(Vector2.RIGHT)
	side.foe_ticks = 1
	side.step(Vector2.ZERO,"",true)
	check(side.fighter.hp == 73,"a floor surge cannot be parried like the crown blade")
	side.player = Memorial.NAMES
	side.interact()
	check(not side.side_stone,"blank memorial does not raise any extra shelter")
	side.has_names = true
	side.interact()
	check(side.side_stone and side.foe_hp == Memorial.MAX_HP and not side.tide_threatens(Vector2(431,148)),"names add real shelter without cancelling attack or damaging the king")
	var low := Memorial.new()
	low.player = Vector2(410,189)
	low.foe_hp = 70
	low.next_attack = Memorial.Attack.TIDE
	low.step(Vector2.ZERO)
	check(low.foe_ticks == 48 and low.tide == Memorial.SOUTH_TIDE,"wounded king warns for a shorter but fixed south tide")
	low.player = Vector2(410,159)
	low.foe_ticks = 1
	low.step(Vector2.ZERO)
	check(low.fighter.hp == 100 and low.wash_lane == Memorial.SOUTH_TIDE and low.tide == Memorial.NORTH_TIDE,"first tide respects the old lane while backwash locks the opposite")
	check(low.backwash and low.foe_state == Route.Sentry.WINDUP and low.foe_ticks == Memorial.BACKWASH_WARNING,"backwash warns separately without a false punish window")
	low.foe_ticks = 1
	low.step(Vector2.ZERO)
	check(low.fighter.hp == 77 and low.wash_lane == Memorial.NORTH_TIDE,"waiting in the newly warned channel takes the return hit")
	check(low.foe_state == Route.Sentry.RECOVER and low.foe_ticks == 54,"the last wave leaves the longer recovery")
	var crossing := Memorial.new()
	crossing.foe_hp = 70
	crossing.player = Vector2(406,170)
	crossing.next_attack = Memorial.Attack.TIDE
	crossing.step(Vector2.ZERO)
	for i in range(50):
		if crossing.backwash: break
		crossing.step(Vector2.DOWN if crossing.tide_threatens(crossing.player) else Vector2.ZERO)
	check(crossing.backwash and crossing.tide == Memorial.SOUTH_TIDE and crossing.fighter.hp == 100,"crossing south in time evades the first north crest")
	for i in range(Memorial.BACKWASH_WARNING):
		crossing.step(Vector2.UP if crossing.tide_threatens(crossing.player) else Vector2.ZERO)
	check(crossing.fighter.hp == 100 and crossing.foe_state == Route.Sentry.RECOVER,"stock movement can double back unhurt before the second crest")
	var v14 := old_save(14)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight"]:
		v14[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(v14))
	f.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.drowned_king,"v14 migration preserves the route without inventing victory")
	var r := enter_memorial(ex)
	if r == null:
		printerr("FAIL: boulevard did not connect to the memorial")
		quit(1)
		return
	check(r.player == Memorial.ENTRY and r.fighter == ex.boulevard_return.fighter and not r.has_names,"entry shares the fighter and does not require reading the refuge")
	check(not r.walkable(Memorial.GATE),"Emberforge stairs have real collision before victory")
	r.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route is Boulevard and ex.route.player == Boulevard.OUTLET and ex.route.fighter.hp == 100 and ex.sluice_return.fighter == ex.route.fighter,"KO resets at the boulevard and updates the shared fighter")
	ex.field_tick(Vector2.ZERO,"interact",false)
	r = ex.route as Memorial
	check(walk_to(r,Vector2(335,176)),"walk from safe stairs to the arena with real collision")
	var saw := {Memorial.Attack.CLEAVE:false,Memorial.Attack.TIDE:false}
	var saw_backwash := false
	for i in range(1900):
		if r.foe_state == Route.Sentry.DEAD or r.fighter.hp <= 0: break
		var toward := r.enemy-r.player
		var moving_into_tide := r.foe_state == Route.Sentry.WINDUP and r.attack == Memorial.Attack.TIDE
		var motion := toward.normalized() if toward.length() > 43.0 else Vector2.ZERO
		if r.foe_state == Route.Sentry.WINDUP:
			saw[r.attack] = true
			saw_backwash = saw_backwash or (r.attack == Memorial.Attack.TIDE and r.backwash)
			motion = Vector2.ZERO
		if moving_into_tide and r.tide_threatens(r.player):
			motion = Vector2.DOWN if r.tide == Memorial.NORTH_TIDE else Vector2.UP
		var block := r.foe_state == Route.Sentry.WINDUP and r.attack == Memorial.Attack.CLEAVE and r.foe_ticks <= 3
		var punish := r.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and r.foe_ticks > 13
		r.fighter.aim(toward)
		ex.field_tick(motion,"light" if punish and toward.length() <= 49.0 and r.fighter.phase == Fighter.Phase.IDLE else "",block)
	check(bool(saw[Memorial.Attack.CLEAVE]) and bool(saw[Memorial.Attack.TIDE]) and saw_backwash and r.foe_hp == 0 and r.fighter.hp == 100,"assisted stock-axe victory including the backwash without names or damage")
	check(ex.ledger.data.drowned_king and not ex.dirty and walk_to(r,Memorial.GATE),"victory saves and the stairs can be reached on foot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Furnace,"victory stair leads into the Emberforge furnace")
	var cold := Expedition.new(path)
	r = enter_memorial(cold)
	check(r.foe_state == Route.Sentry.DEAD and r.walkable(Memorial.GATE) and r.wash == 0,"cold re-entry preserves victory but no active tide")
	var wrong := Ledger.DEFAULTS.duplicate()
	wrong.drowned_king = true
	check(not Ledger.valid(wrong),"save refuses Drowned King victory before the Hollow Knight")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Drowned King Memorial: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

extends "res://tests/emberforge_patternworks_smoke.gd"
const Terrace = preload("res://world/citadel_ash_terrace.gd")
const Pouring = preload("res://world/emberforge_pouring.gd")
const Casting = preload("res://world/emberforge_casting.gd")

func enter_casting(ex: Expedition) -> Casting:
	var patterns := enter_patterns(ex)
	if patterns == null: return null
	patterns.player = Patterns.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	if ex.route is Pouring:
		var walk := ex.route as Pouring
		if not walk_to(walk,Vector2(336,240)) or not walk_to(walk,Pouring.BRAKE): return null
		ex.field_tick(Vector2.ZERO,"interact",false)
		if not walk_to(walk,Pouring.OUTLET): return null
		ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Casting

func set_attack(r: Casting, power: int, offset: Vector2) -> void:
	r.player = r.enemy+offset
	r.attack = power
	r.foe_direction = Vector2.LEFT
	r.fighter.aim(Vector2.RIGHT)
	r.foe_state = Route.Sentry.WINDUP
	r.foe_ticks = 1

func heavy_hit(r: Casting) -> bool:
	var prior := r.foe_hp
	r.step(Vector2.ZERO,"heavy")
	for i in range(37):
		if r.foe_hp < prior: return true
		r.step(Vector2.ZERO)
	return false

func _initialize() -> void:
	var fast := Casting.new()
	fast.fighter.profile = Temper.apply(Ledger.STOCK,Temper.QUICK)
	set_attack(fast,Casting.Attack.PISTON,Vector2(-45,0))
	fast.step(Vector2.ZERO,"",true)
	check(fast.foe_state == Route.Sentry.STAGGER and fast.foe_ticks == Casting.PISTON_OPEN and fast.fighter.hp == 100,"a real timed guard seizes the piston")
	check(heavy_hit(fast) and fast.foe_hp == Casting.MAX_HP-32,"Quick Edge lands a heavy in the brief piston opening")
	var stock := Casting.new()
	set_attack(stock,Casting.Attack.PISTON,Vector2(-45,0))
	stock.step(Vector2.ZERO,"",true)
	check(not heavy_hit(stock) and stock.foe_hp == Casting.MAX_HP,"unmodified heavy is too slow at that same moment")
	var long := Casting.new()
	long.fighter.profile = Temper.apply(Ledger.SIDEGRADE,Temper.LONG)
	set_attack(long,Casting.Attack.PURGE,Vector2(-69,0))
	long.step(Vector2.ZERO)
	check(not long.threatens(long.player) and long.fighter.hp == 100 and long.foe_ticks == Casting.PURGE_OPEN,"the purge gives a long opening from outside the visible rim")
	check(heavy_hit(long) and long.foe_hp == Casting.MAX_HP-30,"a Long Arc Gatewright heavy reaches the core safely from the rim")
	var short := Casting.new()
	set_attack(short,Casting.Attack.PURGE,Vector2(-69,0))
	short.step(Vector2.ZERO)
	check(not heavy_hit(short) and short.foe_hp == Casting.MAX_HP,"stock axe cannot reach from that same point")
	var danger := Casting.new()
	set_attack(danger,Casting.Attack.PURGE,Vector2(-47,0))
	danger.step(Vector2.ZERO,"",true)
	check(danger.fighter.hp == 76 and danger.spent_heat == 17,"shield-facing cannot parry a rising purge")
	var closed := Casting.new()
	closed.resolve_hit(25,true)
	check(closed.foe_hp == Casting.MAX_HP and closed.block_flash > 0,"closed armor holds even against a heavy")
	closed.foe_hp = 74
	closed.player = Vector2(398,176)
	closed.next_attack = Casting.Attack.PURGE
	closed.step(Vector2.ZERO)
	check(closed.foe_ticks == 42 and closed.attack == Casting.Attack.PURGE,"damaged machine purges sooner with the same range")
	var vent := Casting.new()
	check(walk_to(vent,Casting.VENT), "service vent is reachable on foot")
	vent.interact()
	check(not vent.vent_armed,"unlabelled service vent cannot be armed before reading the slate")
	check(walk_to(vent,Casting.CASTING_LOG),"casting slate is reachable")
	vent.interact()
	check(vent.slate_read and walk_to(vent,Casting.VENT),"workers' slate identifies the north vent")
	vent.interact()
	check(vent.vent_armed,"optional action arms one purge")
	set_attack(vent,Casting.Attack.PURGE,Vector2(-47,0))
	vent.step(Vector2.ZERO)
	check(vent.foe_ticks == Casting.PURGE_OPEN+Casting.VENT_BONUS and vent.fighter.hp == 76 and vent.vent_spent and not vent.vent_armed,"armed vent extends recovery once but does not prevent damage")
	vent.player = Casting.VENT
	vent.interact()
	check(not vent.vent_armed,"spent vent cannot be farmed")
	set_attack(vent,Casting.Attack.PURGE,Vector2(-69,0))
	vent.step(Vector2.ZERO)
	check(vent.foe_ticks == Casting.PURGE_OPEN,"later purges use original recovery")
	var v17 := old_save(17)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank"]:
		v17[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(v17))
	f.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.iron_colossus,"v17 migration preserves the blank without imagining boss victory")
	var r := enter_casting(ex)
	if r == null:
		printerr("FAIL: no casting chamber after the Patternworks")
		quit(1)
		return
	check(r.player == Casting.ENTRY and r.fighter == ex.patterns_return.fighter and not r.walkable(Casting.OUTLET),"room connects without fitting a temper, and the Citadel gate collides")
	r.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route is Patterns and ex.route.player == Patterns.OUTLET and ex.route.fighter.hp == 100,"KO resets at the Patternworks doorway")
	ex.field_tick(Vector2.ZERO,"interact",false)
	r = ex.route as Casting
	check(walk_to(r,Vector2(335,176)),"reach arena using actual navigation")
	var seen := {Casting.Attack.PISTON:false,Casting.Attack.PURGE:false}
	for i in range(2100):
		if r.foe_state == Route.Sentry.DEAD or r.fighter.hp <= 0: break
		var toward := r.enemy-r.player
		var motion := toward.normalized() if toward.length() > 43.0 else Vector2.ZERO
		if r.foe_state == Route.Sentry.WINDUP:
			seen[r.attack] = true
			motion = -toward.normalized() if r.attack == Casting.Attack.PURGE and toward.length() < 70.0 else Vector2.ZERO
		var block := r.foe_state == Route.Sentry.WINDUP and r.attack == Casting.Attack.PISTON and r.foe_ticks <= 3
		var punish := r.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and r.foe_ticks > 10
		r.fighter.aim(toward)
		ex.field_tick(motion,"light" if punish and toward.length() <= 49.0 and r.fighter.phase == Fighter.Phase.IDLE else "",block)
	check(bool(seen[Casting.Attack.PISTON]) and bool(seen[Casting.Attack.PURGE]) and r.foe_hp == 0 and r.fighter.hp == 100,"assisted stock axe without temper defeats both attack types without taking damage")
	check(ex.ledger.data.iron_colossus and not ex.dirty and walk_to(r,Casting.OUTLET),"victory saves and opens a walkable Citadel stair")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Terrace,"the Citadel stair opens an actual terrace")
	var cold := Expedition.new(path)
	r = enter_casting(cold)
	check(r.foe_state == Route.Sentry.DEAD and r.walkable(Casting.OUTLET) and r.spent_heat == 0,"cold restart preserves victory without active purge")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.iron_colossus = true
	check(not Ledger.valid(impossible),"save refuses Colossus victory before the preceding furnace")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Emberforge Iron Colossus: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

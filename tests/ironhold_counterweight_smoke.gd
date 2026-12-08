extends "res://tests/ironhold_homecoming_smoke.gd"
const Freight = preload("res://world/ironhold_counterweight.gd")

func launch(ex: Expedition) -> Freight:
	if not ex.enter_homecoming(): return null
	if not walk_to(ex.route,Home.FREIGHT): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Freight

func wait_ready(ex: Expedition, r: Freight) -> void:
	for n in range(220):
		if r.foe_state == Route.Sentry.WATCH:
			break
		ex.field_tick(Vector2.ZERO,"",false)

func bait(ex: Expedition, r: Freight, side: int) -> bool:
	wait_ready(ex,r)
	if not walk_to(r,Freight.LEVERS[side]): return false
	ex.field_tick(Vector2.ZERO,"interact",false)
	while r.player.y < 180.0 and r.foe_state == Route.Sentry.WATCH:
		ex.field_tick(Vector2.DOWN,"",false)
	if r.foe_state != Route.Sentry.WINDUP or r.side != side:
		return false
	var expected := r.locked_lane()
	for i in range(28):
		ex.field_tick(Vector2.UP if i < 10 else Vector2.ZERO,"",false)
	for i in range(40):
		if r.foe_state == Route.Sentry.RECOVER: break
		ex.field_tick(Vector2.ZERO,"",false)
	return r.slack == side and r.locked_lane() == expected and r.fighter.hp == 100

func slice_brake(ex: Expedition, r: Freight, side: int) -> bool:
	var at: Vector2 = Freight.BRAKES[side]
	for i in range(50):
		var toward := at-r.player
		var attack_now := toward.length() <= minf(44.0,r.fighter.profile.reach_px.x-2)
		r.fighter.aim(toward)
		ex.field_tick(Vector2.ZERO if attack_now else toward.normalized(),"light" if attack_now and r.fighter.phase == Fighter.Phase.IDLE else "",false)
		if r.severed[side]: return true
	return false

func finish_core(ex: Expedition, r: Freight) -> bool:
	for i in range(2200):
		if r.cleared or r.fighter.hp <= 0: break
		var toward := r.enemy-r.player
		var reach := minf(43.0,r.fighter.profile.reach_px.x-2)
		var move := toward.normalized() if toward.length() > reach else Vector2.ZERO
		var guard := false
		if r.foe_state == Route.Sentry.WINDUP:
			move = Vector2.ZERO
			guard = r.foe_ticks <= 3
		var light := r.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and r.foe_ticks >= r.fighter.profile.light.x+2 and toward.length() <= reach and r.fighter.phase == Fighter.Phase.IDLE
		r.fighter.aim(toward)
		ex.field_tick(move,"light" if light else "",guard)
	return r.cleared and r.fighter.hp == 100

func _initialize() -> void:
	var seed := old_save(46)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam","workshop_seal","ancient_warden","north_binding_cut","south_binding_cut","hollow_king","homecoming_seen"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var early := Expedition.new(path)
	check(early.ledger.data.version == Ledger.VERSION and not early.ledger.data.counterweight,"v46 migration does not earn a new postgame mark")
	check(launch(early) == null and early.route is Home,"credits without Second Shift cannot enter Counterweight")
	check(not early.ledger.capture_counterweight(),"ledger rejects Counterweight before Second Shift")
	var invalid := early.ledger.snapshot()
	invalid.counterweight = true
	check(not Ledger.valid(invalid),"validation rejects the impossible win")

	var head_on := Freight.new()
	head_on.player = Freight.TAPPET
	head_on.step(Vector2.ZERO,"interact")
	head_on.player = Vector2(208,176)
	head_on.step(Vector2.ZERO)
	var lane := head_on.locked_lane()
	head_on.fighter.aim(Vector2.RIGHT)
	for i in range(70): head_on.step(Vector2.ZERO,"",true)
	check(head_on.slack == -1 and head_on.fighter.hp == 66 and head_on.locked_lane() == lane,"staying on an unarmed rail takes one unblockable hit and grants no slack")
	check(head_on.foe_hp == 0 and not head_on.core,"a crash without an armed weight cannot open the core")
	var missed := Freight.new()
	missed.active = true
	missed.armed = 0
	missed.slack = 0
	missed.foe_state = Route.Sentry.RECOVER
	missed.foe_ticks = 1
	missed.fighter.aim(Vector2.UP)
	missed.step(Vector2.ZERO,"light")
	check(missed.slack == -1 and not missed.severed[0] and missed.enemy == Freight.AXLE,"missing a slack window resets the target without handing over a cut")

	for case in [[Ledger.Kit.BORIN,0],[Ledger.Kit.DURGAN,1],[Ledger.Kit.THRAIN,0]]:
		seed.hero = case[0]
		seed.equipped = Ledger.STARTER_IDS[case[0]]
		seed.second_shift = true
		write_seed(alt_path,seed)
		var ex := Expedition.new(alt_path)
		var r := launch(ex)
		check(r != null and walk_to(r,Freight.TAPPET),"courtyard opens a real path to the starting lever for "+str(case[0]))
		if r == null: break
		ex.field_tick(Vector2.ZERO,"interact",false)
		check(r.active and not r.core and not r.cleared,"start with both brakes locked")
		var first: int = case[1]
		check(bait(ex,r,first) and slice_brake(ex,r,first),"arm, bait, sidestep and cut the selected first brake")
		check(r.severed[first] and not r.severed[1-first] and not r.core and not ex.ledger.data.counterweight,"one brake is not enough to clear the run")
		check(bait(ex,r,1-first) and slice_brake(ex,r,1-first),"the opposite brake requires its own real bait-and-cut")
		check(r.core and r.foe_hp == Freight.CORE_HP and finish_core(ex,r),"both brakes expose a stock-weapon duel; no-damage clear for "+str(case[0]))
		check(ex.ledger.data.counterweight and not ex.dirty and r.recorded,"first legal clear writes exactly one mark")
		ex.reset_or_drill()
		check(ex.route is Home and ex.route.player == Home.FREIGHT and (ex.route as Home).freight_mastered,"retreat from a cleared attempt returns to the marked stair")
		var cold := Expedition.new(alt_path)
		check(cold.ledger.data.counterweight and not cold.ledger.capture_counterweight(),"cold load preserves the mark and prevents a duplicate")
		r = launch(cold)
		check(r != null and not r.active and not r.core and not r.severed[0] and not r.severed[1],"new practice starts from two brakes without erasing the mark")
		r.fighter.hp = 1
		check(not cold.use_field_treatment(),"restored practice cannot consume campaign medicine")
		r.fighter.hp = 0
		cold.reset_or_drill()
		check(cold.route is Home and cold.route.fighter.hp == 100 and cold.ledger.data.counterweight,"defeat comes back safely without undoing the original clear")
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Ironhold Counterweight: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

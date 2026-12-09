extends "res://tests/emberforge_casting_smoke.gd"
const Gear = preload("res://progression/field_gear.gd")
const Slag = preload("res://world/emberforge_slag_watch.gd")

func wake_fan(r: Slag, gap: float) -> void:
	r.player = r.enemy-Vector2(gap,0)
	r.fighter.aim(Vector2.RIGHT)
	r.step(Vector2.ZERO)

func trigger_parry(r: Slag) -> void:
	while r.foe_state == Route.Sentry.WINDUP and r.foe_ticks > 1:
		r.step(Vector2.ZERO)
	r.step(Vector2.ZERO,"",true)

func double_light(r: Slag) -> int:
	var prior := r.foe_hp
	r.step(Vector2.ZERO,"light")
	for i in range(Slag.CLOSE_RECOVERY-1):
		r.step(Vector2.ZERO,"light" if (r.fighter.phase == Fighter.Phase.RECOVERY and r.fighter.tick >= r.fighter.current.z-4) else "")
	return prior-r.foe_hp

func _initialize() -> void:
	var stock := Slag.new()
	wake_fan(stock,40)
	check(stock.attack == Slag.Threat.FAN and stock.foe_ticks == 29 and stock.threatens(stock.player),"close approach draws the parryable fan")
	trigger_parry(stock)
	check(stock.foe_state == Route.Sentry.STAGGER and stock.fighter.hp == 100 and stock.foe_ticks == Slag.CLOSE_RECOVERY,"a real parry creates one clean opening")
	check(double_light(stock) == Ledger.STOCK.light.w,"stock light lands once before the plates close")
	var fast := Slag.new()
	fast.fighter.profile = Temper.apply(Ledger.STOCK,Temper.CLOSE)
	wake_fan(fast,40)
	trigger_parry(fast)
	check(double_light(fast) == Ledger.STOCK.light.w*2,"Close Quench actually lands two buffered lights in that same opening")
	var too_far := Slag.new()
	too_far.fighter.profile = fast.fighter.profile
	wake_fan(too_far,46)
	trigger_parry(too_far)
	check(double_light(too_far) == 0,"shorter reach is real; a poorly spaced Close Quench misses")
	var flank := Slag.new()
	wake_fan(flank,55)
	flank.player = flank.enemy+Vector2(40,0)
	flank.fighter.aim(Vector2.LEFT)
	flank.step(Vector2.ZERO,"heavy")
	for i in range(26):
		flank.step(Vector2.ZERO)
	check(flank.foe_hp == Slag.MAX_HP-Ledger.STOCK.heavy.w and flank.foe_state == Route.Sentry.STAGGER,"a flank heavy interrupts a live telegraph")

	var lob := Slag.new()
	lob.player = lob.enemy+Vector2(115,0)
	lob.step(Vector2.ZERO)
	var spot := lob.player
	check(lob.attack == Slag.Threat.LOB and lob.aim_point == spot,"far approach marks a fixed scrap landing")
	check(walk_to(lob,lob.enemy+Vector2(65,0)) and lob.aim_point == spot and not lob.threatens(lob.player),"walking shifts out of the locked circle")
	while lob.foe_state == Route.Sentry.WINDUP:
		lob.step(Vector2.ZERO)
	check(lob.landing_flash > 0 and lob.fighter.hp == 100,"the marked blast resolves without harming the moved player")

	for mode in [Temper.NONE,Temper.LONG]:
		var reach := Slag.new()
		reach.fighter.profile = Temper.apply(Ledger.STOCK,mode)
		reach.player = reach.enemy+Vector2(120,0)
		reach.step(Vector2.ZERO)
		for i in 30: reach.step(Vector2.LEFT)
		reach.fighter.aim(Vector2.LEFT)
		while reach.foe_state == Route.Sentry.WINDUP:
			reach.step(Vector2.ZERO)
		reach.step(Vector2.ZERO,"heavy")
		for i in range(28): reach.step(Vector2.ZERO)
		check(reach.fighter.hp == 100 and (reach.foe_hp < Slag.MAX_HP) == (mode == Temper.LONG),"at identical safe range only Long Arc reaches during lob recovery")

	var prev := old_save(40)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank"]:
		prev[key] = true
	var data := Ledger.normalize(prev)
	var s := Store.new(path)
	check(s.save_checkpoint(data) and not data.slag_award,"v40 loads without a free award")
	var ex := Expedition.new(path)
	var room := enter_casting(ex)
	if room == null:
		check(false,"expected proper Casting route")
		return _finish()
	check(walk_to(room,Casting.YARD),"authored Slag Yard stair is walkable on entry")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var yard := ex.route as Slag
	if yard == null:
		check(false,"use stair to enter Slag Yard")
		return _finish()
	check(yard.fighter == room.fighter and not yard.claimed,"optional encounter keeps the same fighter")
	var before := ex.ledger.experience()
	yard.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == room and room.fighter.hp == 100 and room.fighter == ex.patterns_return.fighter,"retry returns to Casting and refreshes shared fighter")
	ex.field_tick(Vector2.ZERO,"interact",false)
	yard = ex.route as Slag
	yard.player = Slag.LOCKER
	yard.interact()
	check(not yard.claimed,"live watch keeps award in locker")
	# This is an assisted tactics test: place Borin on the fan's inner edge,
	# then use only combat input and the actual navigation/locker action.
	yard.player = yard.enemy - Vector2(40,0)
	yard.fighter.aim(Vector2.RIGHT)
	for i in range(3):
		while yard.foe_state == Route.Sentry.RECOVER or yard.foe_state == Route.Sentry.STAGGER:
			yard.step(Vector2.ZERO)
		if yard.foe_state == Route.Sentry.DEAD: break
		yard.step(Vector2.ZERO)
		trigger_parry(yard)
		yard.step(Vector2.ZERO,"heavy")
		for tick in range(33): yard.step(Vector2.ZERO)
	check(yard.foe_state == Route.Sentry.DEAD and yard.fighter.hp == 100,"stock Borin wins with actual parries and heavies")
	check(walk_to(yard,Slag.LOCKER),"yard locker reachable after battle")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(s.load_checkpoint().slag_award and ex.ledger.experience() == before+55 and not ex.ledger.data.iron_colossus,"award pays 55 XP once without skipping the main boss")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.experience() == before+55,"repeated locker use pays nothing")
	var cold := Expedition.new(path)
	check(Gear.PLATE in cold.ledger.body_armour_ids() and cold.ledger.data.body_armour == Gear.NONE,"earned plate available after reload, not auto-equipped")
	var old := cold.ledger.snapshot()
	old.version = 52
	old.erase("vault_crew_register")
	old.erase("aqueduct_harness")
	old.erase("aqueduct_riveter")
	check(Gear.PLATE not in Ledger.new().body_armour_ids(),"fresh hero does not own plate")
	check(not Ledger.normalize(old).is_empty(),"v52 earned slag award migrates")
	old.body_armour = Gear.PLATE
	check(Ledger.normalize(old).is_empty(),"impossible old equipped plate rejected")
	check(cold.equip_body_armour(Gear.PLATE) and s.load_checkpoint().body_armour == Gear.PLATE,"forge equips and saves plate")
	var plate := cold._make_fighter()
	var bare := Fighter.new(cold.ledger.equipped())
	for f in [plate,bare]:
		f.aim(Vector2.RIGHT)
		f.guard(true)
		check(f.take_damage(20,Vector2.RIGHT) == "perfect" and f.stamina == 100,"parry unchanged")
		for i in 12: f.step()
		check(f.take_damage(20,Vector2.RIGHT) == "blocked" and f.hp == 96,"normal chip unchanged")
	check(plate.stamina == 95 and bare.stamina == 90 and plate.dodge_cost() == bare.dodge_cost()+5,"plate trades five cheaper guard stamina for five dearer rolls")
	cold = Expedition.new(path)
	check(cold._make_fighter().body_armour == Gear.PLATE,"equipped plate survives cold reload")
	room = enter_casting(cold)
	room.player = Casting.YARD
	cold.field_tick(Vector2.ZERO,"interact",false)
	yard = cold.route as Slag
	check(yard != null and yard.claimed and yard.foe_state == Route.Sentry.DEAD,"re-entering after reload restores the cleared yard")
	check(walk_to(yard,Slag.ENTRY),"yard exit is open")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(cold.route == room and room.player == Casting.YARD and room.foe_hp == Casting.MAX_HP,"return leaves the main encounter intact")
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Emberforge Slag Watch: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

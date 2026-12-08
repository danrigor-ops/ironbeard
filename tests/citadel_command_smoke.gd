extends "res://tests/citadel_wings_smoke.gd"
const Command = preload("res://world/citadel_command_hall.gd")

func enter_wings(ex: Expedition) -> Wings:
	var terrace := enter_terrace(ex)
	if terrace == null:
		printerr("could not reach terrace from ", ex.route.get_script().resource_path, " note=",ex.note, " saved=",ex.ledger.data)
		quit(1)
		return null
	terrace.player = Terrace.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Wings

func enter_command(ex: Expedition, wings: Wings) -> Command:
	if not walk_to(wings,Wings.OUTLET): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Command

func order_fixture(id: String) -> Command:
	var r := Command.new()
	r.load_id = id
	r.player = r.enemy+Vector2(-38,0)
	r.order_next = true
	r.step(Vector2.ZERO)
	return r

func beat(ex: Expedition, r: Command) -> bool:
	var seen_echo := false
	for i in range(3200):
		if r.foe_hp <= 0 or r.fighter.hp <= 0:
			break
		var d := r.enemy-r.player
		var motion := d.normalized() if d.length() > 39.0 else Vector2.ZERO
		var guard := false
		var punish := r.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and r.foe_ticks >= 12 and d.length() <= 48.0
		if r.foe_state == Route.Sentry.WINDUP:
			motion = Vector2.ZERO
			if r.move == Command.Move.CLEAVE:
				guard = r.foe_ticks <= 3
			else:
				var rank := r.first_rank if r.move == Command.Move.ORDER else r.echo_rank
				seen_echo = seen_echo or r.move == Command.Move.ECHO
				if not r.safe_for(r.player,rank):
					motion = Vector2.UP if rank > r.row_of(r.enemy) else Vector2.DOWN
		r.fighter.aim(d)
		ex.field_tick(motion,"light" if punish and r.fighter.phase == Fighter.Phase.IDLE else "",guard)
	return seen_echo and r.foe_hp == 0 and r.fighter.hp == 100

func _initialize() -> void:
	var orders := order_fixture(Wings.RECORDS)
	var supplies := order_fixture(Wings.SUPPLIES)
	check(orders.foe_state == Route.Sentry.WINDUP and orders.move == Command.Move.ORDER and orders.first_rank == 5 and orders.echo_rank == 4,"command fixes both rows before Borin moves")
	check(orders.echo_visible() and not supplies.echo_visible(),"records show the dashed echo during the first warning, supplies do not")
	supplies.foe_ticks = 1
	supplies.step(Vector2.ZERO,"",true)
	check(supplies.fighter.hp == 74 and supplies.echo_visible() and supplies.burst_rank == 5 and supplies.foe_ticks == Command.ECHO_TICKS,"first pulse beats a facing guard and opens a full second warning")
	orders.player.y += 32
	orders.foe_ticks = 1
	orders.step(Vector2.ZERO)
	check(orders.fighter.hp == 100 and orders.first_rank == 5 and orders.echo_rank == 4,"vacating the selected row works; neither warning tracks")
	orders.player.y -= 64
	orders.foe_ticks = 1
	orders.step(Vector2.ZERO)
	check(orders.fighter.hp == 74 and orders.foe_state == Route.Sentry.RECOVER and orders.burst_rank == 4,"only the announced echo row hits and the boss opens afterward")
	var reserve := Command.new()
	reserve.foe_hp = Command.MAX_HP / 2
	reserve.player = reserve.enemy+Vector2(-38,0)
	reserve.order_next = true
	reserve.step(Vector2.ZERO)
	check(reserve.reserve_pending and reserve.reserve_rank == 5, "half-health order announces a fixed return rank")
	reserve.player.y += 32
	reserve.foe_ticks = 1
	reserve.step(Vector2.ZERO)
	check(reserve.fighter.hp == 100 and reserve.echo_rank == 4, "first reserve warning can be evaded normally")
	reserve.foe_ticks = 1
	reserve.step(Vector2.ZERO)
	check(reserve.foe_state == Route.Sentry.WINDUP and reserve.echo_rank == 5 and reserve.foe_ticks == Command.ECHO_TICKS, "second pulse leaves a full warning for reserve; no premature recovery")
	reserve.player.y -= 32
	reserve.foe_ticks = 1
	reserve.step(Vector2.ZERO)
	check(reserve.fighter.hp == 74 and reserve.foe_state == Route.Sentry.RECOVER and reserve.foe_ticks == 53, "reserve hits its announced lane and rewards a longer opening")
	var seed := old_save(20)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus"]:
		seed[key] = true
	seed.citadel_salvage = Wings.NONE
	write_seed(path,seed)
	var ex := Expedition.new(path)
	var w := enter_wings(ex)
	check(not ex.ledger.data.ash_general and not ex.ledger.data.field_dressing_used,"v20 migration doesn't invent victory or spend a dressing")
	check(not w.walkable(Wings.OUTLET),"inner gate holds until a load is chosen")
	check(choose(ex,w,Wings.ARCHIVE),"walk successfully to archive and commit")
	var r := enter_command(ex,w)
	if r == null:
		printerr("FAIL: command hall not reached")
		quit(1)
		return
	check(r.fighter == w.fighter and r.load_id == Wings.RECORDS and not r.walkable(Command.OUTLET),"connected records route transfers fighter; final gate collides")
	r.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == w and w.player == Wings.OUTLET and w.fighter.hp == 100 and ex.terrace_return.fighter == w.fighter,"KO retries at the door and refreshes the same fighter across the return chain")
	r = enter_command(ex,w)
	check(walk_to(r,Vector2(267,176)),"walk to the command arena")
	var records_win := beat(ex,r)
	if not records_win: print("records: player %s boss %s hp %d boss hp %d" % [r.player,r.enemy,r.fighter.hp,r.foe_hp])
	check(records_win,"stock axe defeats both ranks and blade with records without taking any damage")
	check(ex.ledger.data.ash_general and not ex.dirty and walk_to(r,Command.OUTLET),"victory persists and physically opens the tunnel")
	var cold := Expedition.new(path)
	r = enter_command(cold,enter_wings(cold))
	check(r.foe_state == Route.Sentry.DEAD and r.walkable(Command.OUTLET) and r.burst_ticks == 0,"a cold reload preserves clearance without live hazards")
	seed.citadel_salvage = Wings.SUPPLIES
	write_seed(alt_path,seed)
	var alt := Expedition.new(alt_path)
	r = enter_command(alt,enter_wings(alt))
	check(r.load_id == Wings.SUPPLIES and walk_to(r,Command.MEDKIT),"the southern route reaches the same arena and the field coffer")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(not r.medicine_used,"interacting at full health doesn't spend the dressing")
	r.fighter.hp = 60
	var store := alt.store
	alt.store = Store.new("user://no-command-%s/slot" % OS.get_process_id())
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.fighter.hp == 60 and not r.medicine_used and not alt.ledger.data.field_dressing_used,"failed checkpoint rolls back the spend, with no free heal")
	alt.store = store
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.fighter.hp == 100 and alt.ledger.data.field_dressing_used and not alt.dirty,"dressing restores 40 health once and persists")
	r.fighter.hp = 88
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.fighter.hp == 88,"coffer remains empty when interacted with again")
	var again := Expedition.new(alt_path)
	r = enter_command(again,enter_wings(again))
	check(r.medicine_used and walk_to(r,Vector2(267,176)),"cold return retains spent dressing; navigating to the arena still works")
	var supplies_win := beat(again,r)
	if not supplies_win: print("supplies: player %s boss %s hp %d boss hp %d" % [r.player,r.enemy,r.fighter.hp,r.foe_hp])
	check(supplies_win,"stock axe clears with late warnings and without needing the heal on this attempt")
	var invalid := again.ledger.snapshot()
	invalid.citadel_salvage = Wings.RECORDS
	check(not Ledger.valid(invalid),"save refuses an infirmary spend on the records route")
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Citadel Command Hall: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

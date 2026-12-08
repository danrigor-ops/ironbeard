extends "res://tests/blackstone_watch_loft_smoke.gd"
const Quarry = preload("res://world/blackstone_quarry_refuge.gd")
const Hall = preload("res://world/blackstone_oath_hall.gd")
const Home = preload("res://world/ironhold_homecoming.gd")

func use_at(ex: Expedition, r: Route, at: Vector2) -> bool:
	if not walk_to(r,at): return false
	ex.field_tick(Vector2.ZERO,"interact",false)
	return true

func enter_quarry(ex: Expedition) -> Quarry:
	var loft := enter_loft(ex,approach(ex))
	if loft == null or not use_at(ex,loft,Loft.REFUGE): return null
	return ex.route as Quarry

func _initialize() -> void:
	var seed := old_save(49)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","canal_bridge","devourer","blackstone_watch","blackstone_record","granary_scale","blackstone_exit_order"]:
		seed[key] = true
	var save := FileAccess.open(path,FileAccess.WRITE)
	save.store_string(JSON.stringify(seed))
	save.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.quarry_anchor and not ex.ledger.data.quarry_register,"v49 signed order opens only the approach")
	check(Journal.entry(Journal.MAIN,ex.ledger.data).second.contains("signed order"),"the next story entry points to the new far stair")
	var r := enter_quarry(ex)
	if r == null:
		printerr("FAIL: signed order does not open Quarry Refuge")
		quit(1)
		return
	check(r.player == Quarry.ENTRY and r.fighter == ex.quarry_return.fighter and ex.journey_segment() == 2,"stair preserves the expedition fighter and Blackstone timer")
	check(not walk_to(r,Quarry.MIDDLE_WINCH) and not walk_to(r,Quarry.REGISTER),"closed spans physically block both crossings")
	check(use_at(ex,r,Quarry.WEST_WINCH) and r.motion > 0 and not r.span_open(Quarry.Beam.WEST),"west span is still solid to entry while lowering")
	for i in range(35): ex.field_tick(Vector2.ZERO,"",false)
	check(r.span_open(Quarry.Beam.WEST) and not r.span_open(Quarry.Beam.EAST),"a settled weight opens one crossing")
	check(use_at(ex,r,Quarry.MIDDLE_WINCH),"cross the west span and reach the middle mechanism")
	for i in range(35): ex.field_tick(Vector2.ZERO,"",false)
	check(r.span_open(Quarry.Beam.EAST) and not r.span_open(Quarry.Beam.WEST),"moving the counterweight closes the west behind you")
	check(use_at(ex,r,Quarry.MIDDLE_WINCH),"the middle lever stays reachable")
	for i in range(35): ex.field_tick(Vector2.ZERO,"",false)
	check(r.span_open(Quarry.Beam.WEST) and not r.span_open(Quarry.Beam.EAST),"reversal prevents a one-way softlock from the middle")
	ex.field_tick(Vector2.ZERO,"interact",false)
	for i in range(36): ex.field_tick(Vector2.ZERO,"",false)
	check(use_at(ex,r,Quarry.REGISTER) and not r.claimed and not r.shortcut_open,"reading early cannot open the service passage")
	check(use_at(ex,r,Quarry.ANCHOR) and r.pinned and ex.ledger.data.quarry_anchor and not ex.ledger.data.quarry_register,"anchor is an independent durable safety checkpoint")
	var cold := Expedition.new(path)
	r = enter_quarry(cold)
	check(r != null and r.span_open(Quarry.Beam.WEST) and r.span_open(Quarry.Beam.EAST) and not r.walkable(Quarry.HALL_PASS),"cold return keeps both spans walkable and the far passage locked")
	var xp := cold.ledger.experience()
	check(use_at(cold,r,Quarry.REGISTER) and cold.ledger.data.quarry_register and cold.ledger.experience() == xp+55,"reading the final register pays once")
	check(use_at(cold,r,Quarry.REGISTER) and cold.ledger.experience() == xp+55,"rereading grants no further XP")
	check(use_at(cold,r,Quarry.HALL_PASS) and cold.route is Hall and cold.route.player == Hall.CLERK_ENTRY,"the real unlocked door reaches the north balcony")
	check(not cold.ledger.data.hollow_knight and not cold.ledger.data.granary_marks and cold.route.foe_hp == Hall.MAX_HP,"alternate entry does not skip the fight or forge witness evidence")
	check(walk_to(cold.route,Hall.ENTRY),"the normal hall exit remains reachable")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(cold.route is Granary and cold.route.player == Granary.OUTLET and cold.quarry_return == null and cold.loft_return == null,"exit still reaches the normal granary with no stale travel references")
	var home := Home.new()
	home.quarry_register = true
	check(home.witness_line().contains("Thirty-six"),"the families get a line at the final witness wall")
	var invalid := cold.ledger.snapshot()
	invalid.quarry_anchor = false
	check(not Ledger.valid(invalid),"save validation requires a pinned path before the register")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Blackstone Quarry Refuge: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

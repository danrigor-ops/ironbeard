extends "res://tests/oath_hall_smoke.gd"
const Boulevard = preload("res://world/sunken_boulevard.gd")
const UPPER := Vector2(336,80)
const LOWER := Vector2(336,208)

func enter_sluice(ex: Expedition) -> Sluice:
	var hall := enter(ex)
	if hall == null: return null
	hall.player = Hall.GATE
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Sluice

func _initialize() -> void:
	var v12 := old_save(12)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","canal_bridge","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight"]:
		v12[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(v12))
	f.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and ex.ledger.data.sluice_mode == Sluice.PRESSURE and not ex.ledger.data.evacuation_register,"v12 migrates with normal pressure and no evidence")
	var r := enter_sluice(ex)
	if r == null:
		printerr("FAIL: no Sunken Halls from opened stair")
		quit(1)
		return
	check(r.player == Sluice.ENTRY and r.fighter == ex.hall_return.fighter,"new route enters at the safe stair and carries fighter state")
	check(r.walkable(UPPER) and not r.walkable(LOWER),"pressure floats deck but blocks lower causeway")
	check(not r.clear_line(Vector2(224,208),Vector2(432,208)),"water blocks lower hit lines")
	ex.field_tick(Vector2.ZERO,"",false)
	check(walk_to(r,Sluice.REGISTER),"access west waterline")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not r.register_read,"submerged register is not collected by proximity")
	check(walk_to(r,Sluice.OUTLET-Vector2(32,0)) and r.walkable(Sluice.OUTLET),"walk to the flood door using the raised deck")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Boulevard,"the opened flood door connects the boulevard")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(r,Sluice.EAST),"far-side regulator reachable")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.mode == Sluice.DRAINED and r.walkable(LOWER) and not r.walkable(UPPER),"east valve swaps actual crossing collision")
	check(r.clear_line(Vector2(224,208),Vector2(432,208)) and not r.clear_line(Vector2(224,80),Vector2(432,80)),"line of sight follows both crossing states")
	check(walk_to(r,LOWER) and walk_to(r,Sluice.REGISTER),"walk the lower causeway back to the exposed register")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.register_read and ex.ledger.data.evacuation_register and not ex.dirty,"register read is saved independently of valve state")
	var cold := Expedition.new(path)
	r = enter_sluice(cold)
	check(r.mode == Sluice.DRAINED and r.register_read and r.player == Sluice.ENTRY,"cold reentry restores valve and evidence at safe west landing")
	check(walk_to(r,Sluice.WEST),"west regulator remains reachable when drained")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(r.mode == Sluice.PRESSURE and cold.ledger.data.evacuation_register,"reflooding cannot lose discovered evidence")
	check(not cold.ledger.capture_sluice(Sluice.PRESSURE,true),"no-op reread does not write another checkpoint")
	check(walk_to(r,Sluice.ENTRY),"stairs stay available at either water level")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(cold.route is Hall and cold.route.player == Hall.GATE,"return restores the actual Oath Hall doorway")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.sluice_mode = Sluice.DRAINED
	check(not Ledger.valid(impossible),"drain cannot precede knight victory")
	impossible.sluice_mode = Sluice.PRESSURE
	impossible.evacuation_register = true
	check(not Ledger.valid(impossible),"register cannot precede knight victory")
	var invalid := cold.ledger.snapshot()
	invalid.sluice_mode = "unknown"
	check(not Ledger.valid(invalid),"invalid water modes are rejected")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Sunken Sluice: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

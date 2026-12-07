extends "res://tests/emberforge_casting_smoke.gd"
const EXPOSED := Vector2(272,144)
const NEXT_TILE := Vector2(304,144)

func enter_terrace(ex: Expedition) -> Terrace:
	var casting := enter_casting(ex)
	if casting == null: return null
	casting.player = Casting.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Terrace

func _initialize() -> void:
	var v18 := old_save(18)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus"]:
		v18[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(v18))
	f.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.ash_eye_unbound,"migration leaves the ash curse active")
	var r := enter_terrace(ex)
	if r == null:
		printerr("FAIL: no Citadel terrace after the casting chamber")
		quit(1)
		return
	check(r.player == Terrace.ENTRY and r.fighter == ex.casting_return.fighter,"transition shares the real player at safe steps")
	check(not r.walkable(Terrace.SHORTCUT) and not r.clear_line(Vector2(272,240),Vector2(336,240)),"lower gap blocks walking and attacks while bound")
	for i in range(100): ex.field_tick(Vector2.ZERO,"",false)
	check(r.phase == Terrace.Cast.WATCH and r.fighter.hp == 100,"roofed entry never acquires an ash mark")
	check(walk_to(r,Vector2(240,144)) and walk_to(r,EXPOSED) and r.phase == Terrace.Cast.MARK,"walking onto open terrace starts a warning")
	var original := r.marked
	check(walk_to(r,NEXT_TILE) and r.marked == original and not r.burns(r.player),"stepping off the first square cannot drag the mark")
	for i in range(r.clock_left): ex.field_tick(Vector2.ZERO,"",false)
	check(r.phase == Terrace.Cast.FLASH and r.fighter.hp == 100,"same locked mark flashes harmlessly after the player moves")
	var caught := Terrace.new()
	caught.player = EXPOSED
	caught.step(Vector2.ZERO)
	for i in range(Terrace.WARN): caught.step(Vector2.ZERO,"",true)
	check(caught.fighter.hp == 74 and caught.phase == Terrace.Cast.FLASH,"standing on the square at flash takes one hit regardless of guard")
	for i in range(Terrace.LINGER+Terrace.REST): caught.step(Vector2.ZERO)
	check(caught.fighter.hp == 74 and caught.phase == Terrace.Cast.WATCH,"displayed flare and recharge do not hit repeatedly")
	var straight := Terrace.new()
	check(walk_to(straight,Terrace.OUTLET-Vector2(32,0)) and straight.fighter.hp == 100 and not straight.shortcut_open,"plain movement can safely take the main courtyard without unbinding")
	check(straight.walkable(Terrace.OUTLET) and not straight.walkable(Terrace.SERVICE_DOOR),"postern entry is available while the service door requires unbinding")
	check(walk_to(r,Terrace.VESSEL),"reachable lower alcove offers a fully protected approach")
	var cancel := Terrace.new()
	cancel.player = EXPOSED
	cancel.step(Vector2.ZERO)
	cancel.player = Terrace.VESSEL
	cancel.step(Vector2.ZERO,"interact")
	check(cancel.shortcut_open and cancel.phase == Terrace.Cast.WATCH and cancel.marked == Vector2i(-1,-1),"unbinding cancels even a mark already charging")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.shortcut_open and ex.ledger.data.ash_eye_unbound and not ex.dirty,"vessel opens service gap and saves once")
	check(walk_to(r,Terrace.SHORTCUT) and r.clear_line(Vector2(272,240),Vector2(336,240)),"opened service passage can actually be crossed")
	r.player = EXPOSED
	for i in range(100): ex.field_tick(Vector2.ZERO,"",false)
	check(r.phase == Terrace.Cast.WATCH and r.fighter.hp == 100 and not ex.ledger.capture_ash_eye(),"exposed paving stays safe with no duplicate reward")
	var cold := Expedition.new(path)
	r = enter_terrace(cold)
	check(r.shortcut_open and r.phase == Terrace.Cast.WATCH and r.marked == Vector2i(-1,-1),"cold entry restores disabled curse without a battle pose")
	check(walk_to(r,Terrace.ENTRY),"return to the previous chapter on foot")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(cold.route is Casting and cold.route.player == Casting.OUTLET,"exit lands at the correct Casting Chamber doorway")
	cold.field_tick(Vector2.ZERO,"interact",false)
	r = cold.route as Terrace
	r.fighter.hp = 0
	cold.reset_or_drill()
	check(cold.route is Casting and cold.route.fighter.hp == 100 and cold.patterns_return.fighter == cold.route.fighter,"KO returns to the doorway and refreshes the shared fighter")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.ash_eye_unbound = true
	check(not Ledger.valid(impossible),"save rejects Ash Eye shutdown before Colossus victory")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Citadel Siege Terrace: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

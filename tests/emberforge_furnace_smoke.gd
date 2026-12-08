extends "res://tests/sunken_memorial_smoke.gd"
const RUNNER := Vector2(304,144)
const CATWALK := Vector2(304,240)

func enter_furnace(ex: Expedition) -> Furnace:
	var memorial := enter_memorial(ex)
	if memorial == null: return null
	memorial.player = Memorial.GATE
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Furnace

func _initialize() -> void:
	var v15 := old_save(15)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king"]:
		v15[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(v15))
	f.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.tempered_blank,"v15 migrates without awarding the material")
	var room := enter_furnace(ex)
	if room == null:
		printerr("FAIL: opened Emberforge stair did not transition")
		quit(1)
		return
	check(room.player == Furnace.ENTRY and room.fighter == ex.memorial_return.fighter,"safe landing carries the actual fighter")
	check(not room.walkable(Furnace.OUTLET) and not room.walkable(Vector2(304,112)),"the interlock and molten trench are real collision")
	check(walk_to(room,CATWALK) and walk_to(room,Furnace.PRESS),"cold catwalk reaches the press on foot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not room.claimed and room.status.contains("too cold"),"cold press denies extraction without consuming anything")
	check(walk_to(room,Furnace.FEED),"cross back to its feed station")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(room.fed and room.target_heat() == 94.0 and room.heat > Furnace.SAFE_HEAT,"feed adds heat smoothly toward the high state")
	for i in range(230): ex.field_tick(Vector2.ZERO,"",false)
	check(is_equal_approx(room.heat,94.0) and room.fighter.hp == 100,"unvented furnace overshoots, but the control station stays safe")
	check(walk_to(room,CATWALK) and walk_to(room,Furnace.PRESS) and room.fighter.hp == 100,"lower catwalk is safe even at maximum heat")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not room.claimed and room.status.contains("too hot"),"overheated press refuses to award or unseal")
	check(walk_to(room,Furnace.DAMPER),"reach the far damper on foot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(room.damper and room.target_heat() == 63.0 and room.heat < 94.0,"damper bleed starts cooling while feed stays on")
	check(walk_to(room,Furnace.PRESS),"move to the press while heat settles")
	for i in range(60): ex.field_tick(Vector2.ZERO,"",false)
	check(room.temperable() and is_equal_approx(room.heat,63.0),"balanced furnace holds indefinitely inside the work band")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(room.claimed and ex.ledger.data.tempered_blank and not ex.dirty and room.walkable(Furnace.OUTLET),"run the press once, save the material and release the physical gate")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not ex.ledger.capture_tempered_blank() and room.target_heat() == Furnace.SAFE_HEAT,"repeat interaction pays nothing and leaves the furnace cooling")
	check(walk_to(room,Furnace.OUTLET) and walk_to(room,Furnace.ENTRY),"walk both the released gate and return stairs")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Memorial and ex.route.player == Memorial.GATE,"return lands at the correct opened stair")
	var cold := Expedition.new(path)
	room = enter_furnace(cold)
	check(room.claimed and room.shortcut_open and not room.fed and room.heat == Furnace.SAFE_HEAT,"cold restart restores success without resuming hazardous heat")
	var exposed := Furnace.new()
	exposed.player = RUNNER
	exposed.fed = true
	exposed.heat = 94.0
	exposed.step(Vector2.ZERO,"",true)
	check(exposed.fighter.hp == 82 and exposed.sparks > 0,"hot runner damages through a frontal guard")
	for i in range(53): exposed.step(Vector2.ZERO)
	check(exposed.fighter.hp == 82,"the burn cooldown prevents frame-by-frame hits")
	exposed.step(Vector2.ZERO)
	check(exposed.fighter.hp == 64,"remaining above the source causes another burn after the cooldown")
	exposed.player = CATWALK
	for i in range(70): exposed.step(Vector2.ZERO)
	check(exposed.fighter.hp == 64,"standing on stone at the same heat causes no damage")
	var ram := Furnace.new()
	check(ram.foe_state == Route.Sentry.DEAD and ram.walkable(Furnace.RAM),"depressurized ram sits below the cold runner")
	ram.fed = true
	ram.damper = true
	ram.heat = 63.0
	ram.player = Furnace.RAM-Vector2(40,0)
	ram.step(Vector2.ZERO)
	ram.step(Vector2.ZERO)
	check(ram.foe_state == Route.Sentry.WINDUP and ram.ram_lane().has_point(ram.player),"working pressure wakes the ram and marks its actual left strike")
	ram.resolve_hit(80,true)
	check(ram.foe_hp == Furnace.RAM_HP,"armour holds until the piston is out")
	for i in range(5): ram.step(Vector2.UP)
	check(ram.walkable(ram.player) and not ram.ram_lane().has_point(ram.player),"the narrow edge of the runner is physically reachable")
	ram.foe_ticks = 1
	ram.step(Vector2.ZERO)
	check(ram.foe_state == Route.Sentry.RECOVER and ram.fighter.hp == 100,"leaving the stripe avoids the piston before it retracts")
	ram.player = Furnace.RAM-Vector2(42,0)
	var got_perfect := false
	for i in range(460):
		if ram.ram_disabled or ram.fighter.hp <= 0: break
		ram.fighter.aim(Vector2.RIGHT)
		var block := ram.foe_state == Route.Sentry.WINDUP and ram.foe_ticks <= 3
		var punish := ram.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and ram.foe_ticks > 19
		ram.step(Vector2.ZERO,"light" if punish and ram.fighter.phase == Route.Fighter.Phase.IDLE else "",block)
		got_perfect = got_perfect or ram.foe_state == Route.Sentry.STAGGER
	check(got_perfect and ram.ram_disabled and ram.fighter.hp == 100,"stock weapon clears the ram unhurt through actual perfect blocks and punishes")
	ram.damper = false
	ram.heat = 94.0
	for i in range(60): ram.step(Vector2.ZERO)
	check(ram.fighter.hp == 100 and ram.foe_state == Route.Sentry.DEAD,"defeated ram vents only the runner and never reactivates")
	check(not ram.temperable() and ram.target_heat() == 94.0,"runner vent cannot skip the press heat puzzle")
	var west := Furnace.new()
	west.heat = 94.0
	west.fed = true
	west.player = Furnace.RAM-Vector2(38,0)
	west.step(Vector2.ZERO)
	west.step(Vector2.ZERO)
	west.heat = Furnace.RAM_WAKE-1
	west.fed = false
	west.step(Vector2.ZERO)
	check(west.foe_state == Route.Sentry.DEAD and west.foe_hp == Furnace.RAM_HP,"cutting heat safely retracts the armed ram without awarding a kill")
	room.fighter.hp = 0
	cold.reset_or_drill()
	check(cold.route is Memorial and cold.route.fighter.hp == 100 and cold.boulevard_return.fighter == cold.route.fighter,"retry refreshes the single shared fighter at the previous doorway")
	var wrong := Ledger.DEFAULTS.duplicate()
	wrong.tempered_blank = true
	check(not Ledger.valid(wrong),"save refuses the blank before the Drowned King")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Emberforge Furnace: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

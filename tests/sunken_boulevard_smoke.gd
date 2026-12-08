extends "res://tests/sunken_sluice_smoke.gd"
const NORTH_SPAN := Vector2(304,80)
const SOUTH_SPAN := Vector2(304,240)
const MID_SPAN := Vector2(304,176)
const EAST_BANK := Vector2(432,80)
const WEST_BANK := Vector2(208,80)

func enter_boulevard(ex: Expedition) -> Boulevard:
	var sluice := enter_sluice(ex)
	if sluice == null: return null
	sluice.player = Sluice.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Boulevard

func _initialize() -> void:
	var version := old_save(13)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight"]:
		version[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(version))
	f.close()
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.boulevard_bridge and not ex.ledger.data.refuge_names,"v13 migration leaves the bridge and names undiscovered")
	var street := enter_boulevard(ex)
	if street == null:
		printerr("FAIL: no Boulevard from opened upper deck")
		quit(1)
		return
	check(street.mode == Sluice.PRESSURE and street.fighter == ex.sluice_return.fighter and street.player == Boulevard.ENTRY,"pressure and player identity reach the new room")
	check(street.walkable(NORTH_SPAN) and not street.walkable(SOUTH_SPAN) and not street.walkable(MID_SPAN),"only the pressure span allows first crossing")
	check(walk_to(street,WEST_BANK),"walk from the stairs to the current bank")
	street.tide_tick = Boulevard.TIDE_WARN
	check(street.warning() and not street.surging(),"the foam warning precedes force")
	street.player = NORTH_SPAN
	street.tide_tick = Boulevard.TIDE_RISE
	street.step(Vector2.ZERO)
	check(street.player.x < NORTH_SPAN.x-2 and street.fighter.hp == 100,"surge shoves a stationary actor without damage")
	street.player = NORTH_SPAN
	street.tide_tick = Boulevard.TIDE_RISE
	street.step(Vector2.ZERO,"",true)
	check(street.player.x > NORTH_SPAN.x-0.3 and street.player.x < NORTH_SPAN.x,"guard braces against the current")
	street.player = WEST_BANK
	street.tide_tick = 0
	for i in range(280):
		if street.player.x >= EAST_BANK.x-1: break
		ex.field_tick(Vector2.RIGHT,"",street.surging())
	check(street.player.x >= EAST_BANK.x-1 and street.fighter.hp == 100,"actual pressure crossing with stock fighter and no dodge")
	check(walk_to(street,Boulevard.BRIDGE_WINCH),"east landing opens access to the bridge winch")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(street.walkable(MID_SPAN) and ex.ledger.data.boulevard_bridge and not ex.dirty,"winch creates and saves a walkable return bridge")
	check(walk_to(street,MID_SPAN) and walk_to(street,Boulevard.ENTRY),"return across the center bridge without current")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Sluice and ex.route.player == Sluice.OUTLET,"physical exit returns to the flood door")
	var sluice := ex.route as Sluice
	check(walk_to(sluice,Sluice.EAST),"the upstream east regulator remains reachable from the door")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(sluice.mode == Sluice.DRAINED and ex.ledger.data.sluice_mode == Sluice.DRAINED,"same valve lowers pressure in both rooms")
	check(walk_to(sluice,Sluice.OUTLET),"return to the Boulevard doorway on foot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	street = ex.route as Boulevard
	check(street != null and street.mode == Sluice.DRAINED and not street.walkable(NORTH_SPAN) and street.walkable(SOUTH_SPAN) and street.walkable(MID_SPAN),"drained opens the lower road and keeps the built bridge")
	check(walk_to(street,Boulevard.REFUGE),"walk to the exposed lower refuge")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(street.refuge_read and ex.ledger.data.refuge_names and not ex.ledger.data.evacuation_register,"refuge names are optional and independent of the upstream register")
	var alternate := Boulevard.new()
	alternate.configure(Sluice.DRAINED,false,false)
	check(walk_to(alternate,SOUTH_SPAN) and walk_to(alternate,Boulevard.OUTLET-Vector2(32,0)),"new drained approach can reach the memorial without a prior bridge or gear")
	check(not alternate.surging() and alternate.walkable(Boulevard.OUTLET),"drained route has no current and reaches the memorial stair")
	var jets := Boulevard.new()
	jets.configure(Sluice.DRAINED,false,false)
	jets.player = Vector2(252,240)
	jets.jet_tick = Boulevard.JET_WARN
	check(jets.jet_warning(0) and not jets.jet_live(0),"visible foam warning precedes lower street damage")
	jets.step(Vector2.ZERO)
	check(jets.fighter.hp == 100,"warned drain does not hit early")
	jets.jet_tick = Boulevard.JET_ON
	jets.step(Vector2.ZERO)
	check(jets.fighter.hp == 84 and jets.jet_live(0),"live jet hits a dwarf inside its marked footprint")
	jets.step(Vector2.ZERO)
	check(jets.fighter.hp == 84,"stationary dwarf only takes one hit per jet burst")
	jets.jet_tick = Boulevard.JET_END
	jets.step(Vector2.ZERO)
	jets.jet_tick = Boulevard.JET_ON
	jets.step(Vector2.ZERO)
	check(jets.fighter.hp == 68,"new cycle restores contact after the vent goes quiet")
	jets.player = Vector2(312,240)
	jets.jet_tick = Boulevard.JET_ON-Boulevard.JET_OFFSET[1]
	jets.step(Vector2.ZERO)
	check(jets.jet_live(1) and not jets.jet_live(0) and jets.fighter.hp == 68,"second jet is offset; center stone is safe")
	var crossing := Boulevard.new()
	crossing.configure(Sluice.DRAINED,false,false)
	crossing.player = Vector2(229,240)
	crossing.jet_tick = Boulevard.JET_END
	for i in range(50):
		if crossing.player.x >= 310.0: break
		crossing.step(Vector2.RIGHT)
	check(crossing.player.x >= 310.0 and crossing.fighter.hp == 100,"stock dwarf crosses first quiet jet to the center stone")
	crossing.jet_tick = Boulevard.JET_END-Boulevard.JET_OFFSET[1]
	for i in range(72):
		if crossing.player.x >= 432.0: break
		crossing.step(Vector2.RIGHT)
	check(crossing.player.x >= 432.0 and crossing.fighter.hp == 100,"stock dwarf waits on dry stones then reaches the east bank")
	crossing.mode = Sluice.PRESSURE
	crossing.jet_tick = Boulevard.JET_ON
	check(not crossing.jet_live(0) and not crossing.jet_warning(0),"pressure span never shows submerged drain hazards")
	var cold := Expedition.new(path)
	street = enter_boulevard(cold)
	check(street.mode == Sluice.DRAINED and street.refuge_read and street.shortcut_open and street.tide_tick == 0,"cold return restores only safe persistent facts")
	cold.reset_or_drill()
	check(cold.route is Sluice and cold.route.player == Sluice.OUTLET,"Q returns to the prior safe doorway")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.boulevard_bridge = true
	check(not Ledger.valid(impossible),"checkpoint refuses a lowered bridge before the knight")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Flooded Boulevard: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

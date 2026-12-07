extends "res://tests/fallen_route_smoke.gd"
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Expedition = preload("res://progression/expedition.gd")
var path := "user://pumpworks-test-%s.json" % OS.get_process_id()

func approach(ex: Expedition) -> void:
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Landing.COURT_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Court.STAIRS

func _initialize() -> void:
	var pressure := Mine.new()
	check(not pressure.walkable(Mine.SHORTCUT),"lower sluice is initially solid")
	check(pressure.vent_phase() == Mine.Vent.QUIET,"quiet state gives safe crossing window")
	pressure.player = Vector2(272,144)
	pressure.pressure_tick = Mine.WARN_AT-1
	pressure.step(Vector2.ZERO)
	check(pressure.vent_phase() == Mine.Vent.WARNING and pressure.fighter.hp == 100,"amber warning starts before damage")
	for i in range(Mine.ERUPT_AT-Mine.WARN_AT):
		pressure.step(Vector2.ZERO,"",true)
	check(pressure.vent_phase() == Mine.Vent.BLOW and pressure.fighter.hp == 82,"steam burst deals floor damage through frontal guard")
	for i in range(32): pressure.step(Vector2.ZERO)
	check(pressure.fighter.hp == 82,"a burst cannot deliver 60 stacked hits")
	while pressure.pressure_tick != Mine.ERUPT_AT: pressure.step(Vector2.ZERO)
	check(pressure.fighter.hp == 64,"next pressure cycle can damage again")
	var quick := Mine.new()
	quick.player = Vector2(239,144)
	for i in range(64): quick.step(Vector2.RIGHT)
	check(quick.player.x >= 352.0 and quick.fighter.hp == 100,"timed low route is physically crossable during quiet stretch")
	var v4 := Ledger.DEFAULTS.duplicate()
	v4.erase("pump_bled")
	v4.erase("blacksteel")
	v4.erase("fitting")
	v4.erase("crew_rescued")
	v4.erase("crew_isolated")
	v4.erase("canal_bridge")
	v4.erase("devourer")
	v4.version = 4
	v4.sentinel = true
	v4.cache = true
	v4.returned = true
	v4.signal = true
	v4.shift_log = true
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(v4))
	file.close()
	var ex := Expedition.new(path)
	approach(ex)
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Court and not ex.route.shortcut_open,"stairs actually require Gatekeeper victory")
	ex.route.restore_victory()
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Mine and ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.blacksteel,"v4 migrates and open stair reaches mine")
	var mine := ex.route as Mine
	check(mine.player == Mine.ENTRY and not mine.claimed,"new chapter preserves fighter without free salvage")
	mine.player = Mine.COFFER
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not mine.claimed,"recovery chest cannot be opened while the pump is live")
	mine.player = Mine.ENTRY
	check(walk_to(mine,Vector2(240,48)) and walk_to(mine,Vector2(368,48)) and walk_to(mine,Vector2(368,112)) and walk_to(mine,Mine.RELIEF) and mine.fighter.hp == 100,"full northern bypass stays safe without waiting for steam")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(mine.vent_phase() == Mine.Vent.SAFE and mine.walkable(Mine.SHORTCUT) and ex.ledger.data.pump_bled and not ex.ledger.data.blacksteel,"valve suppresses the vents and opens the sluice before loot")
	check(walk_to(mine,Mine.COFFER),"walk from valve to reward")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.data.blacksteel and mine.claimed,"take blacksteel once and save it")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(mine.status.contains("empty") and ex.ledger.iron() == 1,"repeated chest use doesn't duplicate loot or change iron")
	check(walk_to(mine,Mine.SHORTCUT) and walk_to(mine,Mine.ENTRY),"open sluice changes real return path")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Court and ex.route.player == Court.STAIRS and ex.route.status.contains("Blacksteel"),"return through same court stair with salvage")
	var saved := Expedition.new(path)
	check(saved.at_forge and saved.ledger.data.gatekeeper and saved.ledger.data.blacksteel,"full checkpoint restores in safe forge with mine progress")
	approach(saved)
	saved.field_tick(Vector2.ZERO,"interact",false)
	mine = saved.route as Mine
	check(mine.claimed and mine.vent_phase() == Mine.Vent.SAFE and mine.walkable(Mine.SHORTCUT),"cleared recovery chest and safe route persist on re-entry")
	mine.fighter.hp = 0
	saved.reset_or_drill()
	check(saved.route is Court and saved.route.fighter.hp == 100 and saved.ledger.data.pump_bled,"KO returns to court with a workable shared fighter and saved progress")
	saved.reset_or_drill()
	saved.reset_or_drill()
	check(saved.route is Gallery and saved.route.fighter.hp == 100,"revived fighter remains valid across retreat to gallery")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.blacksteel = true
	check(not Ledger.valid(impossible),"validation rejects salvage without the pump")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Mine pumpworks: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

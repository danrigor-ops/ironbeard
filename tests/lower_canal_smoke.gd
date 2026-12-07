extends "res://tests/fallen_route_smoke.gd"
const Canal = preload("res://world/mine_lower_canal.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Expedition = preload("res://progression/expedition.gd")
var path := "user://canal-test-%s.json" % OS.get_process_id()

func before_canal(ex: Expedition) -> void:
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Landing.COURT_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Court.STAIRS
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Mine.CABLE_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Cable.CANAL_DOOR

func _initialize() -> void:
	var shut := Cable.new()
	shut.player = Cable.CANAL_DOOR
	shut.interact()
	check(not shut.canal_requested and shut.status.contains("crew"),"access actually depends on crew rescue")
	var v7 := Ledger.DEFAULTS.duplicate()
	v7.erase("canal_bridge")
	v7.erase("devourer")
	v7.version = 7
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","crew_isolated"]:
		v7[key] = true
	var out := FileAccess.open(path,FileAccess.WRITE)
	out.store_string(JSON.stringify(v7))
	out.close()
	var ex := Expedition.new(path)
	check(ex.at_forge and ex.ledger.data.crew_isolated and not ex.ledger.data.canal_bridge and ex.ledger.data.version == Ledger.VERSION,"v7 migrates preserving the rescue choice and closed bridge")
	before_canal(ex)
	ex.field_tick(Vector2.ZERO,"interact",false)
	var canal := ex.route as Canal
	check(canal != null and canal.preserved_hauler and canal.status.contains("saved hauler"),"preserved machine gets a distinct downstream scene beat")
	check(not canal.walkable(Vector2(304,144)) and not canal.walkable(Vector2(304,240)),"water and raised return bridge cannot be walked through")
	check(walk_to(canal,Canal.WEST) and canal.hint().contains("Ride"),"walk to marked near dock")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(canal.travel == Canal.Travel.RIDING and canal.ferry.x > Canal.WEST.x and canal.player == canal.ferry,"boarding starts smooth local motion and carries actor")
	for i in range(18): ex.field_tick(Vector2.DOWN,"interact",false)
	check(canal.travel == Canal.Travel.RIDING and canal.player == canal.ferry and canal.player.y == Canal.WEST.y,"movement and repeated interact cannot eject a rider over water")
	for i in range(60): ex.field_tick(Vector2.ZERO,"",false)
	check(canal.travel == Canal.Travel.AT_DOCK and canal.player == Canal.EAST and canal.walkable(canal.player),"arrive and resume on a safe shore")
	check(walk_to(canal,Canal.SOUNDING),"soundings are reachable from the far bank")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(canal.seen_sounding and canal.status.contains("feeding plate"),"sounding rail gives next encounter clue")
	check(walk_to(canal,Canal.RETURN_CRANK),"reach the return bridge crank from east")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.data.canal_bridge and canal.walkable(Vector2(304,240)),"pulling crank physically opens and saves the walkable span")
	check(walk_to(canal,Vector2(304,240)) and walk_to(canal,Canal.WEST),"cross back on foot instead of riding again")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(canal.travel == Canal.Travel.CALLING and canal.player.distance_to(Canal.WEST) < 2.0,"calling the ferry leaves the player onshore")
	for i in range(65): ex.field_tick(Vector2.ZERO,"",false)
	check(canal.ferry == Canal.WEST and canal.travel == Canal.Travel.AT_DOCK and canal.player.distance_to(Canal.WEST) < 2.0,"empty ferry returns independently")
	check(walk_to(canal,Canal.ENTRY),"safe walking return to the cable lift")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Cable and ex.route.player == Cable.CANAL_DOOR and ex.route.status.contains("bridge"),"authored exit restores the cable-gallery door")
	var cold := Expedition.new(path)
	before_canal(cold)
	cold.field_tick(Vector2.ZERO,"interact",false)
	canal = cold.route as Canal
	check(canal.shortcut_open and canal.player == Canal.ENTRY and canal.ferry == Canal.WEST,"cold entry restores shortcut but not a mid-channel rider")
	var alternate := Canal.new()
	alternate.configure_crew(false)
	check(alternate.status.contains("spare winch") and alternate.ferry == Canal.WEST,"fought hauler route has equal ferry access")
	var future := Ledger.DEFAULTS.duplicate()
	future.canal_bridge = true
	check(not Ledger.valid(future),"earlier save gates prevent a forged bridge")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Lower Canal: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

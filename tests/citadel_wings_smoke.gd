extends "res://tests/citadel_ash_terrace_smoke.gd"
const Wings = preload("res://world/citadel_salvage_wings.gd")
var alt_path := "user://wings-alternate-%s.json" % OS.get_process_id()

func write_seed(to: String, state: Dictionary) -> void:
	var f := FileAccess.open(to,FileAccess.WRITE)
	f.store_string(JSON.stringify(state))
	f.close()

func choose(ex: Expedition, r: Wings, point: Vector2) -> bool:
	if not walk_to(r,point): return false
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.field_tick(Vector2.ZERO,"interact",false)
	return true

func _initialize() -> void:
	var seed := old_save(19)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus"]:
		seed[key] = true
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and ex.ledger.data.citadel_salvage == Wings.NONE,"v19 saves migrate without deciding either wing")
	var terrace := enter_terrace(ex)
	check(not terrace.walkable(Terrace.SERVICE_DOOR),"a live Eye keeps the lower door blocked")
	check(walk_to(terrace,Terrace.OUTLET),"cross the active terrace on foot to its postern")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Wings
	if r == null:
		printerr("FAIL: postern did not reach the Salvage Wings")
		quit(1)
		return
	check(r.player == Wings.ENTRY and r.fighter == terrace.fighter and not r.service_open,"normal approach lands at the distinct main foyer")
	check(not r.walkable(Wings.NORTH) and not r.walkable(Wings.SOUTH),"both spans initially have collision")
	check(walk_to(r,Wings.ARCHIVE),"inspect the archive before committing")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.available_choice == Wings.RECORDS and r.selected == Wings.NONE and r.status.contains("lost"),"first interaction clearly previews the cost without saving")
	check(walk_to(r,Wings.INFIRMARY) and r.available_choice == Wings.NONE,"walking away clears the pending confirmation")
	check(walk_to(r,Wings.ARCHIVE),"return to the archive")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var normal_store := ex.store
	ex.store = Store.new("user://missing-wing-%s/no.json" % OS.get_process_id())
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.selected == Wings.NONE and ex.ledger.data.citadel_salvage == Wings.NONE and not r.walkable(Wings.NORTH),"checkpoint error does not decide or open either lift")
	ex.store = normal_store
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.selected == Wings.RECORDS and r.walkable(Wings.NORTH) and not r.walkable(Wings.SOUTH),"confirmation restores only the north span")
	check(walk_to(r,Wings.NORTH) and walk_to(r,Wings.OUTLET-Vector2(32,0)),"north span leads on foot to the inner gate")
	check(not r.walkable(Wings.OUTLET),"inner gate remains sealed beyond this slice")
	check(choose(ex,r,Wings.INFIRMARY) and ex.ledger.data.citadel_salvage == Wings.RECORDS,"a second load cannot overwrite the decision")
	var reload := Expedition.new(path)
	var t := enter_terrace(reload)
	t.player = Terrace.OUTLET
	reload.field_tick(Vector2.ZERO,"interact",false)
	r = reload.route as Wings
	check(r.selected == Wings.RECORDS and r.walkable(Wings.NORTH),"cold reload restores records and north collision")
	seed.ash_eye_unbound = true
	write_seed(alt_path,seed)
	var alt := Expedition.new(alt_path)
	t = enter_terrace(alt)
	check(walk_to(t,Terrace.SHORTCUT) and walk_to(t,Terrace.SERVICE_DOOR),"unbound Eye provides a physically distinct lower entrance")
	alt.field_tick(Vector2.ZERO,"interact",false)
	r = alt.route as Wings
	check(r != null and r.player == Wings.SERVICE and r.return_service and r.service_open,"service approach arrives beside the infirmary")
	check(choose(alt,r,Wings.INFIRMARY) and r.selected == Wings.SUPPLIES and r.walkable(Wings.SOUTH) and not r.walkable(Wings.NORTH),"supply choice commits only the south span")
	check(walk_to(r,Wings.SOUTH) and walk_to(r,Wings.OUTLET-Vector2(32,0)),"south also reaches the sealed inner gate without the records")
	check(walk_to(r,Wings.SERVICE),"shortcut entrance also works as a return door")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(alt.route is Terrace and alt.route.player == Terrace.SERVICE_DOOR,"service exit returns to the right side of the terrace")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.citadel_salvage = Wings.SUPPLIES
	check(not Ledger.valid(impossible),"a load cannot be claimed before the Citadel is reached")
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Citadel Salvage Wings: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

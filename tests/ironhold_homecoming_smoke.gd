extends "res://tests/throne_hollow_king_smoke.gd"
const Home = preload("res://world/ironhold_homecoming.gd")

func get_throne(ex: Expedition) -> Throne:
	return enter_throne(ex,enter_vault(ex))

func open_ending(ex: Expedition, home: Home) -> bool:
	if home == null or not walk_to(home,Home.BELL): return false
	ex.field_tick(Vector2.ZERO,"interact",false)
	return home.page == 0

func _initialize() -> void:
	var seed := old_save(26)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam","workshop_seal","ancient_warden","north_binding_cut","south_binding_cut"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var early := Expedition.new(path)
	check(not early.enter_homecoming() and early.at_forge,"forge doesn't shortcut a live Hollow King")
	var throne := get_throne(early)
	check(throne != null and not throne.walkable(Throne.OUTLET),"the threshold still has real collision before victory")
	throne.player = Throne.OUTLET-Vector2(0,-22)
	early.field_tick(Vector2.ZERO,"interact",false)
	check(early.route == throne and not throne.home_requested,"the live throne door doesn't accept Interact")
	seed.hollow_king = true
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.homecoming_seen,"v26 migration doesn't invent the ending")
	throne = get_throne(ex)
	check(walk_to(throne,Throne.OUTLET),"the cleared throne stair can be walked to")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Home
	if r == null:
		printerr("FAIL: the cleared throne did not return Borin to Ironhold")
		quit(1)
		return
	check(r.player == Home.ENTRY and r.fighter.hp == 100 and ex.vault_return == null and ex.warden_return == null,"homecoming safely resets the fighter and releases the expedition")
	check(walk_to(r,Home.WITNESS),"the witness wall is physically reachable")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.status.contains("families") and not r.finished,"without evidence the wall remains for the families")
	check(open_ending(ex,r) and r.bell_ticks > 0 and not ex.ledger.data.homecoming_seen,"ringing the bell starts the ending but doesn't skip the pages")
	var place := r.player
	ex.field_tick(Vector2.RIGHT,"heavy",false)
	check(r.page == 0 and r.player == place,"movement and attack input are paused on an ending page")
	for i in range(Home.LAST_PAGE):
		ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.page == Home.LAST_PAGE and not r.finished,"all four ending and credit pages are traversable")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.page < 0 and r.finished and ex.ledger.data.homecoming_seen and not ex.dirty,"leaving the last page stores completion and returns control")
	check(walk_to(r,Home.ENTRY),"can walk back to the forge")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.at_forge,"forge remains available after the ending")
	var cold := Expedition.new(path)
	check(cold.ledger.data.homecoming_seen and cold.enter_homecoming(),"cold replay is available from the forge when the king is defeated")
	check((cold.route as Home).finished and open_ending(cold,cold.route as Home),"replay starts at the bell without disturbing the completed state")
	cold.reset_or_drill()
	check(cold.at_forge and cold.ledger.data.homecoming_seen,"back to forge from a replay never removes completion")
	seed.royal_confession = true
	seed.refuge_names = true
	seed.crew_isolated = true
	seed.citadel_salvage = Wings.SUPPLIES
	write_seed(alt_path,seed)
	var alt := Expedition.new(alt_path)
	check(alt.enter_homecoming(),"cold cleared route can resume the epilogue without replaying the dungeon")
	r = alt.route as Home
	check(r.witness_line().contains("Names") and r.witness_line().contains("admission"),"named refuge and royal testimony recombine in the ending")
	check(r.smith_line().contains("isolator") and r.clinic_line().contains("field supplies"),"rescue and salvage decisions get their own responses")
	check(open_ending(alt,r),"evidence path reaches the same bell")
	alt.reset_or_drill()
	check(alt.at_forge and not alt.ledger.data.homecoming_seen,"exiting an unfinished epilogue leaves it available")
	var invalid := cold.ledger.snapshot()
	invalid.hollow_king = false
	check(not Ledger.valid(invalid),"save validation rejects completion before victory")
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Ironhold Homecoming: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

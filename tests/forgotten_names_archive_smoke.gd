extends "res://tests/forgotten_first_works_smoke.gd"
const Names = preload("res://world/forgotten_names_archive.gd")
const Home = preload("res://world/ironhold_homecoming.gd")

func visit_archive(ex: Expedition) -> Names:
	var first := enter_works(ex,enter_command(ex,enter_wings(ex)))
	if first == null or not walk_to(first,Works.ARCHIVE_STAIR):
		return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Names

func _initialize() -> void:
	var a := Names.new()
	for row: String in Names.MAP:
		check(row.length() == 20,"archive row fits native width")
	for variant in range(8):
		a.surface = [bool(variant & 1),bool(variant & 2),bool(variant & 4)]
		a._refresh_trace()
		check(a.receiver_reached == (variant == 3) and a.walkable(Names.CACHE_DOOR) == (variant == 3),"only a valid heading and full beam admit the configuration %d" % variant)
		for i in range(a.trace.size()-1):
			check(a.trace[i].x == a.trace[i+1].x or a.trace[i].y == a.trace[i+1].y,"beam segments remain cardinal through real tile centers")
	var locked := Names.new()
	check(not locked.walkable(Names.CACHE_DOOR) and not walk_to(locked,Names.ARCHIVE),"the shut archive wall has no bypass")
	var seed := old_save(43)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.unbound_names,"v43 keeps the seam without assuming archive discovery")
	var impossible := ex.ledger.snapshot()
	impossible.first_works_seam = false
	impossible.unbound_names = true
	check(not Ledger.valid(impossible),"archive discovery requires the reachable seam")
	a = visit_archive(ex)
	if a == null:
		check(false,"archive staircase reachable from First Works")
		return _finish()
	check(a.fighter == ex.archive_return.fighter and not ex.archive_return.witness_read,"archive takes the same fighter and doesn't silently read the rubbing")
	for i in Names.MIRRORS.size():
		check(walk_to(a,Names.center(Names.MIRRORS[i])),"reachable mirror pedestal %d" % i)
		ex.field_tick(Vector2.ZERO,"interact",false)
		check(a.receiver_reached == (i == 2),"each of the three turns is required")
		if i == 0:
			var reflected := a.trace.duplicate()
			ex.field_tick(Vector2.ZERO,"interact",false)
			check(a.trace != reflected and not a.walkable(Names.CACHE_DOOR),"mirrors remain reversible before collecting")
			ex.field_tick(Vector2.ZERO,"interact",false)
	check(a.trace == [Names.SOURCE,Names.MIRRORS[0],Names.MIRRORS[1],Names.MIRRORS[2],Names.RECEIVER],"actual path touches every device in order")
	check(walk_to(a,Names.ARCHIVE),"walk through the opened door to the archive")
	var xp := ex.ledger.experience()
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(a.claimed and ex.store.load_checkpoint().unbound_names and ex.ledger.experience() == xp+55,"reading saves the discovery and awards 55 XP")
	check(not ex.ledger.data.workshop_seal and not ex.ledger.data.ancient_warden and not ex.ledger.data.royal_confession,"no route clear or unrelated confession granted")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.experience() == xp+55,"no duplicate reward")
	check(walk_to(a,Names.ENTRY),"walk back through the stable archive door")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Works and ex.route.player == Works.ARCHIVE_STAIR and ex.route.walkable(Works.OUTLET),"exit reconnects without blocking the main workshop")
	var cold := Expedition.new(path)
	a = visit_archive(cold)
	check(a != null and a.claimed and a.shortcut_open and a.receiver_reached,"cold reload restores the powered door")
	cold._open_homecoming()
	var home := cold.route as Home
	check(home.unbound_names and walk_to(home,Home.WITNESS),"the later witness wall is reachable")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(home.status.contains("archive names") and home.page < 0,"the names are acknowledged without triggering credits")
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Forgotten Names Archive: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

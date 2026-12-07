extends "res://tests/forgotten_first_works_smoke.gd"
const Workshop = preload("res://world/forgotten_echo_workshop.gd")

func enter_shop(ex: Expedition) -> Workshop:
	var works := enter_works(ex,enter_command(ex,enter_wings(ex)))
	if works == null or not walk_to(works,Works.OUTLET):
		return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Workshop

func wait_ticks(ex: Expedition, ticks: int) -> void:
	for i in range(ticks):
		ex.field_tick(Vector2.ZERO,"",false)

func _initialize() -> void:
	var seed := old_save(22)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus","ash_general","first_works_seam"]:
		seed[key] = true
	seed.citadel_salvage = Wings.RECORDS
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.workshop_seal,"v22 migration keeps the lower seal closed")
	var r := enter_shop(ex)
	if r == null:
		printerr("FAIL: no lower workshop connection")
		quit(1)
		return
	check(r.player == Workshop.ENTRY and r.fighter == ex.works_return.fighter and not r.has_rubbing,"safe entry carries the fighter without assuming the rubbing")
	check(not r.walkable(Workshop.GATE) and not r.clear_line(Vector2(516,208),Workshop.GATE),"closed lower seal collides with movement and swings")
	check(walk_to(r,Workshop.TUNER),"the tuner is reachable without the clue")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not r.tuned and r.duration() == Workshop.SHORT_TAKE,"without the rubbing the default recording still works")
	check(walk_to(r,Workshop.COPY_PAD),"west recording plate is reachable")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.echo_ticks == Workshop.SHORT_TAKE-1,"record starts the fixed default take")
	wait_ticks(ex,Workshop.SHORT_TAKE)
	check(r.echo_ticks == 0 and not r.shortcut_open and r.status.contains("faded"),"waiting forfeits a take without closing off retries")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(r,Workshop.LIVE_PAD) and r.echo_ticks > Workshop.HOLD_TICKS,"stock movement reaches the linked plate with time left")
	r.player += Vector2(0,25)
	ex.field_tick(Vector2.ZERO,"",false)
	check(r.paired_ticks == 0 and not r.shortcut_open,"stepping off breaks the simultaneous hold")
	r.player = Workshop.LIVE_PAD
	wait_ticks(ex,Workshop.HOLD_TICKS-1)
	check(r.paired_ticks == Workshop.HOLD_TICKS-1 and not r.shortcut_open,"momentary contact does not open the latch")
	wait_ticks(ex,1)
	check(r.shortcut_open and r.echo_ticks == 0 and r.walkable(Workshop.GATE) and ex.ledger.data.workshop_seal and not ex.dirty,"last simultaneous tick opens and persists the gate")
	check(walk_to(r,Workshop.GATE) and not r.walkable(Workshop.OUTLET),"clear legal access to the Warden threshold without a false room transition")
	check(walk_to(r,Workshop.ENTRY),"can freely backtrack to the entrance")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Works and ex.route.player == Works.OUTLET,"return is to the lower workshop stair")
	var cold := Expedition.new(path)
	r = enter_shop(cold)
	check(r != null and r.shortcut_open and r.echo_ticks == 0 and not r.tuned,"a cold reload restores the seal, not a temporary recording")
	seed.first_works_rubbing = true
	write_seed(alt_path,seed)
	var alt := Expedition.new(alt_path)
	r = enter_shop(alt)
	check(r != null and r.has_rubbing and walk_to(r,Workshop.TUNER),"the known rubbing is a separate optional payoff")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(r.tuned and not alt.ledger.data.workshop_seal and r.duration() == Workshop.LONG_TAKE,"the rubbing enables the slower setting but doesn't skip the puzzle")
	check(walk_to(r,Workshop.COPY_PAD),"walk to the western plate from the tuner")
	alt.field_tick(Vector2.ZERO,"interact",false)
	wait_ticks(alt,110)
	check(walk_to(r,Workshop.LIVE_PAD) and r.echo_ticks >= Workshop.HOLD_TICKS,"the tuned recording allows about two extra seconds to cross")
	wait_ticks(alt,Workshop.HOLD_TICKS)
	check(r.shortcut_open and alt.ledger.data.workshop_seal,"the longer optional take opens the same gate")
	var invalid := alt.ledger.snapshot()
	invalid.first_works_seam = false
	invalid.first_works_rubbing = false
	check(not Ledger.valid(invalid),"rejecting a saved lower seal without the upper crossing")
	for slot in [path,alt_path]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(slot+suffix))
	print("Forgotten Echo Workshop: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

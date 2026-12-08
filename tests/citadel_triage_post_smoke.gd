extends "res://tests/citadel_wings_smoke.gd"
const Triage = preload("res://world/citadel_triage_post.gd")
const Home = preload("res://world/ironhold_homecoming.gd")
const WEST := Vector2(208,208)
const MID_W := Vector2(272,208)
const MID_E := Vector2(400,208)
const EAST := Vector2(464,208)

func wait_slack(post: Triage, bank: int) -> void:
	for i in range(Triage.PERIOD):
		if post.rhythm(bank) == Triage.END_PULSE+3:
			break
		post.step(Vector2.ZERO)

func visit(ex: Expedition) -> Triage:
	var terrace := enter_terrace(ex)
	if terrace == null: return null
	terrace.player = Terrace.OUTLET
	ex.field_tick(Vector2.ZERO,"interact",false)
	var wings := ex.route as Wings
	if wings == null or not walk_to(wings,Wings.TRIAGE): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Triage

func _initialize() -> void:
	var ward := Triage.new()
	for row: String in Triage.MAP:
		check(row.length() == 20,"triage row width remains native")
	ward.clock = Triage.WARN
	check(ward.warning(0) and not ward.firing(0),"gate warns before firing")
	ward.player = Triage.LANES[0].get_center()
	ward.clock = Triage.FIRE-1
	for i in range(4): ward.step(Vector2.ZERO)
	check(ward.fighter.hp == 82 and ward.firing(0) and not ward.firing(1),"pulse damages once and the two ward banks differ in timing")
	ward.player = WEST
	ward.medic = Triage.LANES[0].get_center()
	ward.following = true
	ward.step(Vector2.ZERO)
	check(not ward.following and ward.medic == Triage.ALCOVE and not ward.claimed,"a caught medic falls back to the alcove, leaving a fair retry")

	var seed := old_save(41)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","devourer","blackstone_watch","blackstone_record","granary_scale","hollow_knight","drowned_king","tempered_blank","iron_colossus"]:
		seed[key] = true
	write_seed(path,seed)
	var ex := Expedition.new(path)
	check(not ex.ledger.data.triage_rescued and ex.ledger.data.version == Ledger.VERSION,"v41 save migrates without claiming the rescue")
	var r := visit(ex)
	if r == null:
		check(false,"triage stair reachable in the approach wing")
		return _finish()
	check(ex.triage_return.selected == Wings.NONE and r.fighter == ex.triage_return.fighter,"optional branch before either salvage choice, shared fighter")
	var blocked := Vector2(240,144)
	check(not r.walkable(blocked) and r.walkable(Triage.LANES[1].get_center()),"solid partitions separate the true ward gates")
	check(walk_to(r,WEST),"reach first west staging edge")
	wait_slack(r,0)
	check(walk_to(r,MID_W) and walk_to(r,MID_E),"cross first ward at slack and reach midpoint")
	wait_slack(r,1)
	check(walk_to(r,EAST) and walk_to(r,Triage.ALCOVE) and r.fighter.hp == 100,"reach Nera without relying on a defensive class")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.following and not ex.ledger.data.triage_rescued,"asking to follow does not finish the rescue")
	check(walk_to(r,EAST),"walk around the right-hand partition")
	wait_slack(r,1)
	check(r.medic.x > 447 and r.walkable(r.medic),"the medic follows the real wall-safe path to the first gate")
	check(walk_to(r,MID_E) and walk_to(r,MID_W) and r.following,"both reach the central refuge without teleporting")
	wait_slack(r,0)
	check(walk_to(r,WEST) and walk_to(r,Triage.ENTRY),"bring the medic back through the second ward")
	for i in range(36): r.step(Vector2.ZERO)
	check(r.following and r.medic.distance_to(Triage.ENTRY) < 42.0 and r.fighter.hp == 100,"medic catches up at the exit before handover")
	var xp := ex.ledger.experience()
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.claimed and ex.store.load_checkpoint().triage_rescued and ex.ledger.experience() == xp+65,"physical escort commits its one-time reward")
	check(ex.ledger.data.citadel_salvage == Wings.NONE and not ex.ledger.data.ash_general and not r.warning(0),"rescue settles ward state without choosing a load or skipping the boss")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Wings and ex.route.player == Wings.TRIAGE,"normal return goes to the same stair")
	var cold := Expedition.new(path)
	r = visit(cold)
	check(r != null and r.claimed and not r.following and cold.ledger.experience() == xp+65,"cold reload restores safe room and no duplicate reward")
	cold._open_homecoming()
	var home := cold.route as Home
	check(home.triage_rescued and walk_to(home,Home.CLINIC),"Nera’s clinic is reachable in the epilogue")
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(home.status.begins_with("NERA:") and home.page < 0,"the clinic responds to the rescue without triggering credits")
	_finish()

func _finish() -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Citadel Triage Post: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

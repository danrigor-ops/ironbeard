extends SceneTree
const Exp = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Store = preload("res://progression/checkpoint_store.gd")
const Journal = preload("res://progression/contract_journal.gd")
const Cable = Exp.Cable
const Canal = Exp.Canal
const Den = Exp.Den
const Mine = Exp.Mine

var good := 0
var bad := 0

func check(ok: bool, label: String) -> bool:
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: "+label)
	return ok

func use(ex: Exp) -> void:
	ex.field_tick(Vector2.ZERO,"interact",false)

func walk(ex: Exp, points: Array) -> bool:
	for target: Vector2 in points:
		for i in range(400):
			var delta := target-ex.route.player
			if delta.length() <= 2 or ex.route.fighter.hp <= 0:
				break
			ex.field_tick(delta.normalized(),"",false)
		if not check(ex.route.player.distance_to(target) <= 2,"walked to %s (%s)" % [target,ex.route.player]):
			return false
	return true

func to_cable(ex: Exp) -> void:
	ex.enter_gallery()
	ex._enter_landing(ex.route as Exp.Gallery)
	ex._enter_court(ex.route as Exp.Landing)
	ex._enter_mine(ex.route as Exp.Court)
	ex.route.player = Mine.CABLE_DOOR
	use(ex)

func _initialize() -> void:
	var seed := Ledger.new_run(Ledger.Kit.BORIN)
	for id in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled"]:
		seed[id] = true
	var path := "user://mine-rescue-payoff-%s" % OS.get_process_id()
	var store := Store.new(path)
	check(store.save_checkpoint(seed),"write ordinary pre-rescue checkpoint")
	var ex := Exp.new(path)
	to_cable(ex)
	var unsurveyed := ex.route as Cable
	unsurveyed.player = Cable.SERVICE_RELEASE
	use(ex)
	check(not unsurveyed.surveyed_service and unsurveyed.foe_state != Cable.Sentry.DEAD,"without the survey the disconnect is unavailable")
	seed.survey_mode = "direct"
	check(store.save_checkpoint(seed),"add the recovered plate before any handover")
	ex = Exp.new(path)
	to_cable(ex)
	if not check(ex.route is Cable,"re-enter real Cable Gallery from Pumpworks"):
		finish(path)
		return
	var cable := ex.route as Cable
	if not walk(ex,[Cable.SERVICE_RELEASE]):
		finish(path)
		return
	check(cable.hint().contains("surveyed"),"near release is clearly marked")
	use(ex)
	check(cable.isolated and cable.shortcut_open and not ex.ledger.data.crew_rescued,"shortcut saves hauler but doesn't auto-rescue crew")
	if not walk(ex,[Vector2(272,240),Vector2(272,176),Vector2(464,176),Vector2(464,112),Cable.HATCH,Cable.CREW]):
		finish(path)
		return
	use(ex)
	check(store.load_checkpoint().crew_isolated and ex.ledger.data.crew_rescued,"shelter rescue records intact hauler")
	cable.player = Cable.CANAL_DOOR
	use(ex)
	var canal := ex.route as Canal
	if not check(canal != null and canal.preserved_hauler and not canal.walkable(Vector2(320,240)),"saved hauler doesn't open the bridge before asking"):
		finish(path)
		return
	if not walk(ex,[Canal.WEST_WINCH]):
		finish(path)
		return
	use(ex)
	check(canal.shortcut_open and store.load_checkpoint().canal_bridge,"west winch activates the real saved bridge")
	if not walk(ex,[Vector2(170,240),Vector2(440,240),Vector2(528,240),Vector2(528,112),Canal.SOUNDING]):
		finish(path)
		return
	use(ex)
	canal.player = Canal.DEN_DOOR
	use(ex)
	check(ex.route is Den and ex.route.clue and not ex.route.reinforced_bait,"saved machine pays off in traversal, not reinforced bait")
	check(Journal.entry(Journal.MAIN,ex.ledger.data).second.contains("west"),"journal reflects repair route")

	# Different checkpoint: fought the hauler and obtained its chain, not the west winch.
	seed.crew_rescued = true
	check(store.save_checkpoint(seed),"write combat-rescue equivalent")
	ex = Exp.new(path)
	to_cable(ex)
	ex.route.player = Cable.CANAL_DOOR
	use(ex)
	canal = ex.route as Canal
	canal.player = Canal.WEST_WINCH
	use(ex)
	check(not canal.shortcut_open and not canal.preserved_hauler,"combat path can't lower from west, ferry remains usable")
	canal.player = Canal.WEST
	use(ex)
	for i in range(65):
		ex.field_tick(Vector2.ZERO,"",false)
	check(canal.player == Canal.EAST and canal.travel == Canal.Travel.AT_DOCK,"spare winch still completes a real crossing")
	canal.player = Canal.SOUNDING
	use(ex)
	check(canal.status.contains("chain"),"east rail teaches the combat-route benefit")
	canal.player = Canal.DEN_DOOR
	use(ex)
	var den := ex.route as Den
	if not check(den != null and den.reinforced_bait,"combat-route clue configures the live encounter"):
		finish(path)
		return
	den.player = Den.BAIT
	use(ex)
	den.player = Den.BAIT+Vector2(-48,0)
	for i in range(46):
		ex.field_tick(Vector2.ZERO,"",false)
	check(den.bait_used and den.foe_state == Den.Sentry.STAGGER and den.foe_ticks == 122 and den.foe_hp == Den.MAX_HP,"chain buys thirty additional ticks and no free damage")
	den.player = Den.BAIT
	use(ex)
	check(not den.bait_ready,"extra stagger remains one use per attempt")
	finish(path)

func finish(path: String) -> void:
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Mine rescue consequences: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

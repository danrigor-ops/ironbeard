extends "res://tests/blackstone_granary_smoke.gd"
const Loft = preload("res://world/blackstone_watch_loft.gd")
const Journal = preload("res://progression/contract_journal.gd")

func enter_loft(ex: Expedition,g: Granary) -> Loft:
	if g == null or not walk_to(g,Granary.WATCH_LOFT): return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Loft

func lure(ex: Expedition,r: Loft,lane: int) -> bool:
	for i in range(95):
		if not r.live and r.warning == 0 and r.settle == 0: break
		ex.field_tick(Vector2.ZERO,"",false)
	if not walk_to(r,Loft.BAITS[lane]) or r.focus != lane or r.warning < 1: return false
	for i in range(12): ex.field_tick(Vector2.UP if lane == 0 else Vector2.DOWN,"",false)
	for j in range(100):
		if r.cut[lane] and not r.live: return true
		ex.field_tick(Vector2.ZERO,"",false)
	return false

func _initialize() -> void:
	var probe := Loft.new()
	check(not probe.walkable(Loft.GATE) and not walk_to(probe,Loft.RECEIPT),"real walls and closed door enclose the exit order")
	check(probe.clear_line(Loft.LAUNCH[0],Loft.BAITS[0]) and probe.clear_line(Loft.LAUNCH[1],Loft.BAITS[1]),"both projected bolt lanes are physically unobstructed")
	probe.player = Loft.BAITS[0]
	probe.step(Vector2.ZERO)
	check(probe.warning == Loft.WARNING and not probe.live and not probe.cut[0],"stepping onto a plate only signals the warning")
	for i in range(Loft.WARNING): probe.step(Vector2.ZERO)
	check(probe.live and probe.bolt == Loft.LAUNCH[0] and not probe.cut[0],"a visible projectile spawns and must reach its target")
	for i in range(20): probe.step(Vector2.ZERO)
	check(probe.cut[0] and not probe.cut[1] and probe.fighter.hp == 100 and not probe.shortcut_open,"the bolt must cross the first rope before the player")
	for i in range(40): probe.step(Vector2.ZERO)
	check(probe.fighter.hp == 76 and not probe.live,"standing on the live lane is punished once")

	var seed := old_save(48)
	for key in ["forged","sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","canal_bridge","devourer","blackstone_watch","blackstone_record"]:
		seed[key] = true
	var save := FileAccess.open(path,FileAccess.WRITE)
	save.store_string(JSON.stringify(seed))
	save.close()
	var ex := Expedition.new(path)
	var g := approach(ex)
	check(g != null and enter_loft(ex,g) == null,"the stair is closed until the scale is loaded")
	check(not ex.ledger.data.blackstone_exit_order and not ex.ledger.recover_exit_order(),"older checkpoints cannot claim the order before reaching the loft")
	check(ex.ledger.capture_granary(true,false),"solve the existing scale independently of the ration evidence")
	g.restore_scale()
	check(Journal.entry(Journal.MAIN,ex.ledger.data).second.contains("loft"),"the story journal points toward the east stair without making it mandatory")
	var r := enter_loft(ex,g)
	if r == null:
		printerr("FAIL: watch loft can't be entered")
		quit(1)
		return
	check(r.fighter == g.fighter and ex.journey_segment() == 2,"same fighter, new room, correct chapter")
	check(lure(ex,r,1) and r.cut[1] and not r.cut[0] and not r.shortcut_open,"south can be cut first, safely leaving the bolt lane")
	check(not walk_to(r,Loft.RECEIPT) and not ex.ledger.data.blackstone_exit_order,"one rope cannot expose or award the order")
	check(lure(ex,r,0) and r.shortcut_open and r.fighter.hp == 100,"step off both telegraphs while the bolts open the gate")
	check(walk_to(r,Loft.RECEIPT) and r.walkable(Loft.GATE),"walk through the truly opened gate, not around it")
	var xp := ex.ledger.experience()
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.claimed and ex.ledger.data.blackstone_exit_order and ex.ledger.experience() == xp+45 and not ex.dirty,"claim writes one order and 45 XP")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.ledger.experience() == xp+45 and not ex.ledger.data.granary_marks and not ex.ledger.data.ration_book,"no repeat XP or accidental bread-contract completion")
	check(walk_to(r,Loft.ENTRY),"the sealed alcove has an open return path")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == g and g.player == Granary.WATCH_LOFT and g.status.contains("sentry"),"stairs return to the precise entry")
	var cold := Expedition.new(path)
	r = enter_loft(cold,approach(cold))
	check(r != null and r.claimed and r.cut.all(func(done: bool) -> bool: return done) and not r.live and r.walkable(Loft.GATE),"cold replay preserves the recovered order and stable gate")
	r.fighter.hp = 0
	cold.reset_or_drill()
	check(cold.route is Granary and cold.route.fighter.hp == 100 and cold.ledger.data.blackstone_exit_order,"recover from defeat without losing the record")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Blackstone Watch Loft: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

extends "res://tests/forgotten_first_works_smoke.gd"
const HarnessGear = preload("res://progression/field_gear.gd")
const Aqueduct = preload("res://world/forgotten_return_aqueduct.gd")
const AqueductWorkshop = preload("res://world/forgotten_echo_workshop.gd")
const Names = preload("res://world/forgotten_names_archive.gd")
const Home = preload("res://world/ironhold_homecoming.gd")

func visit_archive(ex: Expedition) -> Names:
	var first := enter_works(ex,enter_command(ex,enter_wings(ex)))
	if first == null or not walk_to(first,Works.ARCHIVE_STAIR):
		return null
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Names

func test_aqueduct(ex: Expedition, a: Names) -> void:
	for row: String in Aqueduct.MAP:
		check(row.length() == 20,"aqueduct fits the native grid")
	check(walk_to(a,Names.AQUEDUCT_STAIR),"the archive record leads to an actual stair")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Aqueduct
	if r == null:
		check(false,"archive stair reaches the return aqueduct")
		return
	check(r.fighter == a.fighter and r.player == Aqueduct.ENTRY,"entry transfer preserves fighter")
	check(not r.walkable(Vector2(304,144)) and not r.clear_line(Vector2(240,144),Vector2(400,144)),"solid separator limits cross-room travel to the authored crossings")
	check(walk_to(r,Vector2(240,80)),"west landing reaches the bridge approach")
	r.ticks = 0
	check(walk_to(r,Vector2(400,80)) and r.fighter.hp == 100,"normal walking can use the quiet bridge without damage")
	r.player = Vector2(304,80)
	r.ticks = Aqueduct.WARNING-1
	ex.field_tick(Vector2.ZERO,"",false)
	check(r.warning() and r.fighter.hp == 100,"amber warning does no damage")
	r.ticks = Aqueduct.LIVE-1
	ex.field_tick(Vector2.ZERO,"",false)
	check(r.live() and r.fighter.hp == 82,"live surge damages the occupied grate")
	for tick in range(38): ex.field_tick(Vector2.ZERO,"",false)
	check(r.fighter.hp == 82,"a single pulse cannot deal repeated damage")
	check(walk_to(r,Aqueduct.COFFER),"walk to the real rack at the south-west stair")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not ex.ledger.data.aqueduct_harness and not ex.armour_changes_safe(),"pressure seals the rack and prevents field gear changes")
	check(walk_to(r,Aqueduct.SHOE),"east shoe is reachable")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.discharged and not r.live() and not r.warning(),"east shoe grounds the bridge")
	check(walk_to(r,Aqueduct.COFFER),"grounding exposes a reward back along the south stair")
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(path+".new"))
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not r.mantle_taken and not ex.ledger.data.aqueduct_harness,"failed save leaves the rack stocked")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path+".new"))
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.mantle_taken and ex.store.load_checkpoint().aqueduct_harness and r.fighter.body_armour == HarnessGear.NONE,"recover the saved harness without auto-equipping")
	var heavy := r.fighter.attack_cost(1)
	var block := r.fighter.normal_guard_cost(24)
	var roll := r.fighter.dodge_cost()
	check(ex.equip_body_armour(HarnessGear.HARNESS) and r.fighter.attack_cost(1) == heavy-6 and r.fighter.normal_guard_cost(24) == block+4 and r.fighter.dodge_cost() == roll,"harness changes heavy and block costs, not rolls")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var persisted := Expedition.new(path)
	check(persisted.ledger.data.body_armour == HarnessGear.HARNESS and persisted.ledger.body_armour_ids().count(HarnessGear.HARNESS) == 1,"reloaded harness is equipped and unique")
	var invalid := persisted.ledger.snapshot()
	invalid.unbound_names = false
	check(not Ledger.valid(invalid),"the route reward requires a discovered archive")
	var prior := old_save(57)
	check(Ledger.normalize(prior).get("aqueduct_harness",true) == false,"v57 migrates without granting the reward")
	check(walk_to(r,Aqueduct.ENTRY),"grounded bridge stays traversable west")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == a and a.player == Names.AQUEDUCT_STAIR and a.fighter.hp == 82,"ordinary return reconnects the correct arch without healing")
	ex.field_tick(Vector2.ZERO,"interact",false)
	r = ex.route as Aqueduct
	if r == null:
		check(false,"the reopened stair still enters")
		return
	r.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == a and a.fighter.hp == 100 and a.fighter == ex.archive_return.fighter,"defeat recovery renews the shared fighter")
	ex.field_tick(Vector2.ZERO,"interact",false)
	r = ex.route as Aqueduct
	if r == null:
		check(false,"recovery keeps the stair accessible")
		return
	check(walk_to(r,Vector2(80,272)) and walk_to(r,Vector2(464,272)) and walk_to(r,Aqueduct.OUTLET) and r.fighter.hp == 100,"dry stair reaches the outlet without crossing the active grate")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is AqueductWorkshop and ex.route.fighter == a.fighter and not ex.ledger.data.workshop_seal,"outlet joins the real workshop without skipping its puzzle")
	ex.reset_or_drill()
	check(ex.route is Works and ex.route.player == Works.OUTLET,"workshop's usual exit returns to the connected First Works")

func check_riveter() -> void:
	var ex := Expedition.new(path)
	var a := visit_archive(ex)
	if a == null or not walk_to(a,Names.AQUEDUCT_STAIR):
		check(false,"return to the side encounter from a saved archive")
		return
	ex.field_tick(Vector2.ZERO,"interact",false)
	var r := ex.route as Aqueduct
	if r == null:
		check(false,"accessible aqueduct after reload")
		return
	check(walk_to(r,Aqueduct.LUG) and r.foe_state == Route.Sentry.DEAD,"the riveter does not ambush ordinary travellers")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.foe_state == Route.Sentry.WINDUP and r.live_thrust and not ex.armour_changes_safe(),"opt in to live thrust with gear changes disabled")
	check(r.thrust_hits(Vector2(560,124)) and not r.thrust_hits(Vector2(582,124)) and not r.thrust_hits(Vector2(560,140)),"the lane is fixed, narrow and bounded by the alcove")
	var opening_hp := r.foe_hp
	r.resolve_hit(90,true)
	check(r.foe_hp == opening_hp,"armoured ram rejects attacks during windup")
	check(walk_to(r,Vector2(560,144)) and r.foe_state == Route.Sentry.DEAD and not r.riveter_cleared,"stepping out is a retreat, not a victory")
	check(walk_to(r,Aqueduct.SHOE),"reach the grounding shoe after retreat")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(r,Aqueduct.LUG),"return to the grounded riveter")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(not r.live_thrust and r.foe_ticks == 25 and not r.thrust_hits(Vector2(560,124)) and not ex.armour_changes_safe(),"grounding gives a shorter parryable thrust and still locks gear")
	var xp := ex.ledger.experience()
	var health := r.fighter.hp
	for bout in range(14):
		if r.riveter_cleared: break
		for tick in range(80):
			if r.foe_state == Route.Sentry.WINDUP: break
			ex.field_tick(Vector2.ZERO,"",false)
		if r.foe_state != Route.Sentry.WINDUP: break
		while r.foe_ticks > 1:
			ex.field_tick(Vector2.ZERO,"",false)
		r.fighter.aim(Vector2.UP)
		ex.field_tick(Vector2.ZERO,"",true)
		if bout == 0:
			check(r.foe_state == Route.Sentry.STAGGER and r.fighter.hp == health,"grounded thrust can be perfect-blocked for a clean opening")
		ex.field_tick(Vector2.ZERO,"light",false)
		for tick in range(22): ex.field_tick(Vector2.ZERO,"",false)
	check(r.riveter_cleared and ex.ledger.data.aqueduct_riveter and not ex.dirty and ex.ledger.experience() == xp+70,"real light attacks defeat the ram and save a one-time reward")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(r.foe_state == Route.Sentry.DEAD and ex.ledger.experience() == xp+70,"cleared riveter cannot be farmed")
	var cold := Expedition.new(path)
	check(cold.ledger.data.aqueduct_riveter,"defeat survives a cold reload")
	var prior := old_save(58)
	check(Ledger.normalize(prior).get("aqueduct_riveter",true) == false,"older saves never acquire the win on upgrade")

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
	test_aqueduct(cold,a)
	check_riveter()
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

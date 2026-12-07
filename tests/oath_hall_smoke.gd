extends "res://tests/fallen_route_smoke.gd"
const Sluice = preload("res://world/sunken_sluice.gd")
const Hall = preload("res://world/blackstone_oath_hall.gd")
const Granary = preload("res://world/blackstone_granary.gd")
const Bastion = preload("res://world/blackstone_bastion.gd")
const Den = preload("res://world/mine_devourer_den.gd")
const Canal = preload("res://world/mine_lower_canal.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Expedition = preload("res://progression/expedition.gd")
var path := "user://oath-test-%s.json" % OS.get_process_id()

func enter(ex: Expedition) -> Hall:
	ex.enter_gallery()
	for doorway in [Gallery.LANDING_DOOR,Landing.COURT_DOOR,Court.STAIRS,Mine.CABLE_DOOR,Cable.CANAL_DOOR,Canal.DEN_DOOR,Den.OUTLET,Bastion.EAST_GATE,Granary.OUTLET]:
		ex.route.player = doorway
		ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Hall

func primed() -> Hall:
	var hall := Hall.new()
	hall.player = hall.enemy-Vector2(42,0)
	hall.foe_direction = Vector2.LEFT
	hall.fighter.aim(Vector2.RIGHT)
	hall.foe_state = Route.Sentry.WINDUP
	hall.foe_ticks = 1
	return hall

func _initialize() -> void:
	var one := primed()
	check(not one.walkable(Hall.GATE),"sluice stair initially sealed by collision")
	one.step(Vector2.ZERO,"",true)
	check(one.echo and one.foe_state == Route.Sentry.WINDUP and one.fighter.hp == 100,"parrying first cut does not skip the oath echo")
	check(one.threatens(one.enemy-Vector2(61,0)) and not one.threatens(one.enemy-Vector2(35,-38)),"second attack has a longer, narrower lane")
	for i in range(19): one.step(Vector2.ZERO)
	one.step(Vector2.ZERO,"",true)
	check(one.foe_state == Route.Sentry.STAGGER and one.foe_ticks == 48 and one.fighter.hp == 100,"re-timed second perfect guard opens the armor")
	var two := primed()
	two.player = Hall.WITNESS
	two.interact()
	check(not two.oath_broken and two.status.contains("dispatch crates"),"the seal does not respond without actual evidence")
	two.evidence = true
	two.interact()
	check(two.oath_broken and two.foe_hp == Hall.MAX_HP,"presenting evidence cancels echo but grants no damage")
	two.player = two.enemy-Vector2(42,0)
	two.step(Vector2.ZERO,"",true)
	check(not two.echo and two.foe_state == Route.Sentry.STAGGER,"evidence route exposes after one guard")
	var split := primed()
	split.foe_hp = 64
	split.player = split.enemy+Vector2(0,42)
	split.step(Vector2.ZERO)
	check(split.echo and split.foe_direction == Vector2.DOWN,"low-health echo re-aims exactly at the start of the new warning")
	split.player = split.enemy+Vector2(0,-42)
	split.step(Vector2.ZERO)
	check(split.foe_direction == Vector2.DOWN,"echo promises fixed direction throughout its warning")
	var v11 := old_save(11)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","canal_bridge","devourer","blackstone_watch","blackstone_record","granary_scale"]:
		v11[key] = true
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify(v11))
	f.close()
	var ex := Expedition.new(path)
	check(ex.at_forge and not ex.ledger.data.hollow_knight and ex.ledger.data.version == Ledger.VERSION,"v11 migration cannot invent knight victory")
	var hall := enter(ex)
	check(hall != null and not hall.evidence and hall.player == Hall.ENTRY,"granary opens hall without requiring optional marks")
	hall.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route is Granary and ex.route.player == Granary.OUTLET and ex.route.fighter.hp == 100,"failed attempt resets at the correct return threshold")
	ex.field_tick(Vector2.ZERO,"interact",false)
	hall = ex.route as Hall
	check(walk_to(hall,Vector2(336,176)),"reach arena by walking from safe entry")
	var seen_echo := false
	for i in range(1150):
		if hall.foe_state == Route.Sentry.DEAD or hall.fighter.hp <= 0: break
		var toward := hall.enemy-hall.player
		var block := hall.foe_state == Route.Sentry.WINDUP and hall.foe_ticks <= 3
		var punish := hall.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and hall.foe_ticks > 11
		hall.fighter.aim(toward)
		seen_echo = seen_echo or hall.echo
		ex.field_tick(toward.normalized() if toward.length() > 43 else Vector2.ZERO,"light" if punish and toward.length() <= 51.0 and hall.fighter.phase == Fighter.Phase.IDLE else "",block)
	check(seen_echo and hall.foe_state == Route.Sentry.DEAD and hall.fighter.hp == 100 and ex.ledger.data.hollow_knight,"continuous stock axe and two timed guards beat intact oath")
	check(walk_to(hall,Hall.GATE) and hall.walkable(Hall.GATE),"victory opens a real walkable sluice stair")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Sluice,"walkable sluice stair leads to the next chapter")
	var cold := Expedition.new(path)
	hall = enter(cold)
	check(hall.foe_state == Route.Sentry.DEAD and hall.walkable(Hall.GATE),"cold reentry restores the won fight")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.hollow_knight = true
	check(not Ledger.valid(impossible),"checkpoint rejects boss victory before its route")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Blackstone Oath Hall: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

extends "res://tests/fallen_route_smoke.gd"
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Expedition = preload("res://progression/expedition.gd")
var path := "user://court-test-%s.json" % OS.get_process_id()

func _initialize() -> void:
	var fixture := Court.new()
	fixture.foe_direction = Vector2.LEFT
	check(not fixture.walkable(Court.STAIRS),"locked stair is a physical gate")
	check(fixture.attack_threatens(fixture.enemy+Vector2(-75,0)),"hammer threatens a long lane")
	check(not fixture.attack_threatens(fixture.enemy+Vector2(-50,34)),"off-axis movement escapes the hammer")
	fixture.pattern = Court.Pattern.CHAIN_SWEEP
	check(fixture.attack_threatens(fixture.enemy+Vector2(-35,32)),"nearby side position is caught by chain")
	check(not fixture.attack_threatens(fixture.enemy+Vector2(-75,0)),"stepping out escapes short chain")
	fixture.enemy = Vector2(272,70)
	fixture.foe_direction = Vector2.DOWN
	check(not fixture.attack_threatens(Vector2(304,118)),"wall blocks chain damage as well as movement")
	var v3 := Ledger.DEFAULTS.duplicate()
	v3.erase("gatekeeper")
	v3.erase("pump_bled")
	v3.erase("blacksteel")
	v3.erase("fitting")
	v3.erase("crew_rescued")
	v3.erase("crew_isolated")
	v3.erase("canal_bridge")
	v3.erase("devourer")
	v3.version = 3
	v3.sentinel = true
	v3.cache = true
	v3.returned = true
	v3.signal = true
	var stream := FileAccess.open(path,FileAccess.WRITE)
	stream.store_string(JSON.stringify(v3))
	stream.close()
	var ex := Expedition.new(path)
	check(ex.at_forge and ex.ledger.data.signal and not ex.ledger.data.gatekeeper,"v3 save migrates without inventing victory")
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	var lift := ex.route as Landing
	lift.player = Landing.NORTH
	for i in range(2): ex.field_tick(Vector2.ZERO,"interact",false)
	lift.player = Landing.SOUTH
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(lift,Landing.CREW_DOOR),"reach unmarked crew stair by physical deck")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == lift and lift.status.contains("record"),"crew route is discoverable only with recorded knowledge")
	check(walk_to(lift,Landing.COURT_DOOR),"walk to main court entrance without shift log")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var court := ex.route as Court
	check(court != null and court.player == Court.ENTRY and not court.crew,"main entrance and boss accessible without optional discovery")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == lift and lift.player == Landing.COURT_DOOR,"backtracking returns to matching main door")
	check(walk_to(lift,Landing.LOG),"return to the desk for the optional log")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(walk_to(lift,Landing.CREW_DOOR),"walk the crew stair route")
	ex.field_tick(Vector2.ZERO,"interact",false)
	court = ex.route as Court
	check(court != null and court.player == Court.CREW_ENTRY and court.crew,"shift log lets player begin away from main route")
	court.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == lift and lift.player == Landing.CREW_DOOR and lift.fighter.hp == 100 and not ex.ledger.data.gatekeeper,"retry after death revives at correct lift entrance without granting victory")
	ex.field_tick(Vector2.ZERO,"interact",false)
	court = ex.route as Court
	check(court.foe_hp == Court.MAX_HP,"retry starts a fresh boss")
	check(walk_to(court,Vector2(528,240)) and walk_to(court,Vector2(528,176)),"walk around the masonry from the crew stair to the arena")
	var seen := {}
	for i in range(1100):
		if court.foe_state == Route.Sentry.DEAD or court.fighter.hp <= 0:
			break
		var delta := court.enemy-court.player
		court.fighter.aim(delta)
		var parry := court.foe_state == Route.Sentry.WINDUP and court.foe_ticks <= 3
		var attack := court.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and court.foe_ticks > 11 and delta.length() <= 51.0
		if court.foe_state == Route.Sentry.WINDUP:
			seen[court.pattern] = true
		ex.field_tick(delta.normalized() if delta.length() > 42.0 else Vector2.ZERO,"light" if attack and court.fighter.phase == Fighter.Phase.IDLE else "",parry)
	check(seen.size() == 2,"both distinct attack patterns occurred in a continuous fight")
	check(court.foe_state == Route.Sentry.DEAD and court.fighter.hp == 100 and ex.ledger.data.gatekeeper,"assisted stock axe fight wins with timed guard and normal attacks")
	check(court.walkable(Court.STAIRS) and walk_to(court,Court.STAIRS),"victory physically opens the mine stair")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Mine and ex.ledger.iron() == 1,"stair enters the first mine room without material duplication")
	var reload := Expedition.new(path)
	check(reload.at_forge and reload.ledger.data.gatekeeper and reload.ledger.data.shift_log,"victory and log persist at a safe forge checkpoint")
	reload.enter_gallery()
	reload.route.player = Gallery.LANDING_DOOR
	reload.field_tick(Vector2.ZERO,"interact",false)
	reload.route.player = Landing.COURT_DOOR
	reload.field_tick(Vector2.ZERO,"interact",false)
	check(reload.route is Court and reload.route.foe_state == Route.Sentry.DEAD and reload.route.walkable(Court.STAIRS),"returning to a cleared court restores open stairs")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.gatekeeper = true
	check(not Ledger.valid(impossible),"save validation rejects impossible early boss clearance")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Gatekeeper Court: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

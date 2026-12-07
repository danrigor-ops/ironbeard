extends "res://tests/fallen_route_smoke.gd"
const Cable = preload("res://world/mine_cable_gallery.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Landing = preload("res://world/lift_landing.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Expedition = preload("res://progression/expedition.gd")
const Fittings = preload("res://combat/shield_fitting.gd")
var root_path := "user://cable-test-%s" % OS.get_process_id()

func save_v6(path: String) -> void:
	var data := Ledger.DEFAULTS.duplicate()
	data.version = 6
	for key in ["crew_rescued","crew_isolated","canal_bridge","devourer"]: data.erase(key)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","blacksteel"]: data[key] = true
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()

func visit(ex: Expedition) -> Cable:
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Landing.COURT_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Court.STAIRS
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Mine.CABLE_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Cable

func fixture(id: String) -> Cable:
	var room := Cable.new()
	room.fighter = Fighter.new(Ledger.STOCK,id)
	room.player = room.enemy + Vector2(-50,0)
	room.foe_direction = Vector2.LEFT
	room.foe_state = Route.Sentry.WINDUP
	room.charging = true
	room.foe_ticks = Cable.CHARGE_TICKS
	return room

func _initialize() -> void:
	var practice := fixture(Fittings.BRACE)
	practice.fighter.stamina = 40
	practice.fighter.aim(Vector2.RIGHT)
	for i in range(8): practice.step(Vector2.ZERO,"",true)
	check(practice.foe_state == Route.Sentry.STAGGER and practice.fighter.hp == 100 and practice.fighter.stamina == 52,"Oath Brace replenishes stamina on actual hauling charge parry")
	var fleet := fixture(Fittings.FLEET)
	fleet.fighter.stamina = 20
	fleet.step(Vector2.UP,"dodge")
	for i in range(16): fleet.step(Vector2.ZERO)
	check(fleet.fighter.hp == 100 and fleet.fighter.stamina == 2 and fleet.enemy.x < Cable.HAULER.x-40,"Fleet fitting enables low-stamina dodge away from real moving charge")
	var stone := fixture(Fittings.NONE)
	stone.enemy = Vector2(330,112)
	stone.player = Vector2(350,144)
	stone.step(Vector2.ZERO)
	check(stone.foe_state == Route.Sentry.STAGGER and stone.enemy == Vector2(330,112),"charging enemy stops at masonry instead of clipping")
	var pending := Mine.new()
	pending.player = Mine.CABLE_DOOR
	pending.interact()
	check(not pending.cable_requested and pending.status.contains("Vent"),"unvented pressure lock holds even at the door")
	save_v6(root_path+"brawl")
	var exp := Expedition.new(root_path+"brawl")
	check(exp.at_forge and exp.ledger.data.version == Ledger.VERSION and not exp.ledger.data.crew_rescued,"old mine save migrates without fake rescue")
	var fight := visit(exp)
	check(fight != null and not fight.walkable(Cable.HATCH),"pumps lead to a real closed crew shelter")
	check(walk_to(fight,Vector2(336,176)),"approach hauler on the main rail path without teleporting")
	var moved := false
	for i in range(850):
		if fight.foe_state == Route.Sentry.DEAD or fight.fighter.hp <= 0:
			break
		var delta := fight.enemy-fight.player
		var near_charge := fight.charging and delta.length() <= 43.0
		var opening := fight.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and fight.foe_ticks > 11
		fight.fighter.aim(delta)
		moved = moved or fight.charging
		exp.field_tick(delta.normalized() if delta.length() > 42.0 and not near_charge else Vector2.ZERO,"light" if opening and fight.fighter.phase == Fighter.Phase.IDLE and delta.length() <= 51.0 else "",near_charge)
	check(moved and fight.foe_state == Route.Sentry.DEAD and fight.fighter.hp == 100,"base kit can clear the moving-hauler encounter through stance and timing")
	check(walk_to(fight,Cable.HATCH) and walk_to(fight,Cable.CREW),"open shelter is physically reachable after defeat")
	exp.field_tick(Vector2.ZERO,"interact",false)
	check(fight.claimed and exp.ledger.data.crew_rescued and not exp.ledger.data.crew_isolated,"combat rescue saves its route outcome")
	save_v6(root_path+"quiet")
	var alt := Expedition.new(root_path+"quiet")
	var bypass := visit(alt)
	check(walk_to(bypass,Vector2(48,48)) and walk_to(bypass,Cable.ISOLATOR),"isolator reachable by the west service path")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(bypass.isolated and bypass.foe_state == Route.Sentry.DEAD and not alt.ledger.data.crew_rescued,"cutting power shuts hauler down without silently rescuing crew")
	check(walk_to(bypass,Cable.HATCH) and walk_to(bypass,Cable.CREW),"quiet route leads to real shelter")
	alt.field_tick(Vector2.ZERO,"interact",false)
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(bypass.claimed and alt.ledger.data.crew_rescued and alt.ledger.data.crew_isolated and bypass.status.contains("remain"),"nonviolent rescue persists its outcome and repeated interactions do not add rewards")
	check(walk_to(bypass,Cable.ENTRY),"safe walk back from shelter")
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(alt.route is Mine and alt.route.player == Mine.CABLE_DOOR and alt.route.status.contains("Mara"),"real exit returns to pumpworks with rescue callback")
	alt.reset_or_drill()
	alt.reset_or_drill()
	alt.reset_or_drill()
	alt.route.player = Gallery.HATCH
	alt.field_tick(Vector2.ZERO,"interact",false)
	check(alt.at_forge and alt.note.contains("machine can be saved"),"smith recognizes nonviolent route on return")
	var cold := Expedition.new(root_path+"quiet")
	bypass = visit(cold)
	check(bypass.claimed and bypass.isolated and bypass.foe_state == Route.Sentry.DEAD and bypass.walkable(Cable.HATCH),"cold re-entry preserves rescue, choice and hatch")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.crew_isolated = true
	check(not Ledger.valid(impossible),"rescue method cannot be recorded before an actual rescue")
	for path in [root_path+"quiet",root_path+"brawl"]:
		for suffix in ["",".previous",".new",".previous.new"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Cable Gallery: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

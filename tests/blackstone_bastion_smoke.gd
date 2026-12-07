extends "res://tests/fallen_route_smoke.gd"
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
var path := "user://bastion-test-%s.json" % OS.get_process_id()

func visit(ex: Expedition) -> Bastion:
	ex.enter_gallery()
	for doorway in [Gallery.LANDING_DOOR,Landing.COURT_DOOR,Court.STAIRS,Mine.CABLE_DOOR,Cable.CANAL_DOOR,Canal.DEN_DOOR,Den.OUTLET]:
		ex.route.player = doorway
		ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Bastion

func _initialize() -> void:
	var demo := Bastion.new()
	check(not demo.walkable(Bastion.EAST_GATE),"granary gate is initially solid")
	demo.player = Vector2(464,112)
	demo.step(Vector2.ZERO)
	check(demo.foe_state == Route.Sentry.WINDUP and demo.bolt_ticks == 0,"draw telegraphs before projectile exists")
	demo.player = Vector2(464,140)
	for i in range(35): demo.step(Vector2.ZERO)
	check(demo.bolt_ticks > 0 and demo.bolt_heading == Vector2.LEFT and demo.fighter.hp == 100,"fired bolt follows locked aim, not new player direction")
	var cover := Bastion.new()
	cover.player = Vector2(360,176)
	cover.bolt = Vector2(436,176)
	cover.bolt_heading = Vector2.LEFT
	cover.bolt_ticks = 20
	cover.step(Vector2.ZERO)
	for i in range(12): cover.step(Vector2.ZERO)
	check(cover.bolt_ticks == 0 and cover.fighter.hp == 100,"flying bolt collides with the masonry between actors")
	var brace := Bastion.new()
	brace.player = Vector2(464,112)
	brace.fighter.aim(Vector2.RIGHT)
	brace.bolt = Vector2(480,112)
	brace.bolt_heading = Vector2.LEFT
	brace.bolt_ticks = 20
	brace.step(Vector2.ZERO,"",true)
	check(brace.bolt_ticks == 0 and brace.fighter.hp == 100 and brace.status.contains("Perfect"),"well-timed frontal guard catches the shot")
	var miss := Bastion.new()
	miss.player = Vector2(464,112)
	miss.bolt = Vector2(480,112)
	miss.bolt_heading = Vector2.LEFT
	miss.bolt_ticks = 20
	miss.step(Vector2.ZERO)
	check(miss.fighter.hp == 78 and miss.bolt_ticks == 0,"unguarded hit removes 22 health exactly once")
	demo.foe_state = Route.Sentry.WINDUP
	demo.resolve_hit(20,true)
	check(demo.foe_state == Route.Sentry.STAGGER and demo.foe_ticks == 18,"heavy attack can interrupt the draw")
	var old := old_save(9)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","canal_bridge","devourer"]: old[key] = true
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	var ex := Expedition.new(path)
	check(ex.at_forge and ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.blackstone_record,"v9 keeps old progress without granting new records")
	var b := visit(ex)
	check(b != null and b.player == Bastion.ENTRY,"mine road enters first Castle Blackstone room")
	b.player = Bastion.RECORD
	b.interact()
	check(not b.claimed,"archer guards the record until beaten")
	b.player = Bastion.ENTRY
	check(walk_to(b,Vector2(432,112)),"can cross the courtyard via real map path")
	for i in range(650):
		if b.foe_state == Route.Sentry.DEAD or b.fighter.hp <= 0:
			break
		var delta := b.enemy-b.player
		var inbound := b.bolt_ticks > 0 and b.player.distance_to(b.bolt) <= 30.0
		b.fighter.aim(delta)
		var strike := delta.length() <= 51 and not inbound and b.fighter.phase == Fighter.Phase.IDLE
		ex.field_tick(delta.normalized() if delta.length() > 38 and not inbound else Vector2.ZERO,"light" if strike else "",inbound)
	check(b.foe_state == Route.Sentry.DEAD and b.fighter.hp > 0 and ex.ledger.data.blackstone_watch,"stock combat clears ranged guard and saves the defeat separately")
	check(not b.shortcut_open and walk_to(b,Bastion.RECORD),"victory alone doesn't magically open the passage")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(b.claimed and b.walkable(Bastion.EAST_GATE) and b.status == Bastion.RECORD_TEXT and ex.ledger.data.blackstone_record,"levy record reveals story evidence and opens real gate")
	check(walk_to(b,Bastion.EAST_GATE),"new gate is reachable on foot")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Granary and ex.route.player == Granary.ENTRY,"record opens a real granary room")
	ex.reset_or_drill()
	ex.reset_or_drill()
	check(ex.route is Den and ex.route.player == Den.OUTLET and ex.route.status.contains("levy"),"retry shortcut respects actual return point and quest status")
	var cold := Expedition.new(path)
	b = visit(cold)
	check(b != null and b.claimed and b.foe_state == Route.Sentry.DEAD and b.walkable(Bastion.EAST_GATE),"cold entry restores record and cleared rampart")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.blackstone_record = true
	check(not Ledger.valid(impossible),"record cannot precede its defended route")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Blackstone Bastion: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

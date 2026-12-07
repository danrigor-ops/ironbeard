extends "res://tests/fallen_route_smoke.gd"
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
var path := "user://devourer-test-%s.json" % OS.get_process_id()

func to_canal(ex: Expedition) -> Canal:
	ex.enter_gallery()
	ex.route.player = Gallery.LANDING_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Landing.COURT_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Court.STAIRS
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Mine.CABLE_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	ex.route.player = Cable.CANAL_DOOR
	ex.field_tick(Vector2.ZERO,"interact",false)
	return ex.route as Canal

func escape_goal(d: Den) -> Vector2:
	var nearest := d.player
	var distance := INF
	for i in range(16):
		var candidate := d.target+Vector2.from_angle(float(i)*TAU/16.0)*(d.radius()+6.0)
		var offset := d.player.distance_to(candidate)
		if offset < distance and d.walkable(candidate) and d.clear_line(d.player,candidate):
			var fine := true
			for k in range(1,9):
				if not d.walkable(d.player.lerp(candidate,float(k)/8.0)):
					fine = false
					break
			if fine:
				nearest = candidate
				distance = offset
	return nearest

func _initialize() -> void:
	var manual := Den.new()
	check(not manual.walkable(Den.OUTLET) and manual.body_keepout() == 0.0,"buried body does not block player and road remains sealed")
	manual.player = Den.BAIT
	manual.interact()
	check(not manual.bait_ready and manual.status.contains("sounding rail"),"bait cannot be used with no discovered clue")
	manual.clue = true
	manual.interact()
	check(manual.bait_ready,"read clue arms the feeding plate once")
	manual.step(Vector2.ZERO)
	check(manual.target == Den.BAIT and manual.bait_used and not manual.bait_ready,"burrow targets plate rather than future player movement")
	manual.player = Den.BAIT+Vector2(-48,0)
	for i in range(46): manual.step(Vector2.ZERO)
	check(manual.foe_state == Route.Sentry.STAGGER and manual.foe_ticks == 92 and manual.fighter.hp == 100,"bait yields a longer fair opening if player clears the circle")
	manual.player = Den.BAIT
	manual.interact()
	check(not manual.bait_ready,"plate is consumed for this attempt")
	var direct := Den.new()
	direct.player = Vector2(240,208)
	direct.step(Vector2.ZERO)
	direct.resolve_hit(20,true)
	check(direct.foe_hp == Den.MAX_HP and direct.foe_state == Route.Sentry.WINDUP,"cannot hit buried boss before emergence")
	for i in range(38): direct.step(Vector2.ZERO)
	check(direct.fighter.hp == 68 and direct.foe_state == Route.Sentry.RECOVER,"stationary player takes stated burst damage at impact")
	var v8 := old_save(8)
	for key in ["sentinel","cache","returned","signal","shift_log","gatekeeper","pump_bled","crew_rescued","canal_bridge"]: v8[key] = true
	var out := FileAccess.open(path,FileAccess.WRITE)
	out.store_string(JSON.stringify(v8))
	out.close()
	var ex := Expedition.new(path)
	check(ex.at_forge and ex.ledger.data.version == Ledger.VERSION and not ex.ledger.data.devourer,"old checkpoint migrates without awarding boss clear")
	var canal := to_canal(ex)
	check(walk_to(canal,Vector2(304,240)) and walk_to(canal,Canal.DEN_DOOR),"walk far-bank route over saved bridge")
	ex.field_tick(Vector2.ZERO,"interact",false)
	var den := ex.route as Den
	check(den != null and not den.clue and den.player == Den.ENTRY,"normal entry does not require optional clue")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route == canal and canal.player == Canal.DEN_DOOR,"den exit returns to exact far-bank stair")
	check(walk_to(canal,Canal.SOUNDING),"rail is an optional reachable discovery")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(canal.seen_sounding and walk_to(canal,Canal.DEN_DOOR),"recording clue doesn't lock onward route")
	ex.field_tick(Vector2.ZERO,"interact",false)
	den = ex.route as Den
	check(den.clue,"sounding rail knowledge carries into the fight")
	den.fighter.hp = 0
	ex.reset_or_drill()
	check(ex.route == canal and ex.route.fighter.hp == 100 and not ex.ledger.data.devourer,"retry after loss returns to canal with no victory")
	ex.field_tick(Vector2.ZERO,"interact",false)
	den = ex.route as Den
	# Start moving from the spawn; do not activate the optional bait.
	var patterns := {}
	for i in range(1600):
		if den.foe_state == Route.Sentry.DEAD or den.fighter.hp == 0: break
		var delta := den.enemy-den.player
		var move := Vector2.ZERO
		var action := ""
		if den.player.x < 154 and den.foe_state == Route.Sentry.WATCH:
			move = Vector2.RIGHT
		elif den.foe_state == Route.Sentry.WINDUP:
			patterns[den.threat] = true
			if den.player.distance_to(den.target) < den.radius()+4:
				move = (escape_goal(den)-den.player).normalized()
		elif den.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER]:
			if delta.length() > 42:
				move = delta.normalized()
			den.fighter.aim(delta)
			if den.foe_ticks > 12 and delta.length() <= 51 and den.fighter.phase == Fighter.Phase.IDLE:
				action = "light"
		ex.field_tick(move,action,false)
	check(patterns.size() == 2,"continuous run encounters both burst and wide slam")
	check(den.foe_state == Route.Sentry.DEAD and ex.ledger.data.devourer and not den.bait_used,"stock axe can win without the bait")
	check(den.walkable(Den.OUTLET) and walk_to(den,Den.OUTLET),"victory physically opens Blackstone road")
	ex.field_tick(Vector2.ZERO,"interact",false)
	check(ex.route is Bastion and ex.route.player == Bastion.ENTRY,"open road now enters the real Blackstone Bastion")
	var cold := Expedition.new(path)
	check(cold.at_forge and cold.ledger.data.devourer,"stable save preserves Devourer victory")
	canal = to_canal(cold)
	canal.player = Canal.DEN_DOOR
	cold.field_tick(Vector2.ZERO,"interact",false)
	check(cold.route is Den and cold.route.foe_state == Route.Sentry.DEAD and cold.route.walkable(Den.OUTLET),"return reaches cleared den, not replayed boss")
	var impossible := Ledger.DEFAULTS.duplicate()
	impossible.devourer = true
	check(not Ledger.valid(impossible),"cannot skip rescue and invent Devourer victory")
	for suffix in ["",".previous",".new",".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Devourer Den: %d passed, %d failed." % [good,bad])
	quit(int(bad > 0))

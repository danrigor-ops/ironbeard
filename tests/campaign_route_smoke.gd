extends SceneTree
## Clean-slot assisted corridor run. Never write coordinates, HP, enemy state or save flags.
const Expedition = preload("res://progression/expedition.gd")
const Ledger = preload("res://progression/run_ledger.gd")
const Route = preload("res://world/fallen_route.gd")
const Gallery = preload("res://world/signal_gallery.gd")
const Lift = preload("res://world/lift_landing.gd")
const Court = preload("res://world/gatekeeper_court.gd")
const Mine = preload("res://world/mine_pumpworks.gd")
const Cable = preload("res://world/mine_cable_gallery.gd")
const Canal = preload("res://world/mine_lower_canal.gd")
const Den = preload("res://world/mine_devourer_den.gd")
const Bastion = preload("res://world/blackstone_bastion.gd")
const Granary = preload("res://world/blackstone_granary.gd")
const Hall = preload("res://world/blackstone_oath_hall.gd")
const Sluice = preload("res://world/sunken_sluice.gd")
const Boulevard = preload("res://world/sunken_boulevard.gd")
const Memorial = preload("res://world/sunken_memorial.gd")
const Pouring = preload("res://world/emberforge_pouring.gd")
const Furnace = preload("res://world/emberforge_furnace.gd")
const Patterns = preload("res://world/emberforge_patternworks.gd")
const Casting = preload("res://world/emberforge_casting.gd")
const Terrace = preload("res://world/citadel_ash_terrace.gd")
const Wings = preload("res://world/citadel_salvage_wings.gd")
const Command = preload("res://world/citadel_command_hall.gd")
const Works = preload("res://world/forgotten_first_works.gd")
const Workshop = preload("res://world/forgotten_echo_workshop.gd")
const Warden = preload("res://world/forgotten_warden_sanctum.gd")
const Vault = preload("res://world/throne_binding_vault.gd")
const Throne = preload("res://world/throne_hollow_king.gd")
const Home = preload("res://world/ironhold_homecoming.gd")
const DIRS := [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]

var expedition: Expedition
var ticks := 0
var hero := Ledger.Kit.BORIN
var use_forged := false
var last_mark := 0
var good := 0
var bad := 0

func tick(move := Vector2.ZERO, action := "", guard := false) -> void:
	expedition.field_tick(move, action, guard)
	ticks += 1

func require(ok: bool, label: String) -> bool:
	var r := expedition.route
	if ok:
		good += 1
	else:
		bad += 1
		printerr("FAIL: %s; %s at %s (health %s): %s" % [label, r.get_script().resource_path, r.player, r.fighter.hp, r.status])
	return ok

func mark(label: String) -> void:
	print("  %s: %d simulation ticks (total %d), health %d" % [label, ticks-last_mark, ticks, expedition.route.fighter.hp])
	last_mark = ticks

func go(end: Vector2) -> bool:
	var r := expedition.route
	var start := Vector2i((r.player/32.0).floor())
	var goal := Vector2i((end/32.0).floor())
	var parent := {start:start}
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty() and not parent.has(goal):
		var cell: Vector2i = queue.pop_front()
		for offset: Vector2i in DIRS:
			var next := cell+offset
			if not parent.has(next) and r.walkable(Vector2(next*32)+Vector2(16,16)):
				parent[next] = cell
				queue.push_back(next)
	if not require(parent.has(goal), "walkable grid path to %s" % end):
		return false
	var cells: Array[Vector2i] = [goal]
	while cells[0] != start:
		cells.push_front(parent[cells[0]])
	for cell: Vector2i in cells:
		var point := end if cell == goal else Vector2(cell*32)+Vector2(16,16)
		for i in range(46):
			if r.player.distance_to(point) <= 2.0 or r.fighter.hp <= 0 or expedition.route != r:
				break
			tick((point-r.player).normalized())
		if not (r.player.distance_to(point) <= 2.0 and expedition.route == r and r.fighter.hp > 0):
			return require(false, "walking toward %s, waypoint %s" % [end, point])
	return true

func use(at: Vector2, times := 1) -> bool:
	if not go(at):
		return false
	for i in range(times):
		tick(Vector2.ZERO, "interact")
	return true

func duel(r: Route, keep: float, only_stagger := false) -> bool:
	for i in range(2200):
		if r.foe_state == Route.Sentry.DEAD or r.fighter.hp <= 0:
			break
		var delta := r.enemy-r.player
		# Face an enemy without walking into its windup, to model deliberate directional input.
		r.fighter.aim(delta)
		var guard := r.foe_state == Route.Sentry.WINDUP and r.foe_ticks <= 3
		var opening := r.foe_state == Route.Sentry.STAGGER or (not only_stagger and r.foe_state == Route.Sentry.RECOVER)
		var strike := opening and r.foe_ticks > maxi(12,r.fighter.profile.light.x) and delta.length() <= minf(51.0, r.fighter.profile.reach_px.x) and r.fighter.phase == Route.Fighter.Phase.IDLE
		tick(delta.normalized() if delta.length() > keep else Vector2.ZERO, "light" if strike else "", guard)
	return require(r.foe_state == Route.Sentry.DEAD and r.fighter.hp > 0, "guard and light punish wins")

func escape_goal(den: Den) -> Vector2:
	var nearest := den.player
	var distance := INF
	for i in range(16):
		var candidate := den.target+Vector2.from_angle(float(i)*TAU/16)*(den.radius()+6.0)
		var offset := den.player.distance_to(candidate)
		if offset < distance and den.walkable(candidate) and den.clear_line(den.player,candidate):
			var safe := true
			for k in range(1,9):
				if not den.walkable(den.player.lerp(candidate,float(k)/8)):
					safe = false
					break
			if safe:
				nearest = candidate
				distance = offset
	return nearest

func fight_devourer(den: Den) -> bool:
	for i in range(1700):
		if den.foe_state == Route.Sentry.DEAD or den.fighter.hp <= 0:
			break
		var delta := den.enemy-den.player
		var move := Vector2.ZERO
		var action := ""
		if den.player.x < 154 and den.foe_state == Route.Sentry.WATCH:
			move = Vector2.RIGHT
		elif den.foe_state == Route.Sentry.WINDUP and den.player.distance_to(den.target) < den.radius()+4:
			move = (escape_goal(den)-den.player).normalized()
		elif den.foe_state in [Route.Sentry.RECOVER, Route.Sentry.STAGGER]:
			if delta.length() > 42:
				move = delta.normalized()
			den.fighter.aim(delta)
			if den.foe_ticks > maxi(12,den.fighter.profile.light.x) and delta.length() <= minf(51, den.fighter.profile.reach_px.x) and den.fighter.phase == Route.Fighter.Phase.IDLE:
				action = "light"
		tick(move,action)
	return require(den.foe_state == Route.Sentry.DEAD and den.fighter.hp > 0 and not den.bait_used, "Devourer beaten without bait")

func push_crate(granary: Granary, direction: Vector2i) -> bool:
	var before := granary.crate
	if not use(granary.cell_center(before-direction)):
		return false
	for i in range(9):
		tick()
	return require(granary.crate == before+direction, "crate reaches next cell")

func blackstone() -> bool:
	var b := expedition.route as Bastion
	if not go(Vector2(432,112)):
		return false
	for i in range(650):
		if b.foe_state == Route.Sentry.DEAD or b.fighter.hp <= 0:
			break
		var delta := b.enemy-b.player
		var inbound := b.bolt_ticks > 0 and b.player.distance_to(b.bolt) <= 30.0
		b.fighter.aim(delta)
		var strike := delta.length() <= minf(51, b.fighter.profile.reach_px.x) and not inbound and b.fighter.phase == Route.Fighter.Phase.IDLE
		tick(delta.normalized() if delta.length() > 38 and not inbound else Vector2.ZERO, "light" if strike else "", inbound)
	if not (require(b.foe_state == Route.Sentry.DEAD and b.fighter.hp > 0, "clear archer's courtyard") and use(Bastion.RECORD) and use(Bastion.EAST_GATE) and require(expedition.route is Granary, "levy record opens real Granary path")):
		return false
	mark("Blackstone Bastion")
	var granary := expedition.route as Granary
	if not use(Granary.DISPATCH):
		return false
	for d: Vector2i in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.UP]:
		if not push_crate(granary,d):
			return false
	if not (use(Granary.OUTLET) and require(expedition.route is Hall, "weighed crate opens Oath Hall")):
		return false
	mark("Blackstone Granary")
	if not (go(Vector2(336,176)) and duel(expedition.route,43) and use(Hall.GATE) and require(expedition.route is Sluice and expedition.ledger.data.hollow_knight, "defeat Hollow Knight and enter Sunken Halls")):
		return false
	mark("Oath Hall")
	return true

func sunken_halls() -> bool:
	if not (use(Sluice.REGISTER) and use(Sluice.OUTLET) and require(expedition.route is Boulevard, "leave pressure channel intact to take northern span")):
		return false
	mark("Sunken Sluice")
	if not go(Vector2(208,80)):
		return false
	var street := expedition.route as Boulevard
	for i in range(350):
		if street.player.x >= 431:
			break
		tick(Vector2.RIGHT,"",street.surging())
	if not (require(street.player.x >= 431, "brace and walk against current") and use(Boulevard.BRIDGE_WINCH) and use(Boulevard.OUTLET) and require(expedition.route is Memorial, "open return bridge and enter the memorial")):
		return false
	mark("Flooded Boulevard")
	var r := expedition.route as Memorial
	if not go(Vector2(335,176)):
		return false
	for i in range(1900):
		if r.foe_state == Route.Sentry.DEAD or r.fighter.hp <= 0:
			break
		var toward := r.enemy-r.player
		var motion := toward.normalized() if toward.length() > 43.0 else Vector2.ZERO
		var winding_up := r.foe_state == Route.Sentry.WINDUP
		if winding_up:
			motion = Vector2.ZERO
			if r.attack == Memorial.Attack.TIDE and r.tide_threatens(r.player):
				motion = Vector2.DOWN if r.tide == Memorial.NORTH_TIDE else Vector2.UP
		var block := winding_up and r.attack == Memorial.Attack.CLEAVE and r.foe_ticks <= 3
		var punish := r.foe_state in [Route.Sentry.STAGGER, Route.Sentry.RECOVER] and r.foe_ticks > 13
		r.fighter.aim(toward)
		tick(motion, "light" if punish and toward.length() <= minf(49.0, r.fighter.profile.reach_px.x) and r.fighter.phase == Route.Fighter.Phase.IDLE else "", block)
	if not (require(r.foe_state == Route.Sentry.DEAD and r.fighter.hp > 0, "outlast the Drowned King") and use(Memorial.GATE) and require(expedition.route is Furnace and expedition.ledger.data.drowned_king, "reach Emberforge through the real memorial gate")):
		return false
	mark("Empty Memorial")
	return true

func fight_general(r: Command) -> bool:
	var seen_echo := false
	for i in range(3200):
		if r.foe_hp <= 0 or r.fighter.hp <= 0:
			break
		var d := r.enemy-r.player
		var motion := d.normalized() if d.length() > 39.0 else Vector2.ZERO
		var guard := false
		var punish := r.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and r.foe_ticks >= maxi(12,r.fighter.profile.light.x+1) and d.length() <= minf(48.0, r.fighter.profile.reach_px.x)
		if r.foe_state == Route.Sentry.WINDUP:
			motion = Vector2.ZERO
			if r.move == Command.Move.CLEAVE:
				guard = r.foe_ticks <= 3
			else:
				var rank := r.first_rank if r.move == Command.Move.ORDER else r.echo_rank
				seen_echo = seen_echo or r.move == Command.Move.ECHO
				if not r.safe_for(r.player,rank):
					motion = Vector2.UP if rank > r.row_of(r.enemy) else Vector2.DOWN
		r.fighter.aim(d)
		tick(motion,"light" if punish and r.fighter.phase == Route.Fighter.Phase.IDLE else "",guard)
	return seen_echo and r.foe_hp == 0 and r.fighter.hp > 0

func fight_warden(r: Warden) -> bool:
	var saw_hammer := false
	var saw_north := false
	var saw_south := false
	var saw_crossing := false
	for i in range(4200):
		if r.foe_hp <= 0 or r.fighter.hp <= 0: break
		var toward := r.enemy-r.player
		var movement := toward.normalized() if toward.length() > 40.0 else Vector2.ZERO
		var timing := false
		if r.foe_state == Route.Sentry.WINDUP:
			movement = Vector2.ZERO
			if r.move == Warden.Move.HAMMER:
				saw_hammer = true
				timing = r.foe_ticks <= 3
			else:
				saw_north = saw_north or r.wave_north
				saw_south = saw_south or not r.wave_north
				saw_crossing = saw_crossing or r.wave_x >= 0
				var target_y := Warden.CENTER if r.shared_wave else r.gap_y()
				if absf(r.player.y-target_y) > 3.0:
					var dy := signf(target_y-r.player.y)
					movement = Vector2(-0.85,dy).normalized() if absf(r.player.x-r.enemy.x) < 41 and absf(r.player.y-r.enemy.y) < 57 else Vector2(0,dy)
		var punish := r.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER] and r.foe_ticks >= maxi(12,r.fighter.profile.light.x+1) and toward.length() <= minf(49.0, r.fighter.profile.reach_px.x)
		r.fighter.aim(toward)
		tick(movement,"light" if punish and r.fighter.phase == Route.Fighter.Phase.IDLE else "",timing)
	if r.foe_hp != 0 or r.fighter.hp <= 0:
		print("assisted: boss %s player %s position %s -> %s state %s" % [r.foe_hp,r.fighter.hp,r.player,r.enemy,r.status])
	return saw_hammer and saw_north and saw_south and saw_crossing and r.foe_hp == 0 and r.fighter.hp > 0

func fight_king(r: Throne) -> bool:
	var saw_binding := false
	var saw_last := false
	var saw_reply := false
	for i in range(5000):
		if r.act == Throne.Act.RELEASED or r.fighter.hp <= 0: break
		saw_binding = saw_binding or r.act == Throne.Act.BINDING
		saw_last = saw_last or r.act == Throne.Act.LAST
		saw_reply = saw_reply or (r.attack == Throne.Attack.REPLY and r.foe_state == Route.Sentry.WINDUP)
		var focus := r.enemy
		if r.act == Throne.Act.BINDING:
			focus = Throne.SOUTH_LINK if r.north_cut else Throne.NORTH_LINK
		var toward := focus-r.player
		var movement := toward.normalized() if toward.length() > 40.0 else Vector2.ZERO
		var timing := false
		if r.foe_state == Route.Sentry.WINDUP:
			movement = Vector2.ZERO
			if r.attack == Throne.Attack.BLADE:
				timing = r.foe_ticks <= 3
			elif r.player.distance_to(r.mark) < r.mark_radius()+5.0:
				var away := r.player-r.mark
				movement = (away if away.length() > 1.0 else r.player-r.enemy).normalized()
				if movement == Vector2.ZERO: movement = Vector2.LEFT
		var punish := r.foe_state in [Route.Sentry.RECOVER,Route.Sentry.STAGGER] and r.foe_ticks >= maxi(12,r.fighter.profile.light.x+1) and toward.length() <= minf(48.0, r.fighter.profile.reach_px.x)
		r.fighter.aim(toward)
		tick(movement,"light" if punish and r.fighter.phase == Route.Fighter.Phase.IDLE else "",timing)
	if r.act != Throne.Act.RELEASED or r.fighter.hp <= 0:
		print("king fixture: act=%s boss=%s player_hp=%s player=%s enemy=%s state=%s reply=%s" % [r.act,r.foe_hp,r.fighter.hp,r.player,r.enemy,r.status,saw_reply])
	return saw_binding and saw_last and saw_reply and r.act == Throne.Act.RELEASED and r.fighter.hp > 0

func emberforge() -> bool:
	if not (use(Furnace.FEED) and go(Vector2(336,240)) and use(Furnace.DAMPER) and go(Furnace.PRESS)):
		return false
	for i in range(70):
		tick()
	tick(Vector2.ZERO,"interact")
	if not (use(Furnace.OUTLET) and require(expedition.route is Patterns, "stabilize heat to press a blank and enter Patternworks")):
		return false
	mark("Emberforge Furnace")
	if not (use(Patterns.OUTLET) and require(expedition.route is Pouring, "enter the first Pouring Walk without fitting either temper")):
		return false
	mark("Patternworks")
	if not (go(Vector2(336,240)) and use(Pouring.BRAKE) and use(Pouring.OUTLET) and require(expedition.route is Casting and expedition.ledger.data.pouring_brake, "pin the far brake via the lower walk and enter the Casting Chamber")):
		return false
	mark("Pouring Walk")
	if not go(Vector2(335,176)):
		return false
	var r := expedition.route as Casting
	for i in range(2100):
		if r.foe_state == Route.Sentry.DEAD or r.fighter.hp <= 0:
			break
		var toward := r.enemy-r.player
		var motion := toward.normalized() if toward.length() > 43.0 else Vector2.ZERO
		if r.foe_state == Route.Sentry.WINDUP:
			motion = -toward.normalized() if r.attack == Casting.Attack.PURGE and toward.length() < 70.0 else Vector2.ZERO
		var block := r.foe_state == Route.Sentry.WINDUP and r.attack == Casting.Attack.PISTON and r.foe_ticks <= 3
		var punish := r.foe_state in [Route.Sentry.STAGGER,Route.Sentry.RECOVER] and r.foe_ticks > 10
		r.fighter.aim(toward)
		tick(motion,"light" if punish and toward.length() <= minf(49.0, r.fighter.profile.reach_px.x) and r.fighter.phase == Route.Fighter.Phase.IDLE else "",block)
	if not (require(r.foe_state == Route.Sentry.DEAD and r.fighter.hp > 0,"Colossus defeated without a temper") and use(Casting.OUTLET) and require(expedition.route is Terrace,"walk to the Citadel through the opened stair")):
		return false
	mark("Casting Chamber")
	return true

func citadel() -> bool:
	if not (use(Terrace.VESSEL) and go(Terrace.SHORTCUT) and use(Terrace.SERVICE_DOOR) and require(expedition.route is Wings, "unseal service path by unbinding the Ash Eye")):
		return false
	mark("Siege Terrace")
	if not (use(Wings.INFIRMARY,2) and go(Wings.SOUTH) and use(Wings.OUTLET) and require(expedition.route is Command, "carry infirmary stock through south wing")):
		return false
	mark("Salvage Wings")
	if not (use(Command.MEDKIT) and require(expedition.ledger.data.field_dressing_used, "consume earned field dressing on carried damage") and go(Vector2(267,176))):
		return false
	if not (require(fight_general(expedition.route as Command),"clear the blade and both ash ranks") and use(Command.OUTLET) and require(expedition.route is Works,"reach First Works through the command tunnel")):
		return false
	mark("Command Hall")
	return true

func forgotten() -> bool:
	if not (use(Works.SOUTH) and use(Works.NORTH,2) and use(Works.WITNESS) and use(Works.OUTLET) and require(expedition.route is Workshop, "share current, take rubbing and cross")):
		return false
	mark("First Works")
	if not (use(Workshop.TUNER) and use(Workshop.COPY_PAD) and go(Workshop.LIVE_PAD)):
		return false
	for i in range(Workshop.HOLD_TICKS):
		tick()
	if not (use(Workshop.OUTLET) and require(expedition.route is Warden,"dual plate timing opens Warden path")):
		return false
	mark("Echo Workshop")
	if not (go(Vector2(304,176)) and require(fight_warden(expedition.route as Warden),"beat hammer and use both current gaps") and use(Warden.OUTLET) and require(expedition.route is Vault,"walk through Warden stair into Binding Vault")):
		return false
	mark("Warden Sanctum")
	return true

func cut_collar(vault: Vault, index: int) -> bool:
	var point := Vault.NORTH if index == 0 else Vault.SOUTH
	if not go(point-Vector2(32,0)):
		return false
	for i in range(Vault.CYCLE+50):
		if vault.fighter.phase == Route.Fighter.Phase.IDLE and vault.remaining(index) < 25:
			break
		tick()
	vault.fighter.aim(Vector2.RIGHT)
	tick(Vector2.ZERO,"light")
	for i in range(17):
		if vault.severed(index):
			break
		tick()
	return require(vault.severed(index),"light contact cuts collar %d during pale window" % index)

func throne_and_return() -> bool:
	var vault := expedition.route as Vault
	if not (cut_collar(vault,0) and cut_collar(vault,1) and use(Vault.SLATE,3) and require(expedition.ledger.data.royal_confession,"read all three pieces of evidence") and use(Vault.OUTLET) and require(expedition.route is Throne,"both collars open the throne hall")):
		return false
	mark("Binding Vault")
	if not (go(Vector2(272,176)) and require(fight_king(expedition.route as Throne),"survive all three acts and the paired reply") and use(Throne.OUTLET) and require(expedition.route is Home,"victory leads to walkable homecoming")):
		return false
	mark("Hollow King")
	if not (use(Home.WITNESS) and use(Home.BELL) and require((expedition.route as Home).page == 0,"ringing bell opens first ending card")):
		return false
	for page in range(1,Home.LAST_PAGE+1):
		tick(Vector2.ZERO,"interact")
		if not require((expedition.route as Home).page == page,"ending card %d" % page):
			return false
	tick(Vector2.ZERO,"interact")
	if not (require((expedition.route as Home).finished and expedition.ledger.data.homecoming_seen,"credits store completion and return control") and use(Home.ENTRY) and require(expedition.at_forge,"return to an active forge")):
		return false
	mark("Homecoming and credits")
	return true

func run() -> bool:
	if not require(not expedition.at_forge and expedition.ledger.snapshot() == Ledger.new_run(hero) and expedition.route.player == Route.START, "start in barracks from an empty checkpoint"):
		return false
	if not (use(Route.WINCH) and go(Route.DOOR) and go(Vector2(400,176)) and duel(expedition.route,41) and use(Route.CHEST) and use(Route.EXIT)):
		return false
	if not require(expedition.at_forge and expedition.ledger.iron() == 1, "turn in the courier cache without buying an axe"):
		return false
	if hero != Ledger.Kit.BORIN and not require(not expedition.equip("vanguard") and not expedition.equip(Ledger.SIDE_IDS[hero]) and expedition.ledger.iron() == 1, "alternate hero keeps own weapon and unspent forge iron"):
		return false
	if use_forged and not require(expedition.use_forge() and expedition.equip(Ledger.SIDE_IDS[hero]), "craft and equip alternate after returning courier iron"):
		return false
	if not require(expedition.enter_gallery(), "leave Ironhold for Signal Gallery"):
		return false
	mark("Barracks → Ironhold")
	if not (go(Vector2(336,112)) and duel(expedition.route,37,true) and use(Gallery.LATCH) and use(Gallery.LANDING_DOOR) and require(expedition.route is Lift, "powered gallery reaches lift")):
		return false
	mark("Signal Gallery")
	if not (use(Lift.SOUTH) and use(Lift.NORTH,2) and go(Lift.DECK) and use(Lift.LOG) and use(Lift.CREW_DOOR) and require(expedition.route is Court and (expedition.route as Court).crew, "read the shift record and walk into the crew stair")):
		return false
	mark("Lift Landing")
	if not (go(Vector2(528,240)) and go(Vector2(528,176)) and duel(expedition.route,42) and use(Court.STAIRS) and require(expedition.route is Mine, "Gatekeeper opens Hollow Mines")):
		return false
	mark("Gatekeeper Court")
	if not (go(Vector2(240,48)) and go(Vector2(368,48)) and go(Vector2(368,112)) and use(Mine.RELIEF) and use(Mine.COFFER) and use(Mine.CABLE_DOOR) and require(expedition.route is Cable, "safe upper way to relief valve, salvage and cable gallery")):
		return false
	mark("Pumpworks")
	if not (go(Vector2(48,48)) and use(Cable.ISOLATOR) and go(Cable.HATCH) and use(Cable.CREW) and use(Cable.CANAL_DOOR) and require(expedition.route is Canal and expedition.ledger.data.crew_isolated, "isolate the machine, actually reach the crew, proceed to canal")):
		return false
	mark("Cable Gallery")
	if not use(Canal.WEST):
		return false
	var canal := expedition.route as Canal
	for i in range(100):
		if canal.travel == Canal.Travel.AT_DOCK:
			break
		tick()
	if not (require(canal.player == Canal.EAST, "ordinary ferry ride reaches east dock") and use(Canal.RETURN_CRANK) and use(Canal.DEN_DOOR) and require(expedition.route is Den, "walk from east dock to Den")):
		return false
	mark("Lower Canal")
	if not (fight_devourer(expedition.route as Den) and use(Den.OUTLET) and require(expedition.route is Bastion and expedition.ledger.data.devourer, "defeat Devourer and walk into Castle Blackstone")):
		return false
	mark("Devourer Den")
	if not (blackstone() and sunken_halls() and emberforge() and citadel() and forgotten() and throne_and_return()):
		return false
	return require(expedition.route.fighter.profile == (Ledger.SIDES[hero] if use_forged else Ledger.STOCKS[hero]) and expedition.route.fighter.kit.id == hero and expedition.ledger.iron() == int(not use_forged) and expedition.ledger.data.weapon_temper == Ledger.Temper.NONE and expedition.ledger.data.discipline_mask == 0 and not expedition.dirty, "intended loadout, no training, correct iron and no pending writes")

func _initialize() -> void:
	var path := "user://campaign-route-%s-%s.json" % [OS.get_process_id(),Time.get_ticks_usec()]
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		hero = args[0]
		use_forged = args.size() > 1 and args[1] == "forged"
		if not Ledger.Kit.IDS.has(hero) or not Expedition.Store.new(path).save_checkpoint(Ledger.new_run(hero)):
			printerr("Unable to seed a fresh class selection.")
			quit(1)
			return
	expedition = Expedition.new(path)
	var start := Time.get_ticks_msec()
	var complete := run()
	if complete:
		var reload := Expedition.new(path)
		require(reload.at_forge and reload.ledger.snapshot() == expedition.ledger.snapshot(), "cold load of the separately saved corridor matches the live ledger")
	for suffix in ["", ".previous", ".new", ".previous.new"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	print("Clean-slot corridor (through credits): %d passed, %d failed; %d ticks (%.2f simulated seconds at 60 Hz), %d ms wall time. Not human playtime." % [good,bad,ticks,ticks/60.0,Time.get_ticks_msec()-start])
	quit(int(not complete or bad > 0))

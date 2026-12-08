extends "res://world/fallen_route.gd"
## Aim the stripped tram at its own weights, then cut the slack brakes.
const MAP := [
	"####################",
	"#....##......##....#",
	"#..G............G..#",
	"#...W..........W...#",
	"#..................#",
	"#..A............A..#",
	"#..................#",
	"#....##......##....#",
	"#.E......L.........#",
	"####################",
]
const ENTRY := Vector2(80,272)
const TAPPET := Vector2(304,272)
const AXLE := Vector2(320,176)
const LEVERS := [Vector2(144,112),Vector2(496,112)]
const BUMPERS := [Vector2(112,176),Vector2(528,176)]
const BRAKES := [Vector2(144,176),Vector2(496,176)]
const RAIL_HALF := 20.0
const CART_STEP := 8.0
const CART_CONTACT := 27.0
const CORE_HP := 86
var active := false
var cleared := false
var recorded := false
var started := false
var restart := false
var armed := -1
var slack := -1
var side := -1
var severed: Array[bool] = [false,false]
var run_ticks := 0
var hit_hero := false
var core := false
var charge_flash := 0

func _init() -> void:
	player = ENTRY
	enemy = AXLE
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "The retired tram still wants to run. Pull the test lever when ready."

func tile(c: Vector2i) -> String:
	if c.x < 0 or c.y < 0 or c.y >= MAP.size() or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func body_keepout() -> float:
	return 28.0

func _both_cut() -> bool:
	return severed[0] and severed[1]

func _reset_cart() -> void:
	enemy = AXLE
	slack = -1
	foe_state = Sentry.WATCH

func locked_lane() -> Rect2:
	var edge: Vector2 = BUMPERS[side]
	var first := AXLE.move_toward(edge,CART_STEP)
	var left := minf(edge.x,first.x)-CART_CONTACT
	var width := absf(edge.x-first.x)+CART_CONTACT*2.0
	return Rect2(left,AXLE.y-RAIL_HALF,width,RAIL_HALF*2.0)

func sentry_step() -> void:
	var toward := player-enemy
	if core:
		# No return to the tram on the exposed engine's normal combat loop.
		var old := foe_state
		super.sentry_step()
		if old == Sentry.WATCH and foe_state == Sentry.WINDUP:
			status = "The exposed core brings back its piston. Read the arc."
		elif old == Sentry.WINDUP and foe_state != Sentry.WINDUP:
			status = "The piston retracts. Strike the core."
		return
	match foe_state:
		Sentry.WATCH:
			if absf(player.y-AXLE.y) <= RAIL_HALF and absf(toward.x) >= 50.0:
				side = 0 if toward.x < 0.0 else 1
				foe_direction = Vector2.LEFT if side == 0 else Vector2.RIGHT
				run_ticks = 0
				hit_hero = false
				foe_ticks = 32
				foe_state = Sentry.WINDUP
				status = "Rail locked. Step out of the marked lane."
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0:
				return
			run_ticks += 1
			enemy = AXLE.move_toward(BUMPERS[side],run_ticks*CART_STEP)
			if not hit_hero and absf(player.y-AXLE.y) <= RAIL_HALF and absf(player.x-enemy.x) < CART_CONTACT:
				fighter.take_damage(34,Vector2.ZERO)
				hit_hero = true
			if enemy != BUMPERS[side]:
				return
			charge_flash = 15
			if armed == side and not severed[side]:
				slack = side
				foe_ticks = 126
				status = "The weight caught it. Cut the bright brake while it hangs slack."
			else:
				foe_ticks = 42
				status = "The tram hits an idle stop. Arm the other side before you bait it."
			foe_state = Sentry.RECOVER
		Sentry.RECOVER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				_reset_cart()

func resolve_hit(damage: int, _heavy: bool) -> void:
	if not active or foe_state == Sentry.DEAD or damage <= 0:
		return
	if not core or foe_state not in [Sentry.RECOVER,Sentry.STAGGER]:
		block_flash = 9
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 8
	if foe_hp == 0:
		foe_state = Sentry.DEAD
		active = false
		cleared = true
		status = "Counterweight cleared. Ironhold uses the line again, with both brakes working."

func step(heading: Vector2, action := "", guard := false) -> void:
	var weak := slack
	super.step(heading,action,guard)
	charge_flash = maxi(0,charge_flash-1)
	if fighter.hp <= 0 or not active or core or weak < 0 or slack != weak:
		return
	if clear_line(player,BRAKES[weak]) and fighter.strike(BRAKES[weak]-player,500+weak) > 0:
		severed[weak] = true
		armed = -1
		_reset_cart()
		status = "One brake released. Set the weight on the other side."
		if _both_cut():
			core = true
			foe_hp = CORE_HP
			foe_state = Sentry.RECOVER
			foe_ticks = 65
			status = "Both brakes released. The core is exposed. Finish the test."

func hint() -> String:
	if fighter.hp <= 0:
		return "Q / START: Back to the courtyard"
	if player.distance_to(ENTRY) < 28.0:
		return "E / B: Leave the trial"
	if not active and player.distance_to(TAPPET) < 28.0:
		return "E / B: Reset the tram" if cleared else "E / B: Start the tram"
	if active and not core:
		for i in range(2):
			if not severed[i] and player.distance_to(LEVERS[i]) < 29.0:
				return "Weight ready: bait its rail" if armed == i else "E / B: Arm this weight"
		if slack >= 0 and player.distance_to(BRAKES[slack]) < 61.0:
			return "Strike the slack brake"
	return ""

func interact() -> void:
	if player.distance_to(ENTRY) < 28.0:
		returned = true
	elif not active and player.distance_to(TAPPET) < 28.0:
		if cleared:
			restart = true
		else:
			active = true
			started = true
			_reset_cart()
			status = "Arm a weight above the rail, then bait the tram on that side."
	elif active and not core:
		for i in range(2):
			if not severed[i] and player.distance_to(LEVERS[i]) < 29.0:
				armed = i
				status = "Weight armed. Stand briefly on this half of the rail, then step away."
				return

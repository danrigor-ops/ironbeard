extends "res://world/fallen_route.gd"
## Two routes to the Echo Workshop. The short bridge surges; the dry stair
## remains usable even after damage, then the east grounding shoe clears the bridge.
const MAP := [
	"####################",
	"#........##....#.P.#",
	"#.......~~~~...#...#",
	"#........##........#",
	"#.E......##..G...X.#",
	"#...######...##....#",
	"#...#....##........#",
	"#...#.C..##....#...#",
	"#..................#",
	"####################",
]
const LUG := Vector2(560,80)
const RIVETER := Vector2(560,48)
const RIVETER_HP := 108
const RIVETER_RANGE := 105.0
const RIVETER_WIDTH := 15.0
const BOUT := Rect2(512,32,96,100)
const ENTRY := Vector2(80,144)
const COFFER := Vector2(208,240)
const SHOE := Vector2(432,144)
const OUTLET := Vector2(560,144)
const BRIDGE_RECT := Rect2(256,64,128,32)
const CYCLE := 170
const WARNING := 92
const LIVE := 126

var ticks := 0
var discharged := false
var workshop_requested := false
var surge_claimed := false
var mantle_requested := false
var mantle_taken := false
var riveter_cleared := false
var live_thrust := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "North bridge surges. The dry stair goes around to the south."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	return MAP[c.y][c.x]

func warning() -> bool:
	return not discharged and ticks >= WARNING and ticks < LIVE

func live() -> bool:
	return not discharged and ticks >= LIVE

func step(heading: Vector2, action := "", guard := false) -> void:
	super.step(heading,action,guard)
	if returned or fighter.hp <= 0:
		return
	if foe_state != Sentry.DEAD and not BOUT.has_point(player):
		foe_state = Sentry.DEAD
		foe_hp = 0
		status = "The riveter released its clamp. The workshop remains open."
	if discharged:
		return
	ticks = (ticks+1)%CYCLE
	if ticks == 0:
		surge_claimed = false
	if live() and not surge_claimed and BRIDGE_RECT.has_point(player):
		var outcome := fighter.take_damage(18,Vector2.ZERO)
		if outcome == "hit":
			surge_claimed = true
			status = "Current bites. The south stair stays dry."

func thrust_length() -> float:
	return RIVETER_RANGE if live_thrust else 62.0

func thrust_hits(point: Vector2) -> bool:
	var towards := point-enemy
	var progress := towards.dot(foe_direction)
	return BOUT.has_point(point) and progress >= 0.0 and progress <= thrust_length() and absf(towards.cross(foe_direction)) <= RIVETER_WIDTH and clear_line(enemy,point)

func sentry_step() -> void:
	if not BOUT.has_point(player):
		return
	match foe_state:
		Sentry.WATCH:
			foe_direction = (player-enemy).normalized()
			live_thrust = not discharged
			foe_ticks = 32 if live_thrust else 25
			foe_state = Sentry.WINDUP
			status = "Live ram: step out of the marked line." if live_thrust else "Grounded ram: sidestep or parry."
		Sentry.WINDUP:
			foe_ticks -= 1
			if foe_ticks > 0: return
			var result := "miss"
			if thrust_hits(player):
				result = fighter.take_damage(26 if live_thrust else 19,Vector2.ZERO if live_thrust else enemy-player)
			foe_state = Sentry.STAGGER if result == "perfect" else Sentry.RECOVER
			foe_ticks = 55 if live_thrust else (41 if result == "perfect" else 28)
			status = "The ram is extended. Strike the riveter now."
		Sentry.RECOVER,Sentry.STAGGER:
			foe_ticks -= 1
			if foe_ticks <= 0:
				foe_state = Sentry.WATCH

func resolve_hit(damage: int, _heavy: bool) -> void:
	if foe_state not in [Sentry.RECOVER,Sentry.STAGGER] or not BOUT.has_point(player):
		block_flash = 8
		return
	foe_hp = maxi(0,foe_hp-damage)
	hit_flash = 8
	if foe_hp == 0:
		foe_state = Sentry.DEAD
		riveter_cleared = true
		status = "Riveter stilled. One less machine running an empty shift."

func hint() -> String:
	if player.distance_to(ENTRY) < 27.0:
		return "E / B: Back to the archive"
	if player.distance_to(SHOE) < 27.0:
		return "Bridge grounded" if discharged else "E / B: Ground the bridge"
	if player.distance_to(COFFER) < 27.0:
		return "Rack emptied" if mantle_taken else ("E / B: Recover the counterflow harness" if discharged else "Rack seals under pressure. Ground the bridge.")
	if player.distance_to(LUG) < 23.0 and foe_state == Sentry.DEAD:
		if riveter_cleared: return "Riveter stilled"
		return "E / B: Test the grounded riveter" if discharged else "E / B: Wake the live riveter"
	if player.distance_to(OUTLET) < 27.0:
		return "E / B: Enter the Echo Workshop"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 27.0:
		returned = true
	elif player.distance_to(SHOE) < 27.0 and not discharged:
		discharged = true
		status = "Bridge grounded. The return rack opened at the south-west stair." if not mantle_taken else "Bridge grounded. The grate is safe."
	elif discharged and not mantle_taken and player.distance_to(COFFER) < 27.0:
		mantle_requested = true
	elif player.distance_to(LUG) < 23.0 and BOUT.has_point(player) and not riveter_cleared and foe_state == Sentry.DEAD:
		enemy = RIVETER
		foe_hp = RIVETER_HP
		foe_state = Sentry.WATCH
	elif player.distance_to(OUTLET) < 27.0:
		workshop_requested = true

extends "res://world/fallen_route.gd"
## A shuttle traverses a fixed rail and stops in its pockets. Recesses
## beside the rail and the long stone path both provide a safe crossing.
const MAP := [
	"####################",
	"#...#..~~~~~~..##..#",
	"#......~~~~~~......#",
	"#..#...~~N~~~..#...#",
	"#......RRRRRR..W.X.#",
	"#......~~~~N~......#",
	"#...#..~~~~~~...#..#",
	"#.E..#.CCCCCC.#....#",
	"#......~~~~~~......#",
	"####################",
]
const ENTRY := Vector2(80,240)
const BRAKE := Vector2(496,144)
const OUTLET := Vector2(560,144)
const WEST := 240.0
const EAST := 400.0
const PERIOD := 228
const MOVE := 72
const WAIT := 42

var rail_tick := 0
var brake_set := false
var casting_requested := false
var hit_on_pass := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Wait in a recess or take the lower walk. Pull the far brake."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= 20: return "#"
	var t: String = MAP[c.y][c.x]
	if t == "~" or (t == "X" and not brake_set): return "#"
	return t

func direction() -> float:
	if rail_tick < WAIT or (rail_tick >= WAIT+MOVE and rail_tick < 2*WAIT+MOVE) or brake_set: return 0.0
	return 1.0 if rail_tick < WAIT+MOVE else -1.0

func trolley() -> Vector2:
	var t := clampf(float(rail_tick-WAIT)/MOVE,0.0,1.0)
	if rail_tick >= 2*WAIT+MOVE:
		t = 1.0-clampf(float(rail_tick-2*WAIT-MOVE)/MOVE,0.0,1.0)
	return Vector2(lerpf(WEST,EAST,t),144)

func contact() -> Rect2:
	return Rect2(trolley()-Vector2(14,11),Vector2(28,22))

func restore_brake() -> void:
	brake_set = true
	rail_tick = 0
	hit_on_pass = false
	status = "Brake pinned. Casting Chamber is open."

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned: return
	var before := player
	super.step(heading,action,guard)
	if brake_set or returned: return
	var approach := direction()
	if approach == 0.0:
		hit_on_pass = false
	elif not hit_on_pass:
		var load := contact()
		if load.has_point(player) or load.has_point(before):
			hit_on_pass = true
			var result := fighter.take_damage(20,Vector2(-approach,0.0))
			if result == "hit":
				player = _slide(player,Vector2(12.0*approach,0.0))
				hit_flash = 9
				status = "Shuttle clipped you. Watch the rail or use the lower walk."
	rail_tick = (rail_tick+1)%PERIOD

func hint() -> String:
	if player.distance_to(ENTRY) < 29: return "E / B: Back to Patternworks"
	if player.distance_to(BRAKE) < 29: return "Brake pinned" if brake_set else "E / B: Set the far brake"
	if player.distance_to(OUTLET) < 32: return "E / B: Enter the Casting Chamber" if brake_set else "Pull the far brake first"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned: return
	if player.distance_to(ENTRY) < 29:
		returned = true
	elif player.distance_to(BRAKE) < 29 and not brake_set:
		restore_brake()
	elif player.distance_to(OUTLET) < 32 and brake_set:
		casting_requested = true

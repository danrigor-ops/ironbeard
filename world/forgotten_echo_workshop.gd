extends "res://world/fallen_route.gd"
## Emberstone records a shift without binding the worker to it.
const MAP := [
	"####################",
	"#...#..........#...#",
	"#..#......#........#",
	"#....A....#.....#..#",
	"#.E.......#..##....#",
	"#.....#...#........#",
	"#......#.....B...DX#",
	"#....T...........###",
	"#...#....###.......#",
	"####################",
]
const ENTRY := Vector2(80,144)
const COPY_PAD := Vector2(176,112)
const LIVE_PAD := Vector2(432,208)
const TUNER := Vector2(176,240)
const GATE := Vector2(560,208)
const OUTLET := Vector2(592,208)
const SHORT_TAKE := 245
const LONG_TAKE := 355
const HOLD_TICKS := 12
const PAD_RADIUS := 19.0

var has_rubbing := false
var tuned := false
var echo_ticks := 0
var echo_facing := Vector2.DOWN
var paired_ticks := 0
var warden_requested := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "Record a worker on the west plate. Stand on the east before it fades."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	return ("." if shortcut_open else "#") if t == "X" else t

func duration() -> int:
	return LONG_TAKE if tuned else SHORT_TAKE

func restore_open() -> void:
	shortcut_open = true
	echo_ticks = 0
	paired_ticks = 0
	status = "Two shifts meet. The lower seal lifts and stays open."

func step(heading: Vector2, action := "", guard := false) -> void:
	if fighter.hp <= 0 or returned:
		return
	super.step(heading,action,guard)
	if returned or shortcut_open or echo_ticks <= 0:
		return
	if player.distance_to(LIVE_PAD) <= PAD_RADIUS:
		paired_ticks += 1
		if paired_ticks >= HOLD_TICKS:
			restore_open()
			return
	else:
		paired_ticks = 0
	echo_ticks -= 1
	if echo_ticks == 0:
		paired_ticks = 0
		status = "The echo faded. The west plate can record another shift."

func hint() -> String:
	if player.distance_to(ENTRY) < 27.0:
		return "E / B: Back to the First Works"
	if not shortcut_open and player.distance_to(COPY_PAD) <= PAD_RADIUS:
		return "E / B: Record an echo"
	if not shortcut_open and player.distance_to(TUNER) < 27.0:
		return "E / B: Apply the rubbing" if has_rubbing and not tuned else ("Longer recording tuned" if tuned else "Unreadable tuning marks")
	if not shortcut_open and player.distance_to(LIVE_PAD) <= PAD_RADIUS:
		return "Hold here with an echo" if echo_ticks > 0 else "Record the west plate first"
	if player.distance_to(OUTLET) < 39.0:
		return "E / B: Enter the Warden sanctum" if shortcut_open else "Two workers needed"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 27.0:
		returned = true
		return
	if shortcut_open:
		if player.distance_to(OUTLET) < 35.0:
			warden_requested = true
		return
	if player.distance_to(TUNER) < 27.0:
		if has_rubbing and not tuned:
			tuned = true
			status = "The rubbed mark names a slower setting. New echoes hold longer."
		elif not tuned:
			status = "The scratched mark is worn. The west plate works without tuning."
	elif player.distance_to(COPY_PAD) <= PAD_RADIUS:
		echo_ticks = duration()
		echo_facing = fighter.facing
		paired_ticks = 0
		status = "Your echo holds the west plate. Stand on the east plate now."

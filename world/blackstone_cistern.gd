extends "res://world/fallen_route.gd"
## The lower and upper sluices share a single counterweight. No timed sprint.
const MAP := [
	"####################",
	"#............#....E#",
	"#.........#.....R..#",
	"##############B#####",
	"#..##......#.......#",
	"#.......##.........#",
	"#####A##############",
	"#..#..........#....#",
	"#.E..R.............#",
	"####################",
]
const ENTRY := Vector2(80,272)
const LOWER := Vector2(176,272)
const BALANCE := Vector2(432,176)
const CRANK := Vector2(528,80)
const REAR := Vector2(592,48)
const LOWER_SPAN := Vector2(176,208)
const UPPER_SPAN := Vector2(464,112)
const REVEAL := "Rear stair raised. The wall tally lists families, not soldiers."

var lower_dry := false
var rear_exit := false

func _init() -> void:
	player = ENTRY
	foe_hp = 0
	foe_state = Sentry.DEAD
	status = "One cistern feeds both crossings. Divert the lower water first."

func span_open(t: String) -> bool:
	return shortcut_open or (t == "A" and lower_dry) or (t == "B" and not lower_dry)

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= 20:
		return "#"
	var t: String = MAP[c.y][c.x]
	if t in ["A","B"]:
		return "." if span_open(t) else "#"
	return t

func restore_stair() -> void:
	shortcut_open = true
	status = REVEAL

func hint() -> String:
	if player.distance_to(ENTRY) < 31.0:
		return "E / B: Back to the west courtyard"
	if player.distance_to(LOWER) < 32.0:
		return "E / B: Drain the lower span" if not lower_dry and not shortcut_open else "Lower sluice: stone exposed"
	if player.distance_to(BALANCE) < 32.0:
		if shortcut_open:
			return "Water fixed below both spans"
		return "E / B: Drain the upper span" if lower_dry else "E / B: Drain the lower span again"
	if player.distance_to(CRANK) < 30.0:
		return "E / B: Read the old wall tally" if shortcut_open else "E / B: Pin both sluices and lift the stair"
	if player.distance_to(REAR) < 31.0:
		return "E / B: Climb to east rampart" if shortcut_open else "Rear stair: lift from the upper crank"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 31.0:
		returned = true
	elif player.distance_to(LOWER) < 32.0 and not shortcut_open:
		lower_dry = true
		status = "Lower span exposed. Find the balance lever between crossings."
	elif player.distance_to(BALANCE) < 32.0 and not shortcut_open:
		lower_dry = not lower_dry
		status = "The lower span is dry again." if lower_dry else "The water drops from the upper span. Follow the old stair."
	elif player.distance_to(CRANK) < 30.0:
		restore_stair()
	elif player.distance_to(REAR) < 31.0:
		if shortcut_open:
			rear_exit = true
		else:
			status = "The stair is still raised. Try the crank by the tally."

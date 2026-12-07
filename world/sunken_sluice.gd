extends "res://world/fallen_route.gd"
## The linked regulators either float the upper deck or drain a lower stone causeway.
const MAP := [
	"####################",
	"#..##...~~~~~...####",
	"#.......FFFFF......#",
	"#....#..~~~~~..#...#",
	"#....#..~~~~~..#..X#",
	"#...A...~~~~~...A..#",
	"#.....J.BBBBB......#",
	"#...#...~~~~~..#...#",
	"#.E.....~~~~~......#",
	"####################",
]
const ENTRY := Vector2(80,272)
const WEST := Vector2(144,176)
const EAST := Vector2(528,176)
const REGISTER := Vector2(208,208)
const OUTLET := Vector2(592,144)
const PRESSURE := "pressure"
const DRAINED := "drained"

var mode := PRESSURE
var register_read := false

func _init() -> void:
	player = ENTRY
	foe_state = Sentry.DEAD
	foe_hp = 0
	status = "The upper deck floats. The lower causeway is under water."

func tile(c: Vector2i) -> String:
	if c.y < 0 or c.y >= MAP.size() or c.x < 0 or c.x >= MAP[c.y].length():
		return "#"
	var t: String = MAP[c.y][c.x]
	if t == "~" or (t == "F" and mode == DRAINED) or (t == "B" and mode == PRESSURE) or t == "X":
		return "#"
	return t

func at_wheel() -> bool:
	return minf(player.distance_to(WEST),player.distance_to(EAST)) < 29.0

func hint() -> String:
	if player.distance_to(ENTRY) < 30.0:
		return "E / B: Return to Oath Hall"
	if at_wheel():
		return "E / B: Drain to expose the causeway" if mode == PRESSURE else "E / B: Hold pressure to raise the deck"
	if player.distance_to(REGISTER) < 28.0:
		return "The evacuation register lies below the water" if mode == PRESSURE and not register_read else "E / B: Read the evacuation register"
	if player.distance_to(OUTLET) < 35.0:
		return "E / B: Inspect the flood door"
	return ""

func interact() -> void:
	if fighter.hp <= 0 or returned:
		return
	if player.distance_to(ENTRY) < 30.0:
		returned = true
	elif at_wheel():
		if mode == PRESSURE:
			mode = DRAINED
			status = "Causeway exposed. The upper deck has dropped. Check the waterline."
		else:
			mode = PRESSURE
			status = "The upper deck is afloat again. The lower causeway is submerged."
	elif player.distance_to(REGISTER) < 28.0 and (mode == DRAINED or register_read):
		register_read = true
		status = "Evacuation register: 41 reached the flood door. Royal order: keep it shut."
	elif player.distance_to(OUTLET) < 35.0:
		status = "A sealed flood door. The cut stone beyond leads deeper into the city."
